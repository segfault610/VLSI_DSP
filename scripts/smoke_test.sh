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
chk "librelane"  "librelane --version"
chk "openroad"   "openroad -version"
chk "klayout"    "klayout -v"
chk "magic"      "magic -dnull -noconsole --version"
chk "netgen"     "netgen -batch quit"
chk "sky130 PDK" "test -f \$PDK_ROOT/\$PDK/libs.tech/combined/sky130.lib.spice -a -f \$PDK_ROOT/\$PDK/libs.ref/sky130_fd_sc_hd/gds/sky130_fd_sc_hd.gds"
chk "desktop (X display :1)" "xdpyinfo -display :1 || xset -display :1 q"

echo "== mini flow"
T=$(mktemp -d); cp -r "$COURSE/modules" "$COURSE/common" "$COURSE/extras" "$T/"
M=$T/modules
chk "Module 02: xschem netlists + ngspice, 3 filters"  "make -s -C $M/02_analog_filters all"
chk "Module 03: multiplier and MAC match NumPy"        "make -s -C $M/03_mac_rtl all SRC=solutions > $T/log; ! grep -q FAIL $T/log && [ \$(grep -c PASS $T/log) = 3 ]"
chk "Module 03: synthesis to sky130 gates"             "make -s -C $M/03_mac_rtl synth"
chk "Module 04: DSP unit matches NumPy in 3 modes"     "make -s -C $M/04_dsp_unit all > $T/log; [ \$(grep -c PASS $T/log) = 3 ]"
chk "Module 05: gates of the finished layouts match"   "make -s -C $M/05_rtl_to_gds gls > $T/log; [ \$(grep -c PASS $T/log) = 5 ]"
chk "Module 06: Kalman filter matches NumPy"           "make -s -C $M/06_kalman all > $T/log; grep -q PASS $T/log"
rm -rf "$T"

echo
if [ $fail -eq 0 ]; then echo -e "\e[32mAll $ok checks passed - you are ready for the workshop!\e[0m"
else echo -e "\e[31m$fail check(s) failed\e[0m - post the output in the workshop chat."; exit 1; fi
