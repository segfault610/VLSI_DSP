# NumPy to Silicon 🔬 → 🧮 → ⚡
**An IEEE SPS hands-on workshop on VLSI for DSP** · 3 hours · bring a laptop with Docker

Start with filters in NumPy, draw them as circuits, build a MAC unit in Verilog, and turn it into a chip layout:

```
                         ┌─►  RC filters in xschem (sky130)                      Module 02
  NumPy + DSP basics  ───┤
      Module 01          └─►  MAC unit ─► DSP unit ─► chip layout (GDS)          Modules 03, 04, 05
                                  └─────► Kalman filter ─┘                       Module 06
```

| # | module | you will… | tools | min |
|---|--------|-----------|-------|------|
| 00 | [Setup](modules/00_setup/README.md) | start the container, run the smoke test | Docker | 10 |
| 01 | [NumPy + signal processing](modules/01_numpy_and_dsp/README.md) | arrays, sampling, convolution, spectra, filters, fixed point: the only notebook | Jupyter | 45 |
| 02 | [Low/high/band-pass filters](modules/02_analog_filters/README.md) | simulate RC filters with ideal parts, then with **sky130** poly resistors and MIM capacitors | xschem, ngspice | 35 |
| — | *break* | | | 10 |
| 03 | [**The MAC unit**](modules/03_mac_rtl/README.md) | write a multiplier and a MAC, pipeline it, compare speed and area | Icarus, GTKWave, Yosys | 40 |
| 04 | [A small DSP unit](modules/04_dsp_unit/README.md) | run the same three filters digitally on that one MAC | Icarus, GTKWave | 20 |
| 05 | [RTL to GDS](modules/05_rtl_to_gds/README.md) | explore the finished chip layouts; rebuild them at home | LibreLane, KLayout | 10 |
| 06 | [Kalman filter](modules/06_kalman/README.md) | see the MAC estimate a noisy value; exercises to take home | Icarus | 10 |

Every digital block is checked **bit by bit** against NumPy, and so are the gates of the finished layouts.

## Quick start (participants)
Full instructions for every OS are in **[modules/00_setup](modules/00_setup/README.md)**. In short:
```bash
docker pull segfault610/numpy-to-silicon:latest       # 1.2 GB download, do this BEFORE the workshop
mkdir -p ~/numpy-to-silicon && cd ~/numpy-to-silicon && mkdir -p work
docker run -it --rm -p 127.0.0.1:8888:8888 -p 127.0.0.1:6080:6080 \
       -v "$PWD/work:/home/student/work" segfault610/numpy-to-silicon:latest
```
Then open **JupyterLab → http://localhost:8888** and the **desktop (xschem, GTKWave, KLayout) → http://localhost:6080/vnc.html?autoconnect=1&resize=remote**.

## Fell behind? Every step has a catch-up
* Module 01: click *Solution* below the exercise
* Module 02: the schematics are complete; `make all` runs them without the GUI
* Module 03: `make all SRC=solutions` uses the finished multiplier and MAC
* Modules 04–06 use the finished MAC by default, so they always work

## Repository layout
```
modules/            the 3-hour course, one folder per module, each with a README and a Makefile
extras/             take-home material: longer notebooks with sliders, parallel FIR filters, CMOS circuits
common/dsplab/      small Python helpers (fixed point, hex files, filter design, ngspice reader)
scripts/            run.sh / run.ps1 (start the container), smoke_test.sh (inside the container)
docker/             Dockerfile, entrypoint, build.sh, fetch_pdk.sh   (instructors)
instructor/         run of show, build and release notes, schematic generators
```
Everything is open source: NumPy, Icarus Verilog, Verilator, Yosys, GTKWave, xschem, ngspice, LibreLane (OpenROAD, Magic, KLayout, Netgen) and the SkyWater **sky130** PDK.
