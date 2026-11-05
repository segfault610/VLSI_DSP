# Module 03 — The FIR in Verilog  ⏱ 45 min
```
modules/03_fir_rtl/
  rtl/fir_direct.v        <- YOU edit this (two TODOs)
  tb/tb_fir.v             testbench: streams vectors/x.hex, logs build/y_rtl.hex
  vectors/                fir_coeffs.vh, x.hex, y_golden.hex  (from Module 02)
  scripts/check.py        compares RTL output with the Python golden model
  solutions/fir_direct.v  reference solution
  03_view_results.ipynb   plots your hardware's input/output + waveforms
```
## Steps (JupyterLab terminal)
```bash
cd ~/work/numpy-to-silicon/modules/03_fir_rtl
make sim check          # 1. run it now: it FAILS (TODOs not done yet)
# 2. open rtl/fir_direct.v in JupyterLab, fill TODO 1 (delay line) and TODO 2 (MAC loop)
make sim check          # 3. -> "PASS ✅ all 256 outputs match ... bit-for-bit"
make wave               # 4. GTKWave on the desktop tab (or open 03_view_results.ipynb)
make lint               # optional: Verilator lint
```
Behind? `make sim check SRC=solutions`.

**What to notice:** latency is 2 cycles (delay-line register + output register); the output is 27 bits wide (12 + 12 + log₂8); the waveform of `y_out` (analog view) is the low-passed input.
