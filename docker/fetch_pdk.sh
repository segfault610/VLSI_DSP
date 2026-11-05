#!/usr/bin/env bash
# Copies the *minimal* slice of the sky130A PDK the course needs (~80 MB instead of ~1 GB)
# into docker/.pdk/sky130A so the Dockerfile can COPY it.  Uses a local ciel/volare install
# if present, otherwise downloads the pinned version with ciel.
set -euo pipefail
PDK_VERSION=8afc8346a57fe1ab7934ba5a6056ea8b43078e71   # open_pdks commit (sky130)
HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="$HERE/.pdk/sky130A"

SRC="${PDK_SRC:-$HOME/.ciel/ciel/sky130/versions/$PDK_VERSION/sky130A}"
if [ ! -d "$SRC" ]; then
  echo "PDK not found at $SRC - downloading with ciel (needs python3 + pip)..."
  python3 -m pip install --user --quiet ciel
  python3 -m ciel enable --pdk-family sky130 "$PDK_VERSION"
fi

rm -rf "$DEST"; mkdir -p "$DEST/libs.ref/sky130_fd_sc_hd/lib"
cp -r "$SRC/libs.tech" "$DEST/" 2>/dev/null || true
# keep only the tool setups we use
find "$DEST/libs.tech" -mindepth 1 -maxdepth 1 \
     ! -name ngspice ! -name combined ! -name xschem -exec rm -rf {} +
mkdir -p "$DEST/libs.ref/sky130_fd_pr"
cp -r "$SRC/libs.ref/sky130_fd_pr/spice"   "$DEST/libs.ref/sky130_fd_pr/"
cp -r "$SRC/libs.ref/sky130_fd_sc_hd/spice" "$DEST/libs.ref/sky130_fd_sc_hd/"
cp "$SRC/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib" \
   "$DEST/libs.ref/sky130_fd_sc_hd/lib/"
cp "$SRC/SOURCES" "$DEST/" 2>/dev/null || echo "open_pdks $PDK_VERSION" > "$DEST/SOURCES"
du -sh "$DEST"
