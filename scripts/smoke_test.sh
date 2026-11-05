#!/usr/bin/env bash
# Run inside the container:  bash ~/work/numpy-to-silicon/scripts/smoke_test.sh
# Checks every tool and runs a tiny end-to-end flow. Takes ~1 minute.
COURSE="$(cd "$(dirname "$0")/.." && pwd)"
ok=0; fail=0
pass() { printf "  \e[32m✔\e[0m %s\n" "$1"; ok=$((ok+1)); }
bad()  { printf "  \e[31m✘\e[0m %s\n" "$1"; fail=$((fail+1)); }
chk()  { if eval "$2" >/dev/null 2>&1; then pass "$1"; else bad "$1"; fi; }

echo "== tools"
chk "python + numpy/scipy/matplotlib" "python3 -c 'import numpy, scipy, matplotlib, ipywidgets'"
chk "iverilog"   "iverilog -V"
chk "verilator"  "verilator --version"
chk "yosys"      "yosys -V"
chk "ngspice"    "ngspice -v"
chk "xschem"     "xschem -v"
chk "gtkwave"    "command -v gtkwave"
chk "sky130 PDK" "test -f \$PDK_ROOT/\$PDK/libs.tech/combined/sky130.lib.spice"
chk "desktop (X display :1)" "xdpyinfo -display :1 || xset -display :1 q"

echo "== mini flow"
T=$(mktemp -d); cp -r "$COURSE/modules" "$COURSE/common" "$T/"
chk "Module 03: RTL sim matches golden model"   "make -s -C $T/modules/03_fir_rtl sim check SRC=solutions"
chk "Module 04: synthesis to sky130 cells"      "make -s -C $T/modules/04_synthesis synth DESIGN=fir_transposed"
chk "Module 05: xschem netlist + ngspice sim"   "make -s -C $T/modules/05_cmos_circuits inverter"
rm -rf "$T"

echo
if [ $fail -eq 0 ]; then echo -e "\e[32mAll $ok checks passed - you are ready for the workshop!\e[0m"
else echo -e "\e[31m$fail check(s) failed\e[0m - post the output in the workshop chat."; exit 1; fi
