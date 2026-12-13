#!/bin/bash
# Container start-up: fix file ownership for the mounted folder, copy the course in,
# start the noVNC desktop and JupyterLab.
set -e
WORK=/home/student/work
COURSE=$WORK/numpy-to-silicon

# 1. Linux hosts: run as the uid/gid that owns the mounted folder, so files stay editable on the host
uid=$(stat -c %u "$WORK"); gid=$(stat -c %g "$WORK")
if [ "$uid" != "0" ] && [ "$uid" != "$(id -u student)" ]; then
    groupmod -o -g "$gid" student
    usermod  -o -u "$uid" student
    chown -R student:student /home/student/.[!.]* 2>/dev/null || true
fi
RUN_AS=(setpriv --reuid student --regid student --init-groups)
EXTRA=()
# folder owned by root (created by Docker, Docker Desktop, rootless docker/podman): run as root
if [ "$uid" = "0" ] || ! "${RUN_AS[@]}" test -w "$WORK"; then RUN_AS=(); EXTRA=(--allow-root); fi

# 2. first start: copy the course material into the (persistent) work folder.
#    A copy from another image version is moved aside, never deleted.
if [ -d "$COURSE" ] && ! cmp -s /opt/course/VERSION "$COURSE/VERSION"; then
    OLD="$COURSE-old-$(date +%Y%m%d-%H%M%S)"
    mv "$COURSE" "$OLD" && echo "new course version: your previous files are in work/$(basename "$OLD")"
fi
if [ ! -d "$COURSE" ]; then
    cp -r /opt/course "$COURSE"
    [ ${#RUN_AS[@]} -gt 0 ] && chown -R student:student "$COURSE"
    echo "course copied to work/numpy-to-silicon"
fi

# 3. any explicit command (e.g. `docker run ... bash`) bypasses the services
if [ $# -gt 0 ]; then exec "${RUN_AS[@]}" "$@"; fi

# 4. desktop: Xvfb + fluxbox + x11vnc + noVNC on :6080
export HOME=/home/student
"${RUN_AS[@]}" bash -c '
  Xvfb :1 -screen 0 1600x900x24 -nolisten tcp >/tmp/xvfb.log 2>&1 &
  sleep 1
  xrdb -merge ~/.Xresources 2>/dev/null
  fluxbox >/tmp/fluxbox.log 2>&1 &
  x11vnc -display :1 -forever -shared -nopw -localhost -rfbport 5900 -quiet >/tmp/x11vnc.log 2>&1 &
  websockify --web /usr/share/novnc 6080 localhost:5900 >/tmp/novnc.log 2>&1 &
'

cat <<MSG

  ==============================================================
   NumPy to Silicon is running
     JupyterLab : http://localhost:8888
     Desktop    : http://localhost:6080/vnc.html?autoconnect=1&resize=remote
   Your files   : ./work/numpy-to-silicon  (kept after you stop)
   Stop with Ctrl+C
  ==============================================================

MSG
cd "$COURSE"
exec "${RUN_AS[@]}" jupyter lab --ip=0.0.0.0 --port=8888 --no-browser \
     --IdentityProvider.token='' --ServerApp.password='' \
     --ServerApp.root_dir="$WORK" \
     --ServerApp.default_url=/lab/tree/numpy-to-silicon/README.md \
     --ServerApp.terminado_settings='{"shell_command":["/bin/bash","-l"]}' \
     --ServerApp.log_level=WARN "${EXTRA[@]}"
