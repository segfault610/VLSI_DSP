#!/usr/bin/env bash
# Run inside the container:  bash ~/work/numpy-to-silicon/scripts/smoke_test.sh
# Checks every open-source tool and runs a quick end-to-end AMS + Digital verification (~1 min).
COURSE="$(cd "$(dirname "$0")/.." && pwd)"
ok=0; fail=0
pass() { printf "  \e[32m✔\e[0m %s\n" "$1"; ok=$((ok+1)); }
bad()  { printf "  \e[31m✘\e[0m %s\n" "$1"; fail=$((fail+1)); }
chk()  { if eval "$2" >/dev/null 2>&1; then pass "$1"; else bad "$1"; fi; }

echo "== Open-Source VLSI-DSP Tools"
chk "python + numpy/scipy/matplotlib/jupyter" "python3 -c 'import numpy, scipy, matplotlib, ipywidgets, jupyterlab'"
chk "iverilog"   "iverilog -V"
chk "verilator"  "verilator --version"
chk "yosys"      "yosys -V"
chk "ngspice"    "ngspice -v"
chk "xschem"     "xschem -v"
chk "gtkwave"    "gtkwave --version"
chk "librelane"  "librelane --version"
chk "openroad"   "openroad -version"
chk "klayout"    "klayout -v"
chk "magic"      "magic -dnull -noconsole --version"
chk "netgen"     "netgen -batch quit"
chk "sky130 PDK" "test -f \$PDK_ROOT/\$PDK/libs.tech/combined/sky130.lib.spice -a -f \$PDK_ROOT/\$PDK/libs.ref/sky130_fd_sc_hd/gds/sky130_fd_sc_hd.gds"
chk "desktop (X display :1)" "xdpyinfo -display :1 || xset -display :1 q"

echo "== End-to-End Course Verification"
T=$(mktemp -d); cp -r "$COURSE/modules" "$COURSE/common" "$COURSE/extras" "$T/"
M=$T/modules
chk "Module 01: Jupyter notebook executes cleanly"           "jupyter nbconvert --to notebook --execute --output $T/m01_out.ipynb $M/01_numpy_and_dsp/01_numpy_and_dsp.ipynb"
chk "Module 02: sky130 RC filters, S/H, Mixer, DAC & ADC"    "make -s -C $M/02_analog_mixed_signal all"
chk "Module 03: signed multiplier & MAC match NumPy (+ VCDs)" "make -s -C $M/03_mac_rtl all SRC=solutions > $T/log; ! grep -q FAIL $T/log && [ \$(grep -c PASS $T/log) = 3 ] && test -s $M/03_mac_rtl/build/mult.vcd -a -s $M/03_mac_rtl/build/mac.vcd -a -s $M/03_mac_rtl/build/mac_pipe.vcd"
chk "Module 03: Yosys synthesis to sky130 standard cells"    "make -s -C $M/03_mac_rtl synth"
chk "Module 04: DSP unit convolution matches NumPy (+ VCD)"  "make -s -C $M/04_dsp_unit all > $T/log; [ \$(grep -c PASS $T/log) = 3 ] && test -s $M/04_dsp_unit/build/dsp_unit.vcd"
chk "Module 05: sky130 gate-level sim matches NumPy (+ VCDs)" "make -s -C $M/05_rtl_to_gds gls > $T/log; [ \$(grep -c PASS $T/log) = 5 ] && test -s $M/05_rtl_to_gds/build/mac_gls.vcd -a -s $M/05_rtl_to_gds/build/dsp_unit_gls.vcd -a -s $M/05_rtl_to_gds/build/kalman1d_gls.vcd"
chk "Module 06 (bonus): Kalman filter matches NumPy (+ VCD)" "make -s -C $M/06_kalman all > $T/log; grep -q PASS $T/log && test -s $M/06_kalman/build/kalman.vcd"
rm -rf "$T"

echo
if [ $fail -eq 0 ]; then echo -e "\e[32mAll $ok checks passed - you are ready for the workshop!\e[0m"
else echo -e "\e[31m$fail check(s) failed\e[0m - post the output in the workshop chat."; exit 1; fi
