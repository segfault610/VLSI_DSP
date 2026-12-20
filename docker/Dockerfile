# ============================================================================
#  "NumPy to Silicon" - IEEE SPS VLSI-DSP workshop image
#  Tools : Python/Jupyter (numpy, scipy, matplotlib), Icarus Verilog, Verilator,
#          Yosys(+ABC), GTKWave, xschem, ngspice, sky130 PDK subset,
#          LibreLane (OpenROAD, Magic, KLayout, Netgen) for RTL -> GDS
#  UI    : JupyterLab  -> http://localhost:8888
#          Desktop     -> http://localhost:6080  (noVNC: xschem, GTKWave, ngspice plots)
#  Build : docker/build.sh            (see instructor/README.md)
# ============================================================================
# ---- stage 1: xschem from source (the sky130 symbol library needs >= 3.4.5) --
FROM ubuntu:24.04 AS xschem-build
ARG DEBIAN_FRONTEND=noninteractive
ARG XSCHEM_VERSION=3.4.7
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential git ca-certificates flex bison gawk libx11-dev libxrender-dev \
        libxpm-dev libcairo2-dev libjpeg-dev tcl-dev tk-dev \
    && git clone --depth 1 --branch ${XSCHEM_VERSION} https://github.com/StefanSchippers/xschem.git /src \
    && cd /src && ./configure --prefix=/opt/xschem && make -j"$(nproc)" && make install

# ---- stage 2: LibreLane's own tool bundle, without the compilers it was built with (-3 GB) --
FROM ghcr.io/librelane/librelane:3.0.16 AS librelane
RUN cd /nix/store && rm -rf *-clang-18.1.8* *-clang-21.1.2* *-llvm-18.1.8* *-llvm-21.1.2* \
        *-compiler-rt-libc-* *-gcc-14.3.0 *-cmake-4* *-source *-doc
# one small wrapper per tool: the bundle's PATH stays private, so it cannot clash with the tools below
RUN mkdir /wrap && for t in librelane openroad sta magic klayout netgen; do \
        printf '#!/bin/sh\nexport PATH="%s:$PATH" NIX_PYTHONPATH="%s"\nexec %s "$@"\n' \
               "$PATH" "$NIX_PYTHONPATH" "$(command -v $t)" > /wrap/$t; chmod 755 /wrap/$t; done

# ---- stage 3: the workshop image ---------------------------------------------
FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        iverilog verilator yosys gtkwave ngspice \
        tcl8.6 tk8.6 libcairo2 libxpm4 libjpeg8 libxrender1 \
        python3 python3-venv make git ca-certificates less nano vim-tiny procps \
        xvfb x11vnc novnc python3-websockify fluxbox xterm x11-xserver-utils \
        fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*

# ---- Python environment (pinned for reproducibility) ------------------------
COPY docker/requirements.txt /tmp/requirements.txt
RUN python3 -m venv /opt/venv \
    && /opt/venv/bin/pip install --no-cache-dir --upgrade pip \
    && /opt/venv/bin/pip install --no-cache-dir -r /tmp/requirements.txt \
    && rm /tmp/requirements.txt
ENV PATH=/opt/venv/bin:/opt/xschem/bin:/opt/librelane/bin:$PATH
COPY --from=xschem-build /opt/xschem /opt/xschem
COPY --from=librelane /nix/store /nix/store
COPY --from=librelane /wrap /opt/librelane/bin

# ---- sky130 PDK subset (prepared by docker/fetch_pdk.sh, ~165 MB) -----------
COPY docker/.pdk/sky130A /opt/pdk/sky130A
ENV PDK_ROOT=/opt/pdk PDK=sky130A

# ---- non-root user (Ubuntu's default uid-1000 user, renamed) ----------------
RUN usermod -l student -d /home/student -m ubuntu && groupmod -n student ubuntu \
    && mkdir -p /home/student/work && chown student:student /home/student/work
COPY --chown=student:student docker/home/ /home/student/
COPY --chown=student:student modules/02_analog_mixed_signal/spiceinit /home/student/.spiceinit

# ---- course material (copied into the mounted work folder on first start) --
COPY README.md /opt/course/README.md
COPY common  /opt/course/common
COPY modules /opt/course/modules
COPY extras  /opt/course/extras
COPY scripts/smoke_test.sh /opt/course/scripts/smoke_test.sh
ARG VERSION=dev
RUN echo "$VERSION" > /opt/course/VERSION; chmod -R a+rX /opt/course

COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENV DISPLAY=:1 SHELL=/bin/bash LANG=C.UTF-8
WORKDIR /home/student/work
EXPOSE 8888 6080
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
