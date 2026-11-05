# NumPy to Silicon 🔬 → 🧮 → ⚡
**An IEEE SPS hands-on workshop on VLSI for DSP** · ~3 h 50 min · bring a laptop with Docker

Take one FIR filter all the way from a Python idea to logic gates and transistors:

```
  idea (NumPy)  →  fixed point  →  Verilog RTL  →  sky130 logic gates  →  CMOS transistors
   Module 01        Module 02       Module 03         Module 04             Module 05
```

| # | module | you will… | tools | time |
|---|--------|-----------|-------|------|
| 00 | [Setup](modules/00_setup/README.md) | start the container, run the smoke test | Docker | 15 min |
| 01 | [DSP fundamentals](modules/01_dsp_fundamentals/) | sampling, aliasing, **convolution**, **DFT/FFT**, windows, FIR design | Jupyter | 50 min |
| 02 | [Fixed point](modules/02_fixed_point/) | Q-format, 6 dB/bit, coefficient bits, overflow, **export test vectors** | Jupyter | 25 min |
| — | *break* | | | 10 min |
| 03 | [FIR in Verilog](modules/03_fir_rtl/README.md) | write a direct-form FIR, simulate, **match Python bit-for-bit** | Icarus, GTKWave | 45 min |
| 04 | [Synthesis & architecture](modules/04_synthesis/README.md) | synthesize to **sky130** cells; direct vs **transposed** vs **pipelined** | Yosys + ABC | 30 min |
| — | *break* | | | 10 min |
| 05 | [CMOS circuits](modules/05_cmos_circuits/README.md) | inverter delay, ripple-carry adder, **switched-capacitor IIR filter** | xschem, ngspice | 40 min |
| — | wrap-up & Q/A | | | 5 min |

## Quick start (participants)
Full instructions for every OS are in **[modules/00_setup](modules/00_setup/README.md)**. In short:
```bash
docker pull segfault610/numpy-to-silicon:latest       # ~1.5 GB, do this BEFORE the workshop
mkdir -p ~/numpy-to-silicon && cd ~/numpy-to-silicon && mkdir -p work
docker run -it --rm -p 127.0.0.1:8888:8888 -p 127.0.0.1:6080:6080 \
       -v "$PWD/work:/home/student/work" segfault610/numpy-to-silicon:latest
```
Then open **JupyterLab → http://localhost:8888** and the **desktop (xschem/GTKWave) → http://localhost:6080/vnc.html?autoconnect=1&resize=remote**.

## Fell behind? Every step has a catch-up
* Notebooks: `%load solutions/<exercise>.py` inside a cell
* Module 03: `make SRC=solutions` uses the reference FIR
* Module 04: `make compare PIPE=solutions` uses the reference pipelined FIR
* Module 05: all schematics are complete; `make all` runs them without the GUI
* Module 02 skipped? Default test vectors are already in `modules/03_fir_rtl/vectors/`

## Repository layout
```
README.md                 this file (course overview + schedule)
modules/
  00_setup/               install + run instructions, troubleshooting
  01_dsp_fundamentals/    01_dsp_fundamentals.ipynb  + solutions/
  02_fixed_point/         02_fixed_point.ipynb       + solutions/   (writes ../03_fir_rtl/vectors)
  03_fir_rtl/             rtl/ (your FIR)  tb/  vectors/  scripts/check.py  solutions/  Makefile
  04_synthesis/           rtl/ (transposed, pipelined)  scripts/ (ABC, report)  solutions/  Makefile
  05_cmos_circuits/       a_inverter/  b_ripple_adder/  c_sc_filter/  05_cmos_analysis.ipynb  xschemrc
common/dsplab/            small Python helpers (fixed point, hex I/O, VCD + ngspice readers)
scripts/                  run.sh / run.ps1 (start container), smoke_test.sh (inside container)
docker/                   Dockerfile, entrypoint, build.sh, fetch_pdk.sh   (instructors)
instructor/               run-of-show, Meet tips, build & release notes, schematic generator
```
Everything runs on open-source tools: Python/NumPy/SciPy, Icarus Verilog, Verilator, Yosys/ABC, GTKWave, xschem, ngspice and the SkyWater **sky130** open PDK.
