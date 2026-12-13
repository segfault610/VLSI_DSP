#!/usr/bin/env bash
# Copies the *minimal* slice of the sky130A PDK the course needs (~150 MB instead of ~1 GB)
# into docker/.pdk/sky130A so the Dockerfile can COPY it.  Uses a local ciel/volare install
# if present, otherwise downloads the pinned version with ciel.
set -euo pipefail
PDK_VERSION=8afc8346a57fe1ab7934ba5a6056ea8b43078e71   # open_pdks commit pinned by LibreLane 3.0.16
HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="$HERE/.pdk/sky130A"

SRC="${PDK_SRC:-$HOME/.ciel/ciel/sky130/versions/$PDK_VERSION/sky130A}"
if [ ! -d "$SRC" ]; then
  echo "PDK not found at $SRC - downloading with ciel (needs python3 + pip)..."
  python3 -m pip install --user --quiet ciel
  python3 -m ciel enable --pdk-family sky130 "$PDK_VERSION"
fi

rm -rf "$DEST"; mkdir -p "$DEST/libs.tech" "$DEST/libs.ref/sky130_fd_sc_hd/lib"
for t in ngspice combined xschem openlane klayout magic netgen; do cp -r "$SRC/libs.tech/$t" "$DEST/libs.tech/"; done
# devices: simulation models + Magic/GDS cells.  Standard cells: everything except the unused timing corners
cp -r "$SRC/libs.ref/sky130_fd_pr" "$DEST/libs.ref/"
for v in cdl gds lef mag maglef spice techlef verilog; do
  cp -r "$SRC/libs.ref/sky130_fd_sc_hd/$v" "$DEST/libs.ref/sky130_fd_sc_hd/"
done
for c in tt_025C_1v80 ss_100C_1v60 ff_n40C_1v95; do      # the three corners LibreLane signs off with
  cp "$SRC/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__$c.lib" "$DEST/libs.ref/sky130_fd_sc_hd/lib/"
done
cp "$SRC/SOURCES" "$DEST/" 2>/dev/null || echo "open_pdks $PDK_VERSION" > "$DEST/SOURCES"
du -sh "$DEST"
