# VLSI for Digital Signal Processing — From Analog Front-End to Silicon
**A 1.5–2 Hour Open-Source Hands-On Workshop for ECE & VLSI Sophomores** · bring a laptop with Docker

Connect Signals & Systems, Analog/Mixed-Signal CMOS Circuits, Verilog RTL, and ASIC Layout into one unified silicon signal chain using **100% open-source EDA tools** and the **SkyWater sky130** PDK:

```
                         ┌─► AMS Front-End: AAF RC, CMOS S/H, Mixer, DAC/ADC   Module 02 (xschem/ngspice)
  Python DSP Basics  ────┤
      Module 01          └─► Digital VLSI Core: Multiplier/MAC ─► DSP Unit ─► GDS Layout  Modules 03–05
```

| # | Module | Method | What You Build & Simulate | Tools | Time |
|---|--------|--------|---------------------------|-------|------|
| 00 | [Setup](modules/00_setup/README.md) | Container | Start Docker (Windows/macOS/Linux), open JupyterLab + Desktop, run smoke test | Docker | 5–10 min |
| 01 | [DSP Foundations](modules/01_numpy_and_dsp/README.md) | Python | Sampling/aliasing, mixing, quantization (SQNR), convolution = MAC, FIR filters, Q1.11 fixed-point | JupyterLab, NumPy | 25 min |
| 02 | [Analog & Mixed-Signal Front-End](modules/02_analog_mixed_signal/README.md) | **AMS (sky130)** | Anti-aliasing RC filters, CMOS Sample-and-Hold (NMOS vs. TG), 4-MOSFET Passive Mixer, conceptual 4-bit R-2R DAC & 3-bit Flash ADC | xschem, ngspice | 30 min |
| 03 | [Multipliers & MAC for Convolution](modules/03_mac_rtl/README.md) | **Digital (Verilog)** | Signed array multiplier, MAC (`acc <= acc + a*b`), pipelining, rounding/saturation, sky130 synthesis | Icarus, GTKWave, Yosys | 25 min |
| 04 | [Digital Filter Architectures & DSP Unit](modules/04_dsp_unit/README.md) | **Digital (Verilog)** | Folded 3-mode FIR filter (LPF/BPF/HPF) running on one MAC; direct vs. transposed vs. folded trade-offs | Icarus, GTKWave | 15 min |
| 05 | [RTL to GDS Silicon Layout](modules/05_rtl_to_gds/README.md) | **ASIC Flow** | Inspect finished sky130 chip layouts (`mac`, `dsp_unit`) in KLayout, run gate-level simulation + GTKWave waveforms, timing/area sign-off | LibreLane, KLayout, GTKWave | 10 min |
| *06* | *[Kalman Filter (Take-Home)](modules/06_kalman/README.md)* | *Digital (Bonus)* | *Adaptive filtering on the same MAC unit + exercises for home* | *Icarus, GTKWave, KLayout* | *optional* |

**Total workshop duration: ~1 hr 50 min** (fits cleanly in a 1.5–2 hour session).

## Quick Start (Windows PowerShell — Recommended for Students)
Full OS instructions are in **[modules/00_setup](modules/00_setup/README.md)**.
```powershell
docker pull segfault610/numpy-to-silicon:latest
mkdir $HOME\numpy-to-silicon\work -Force; cd $HOME\numpy-to-silicon
docker run -it --rm --name numpy-to-silicon -p 127.0.0.1:8888:8888 -p 127.0.0.1:6080:6080 `
  -v "${PWD}\work:/home/student/work" segfault610/numpy-to-silicon:latest
```
**Linux / macOS:**
```bash
mkdir -p ~/numpy-to-silicon/work && cd ~/numpy-to-silicon
docker run -it --rm --name numpy-to-silicon -p 127.0.0.1:8888:8888 -p 127.0.0.1:6080:6080 \
  -v "$PWD/work:/home/student/work" segfault610/numpy-to-silicon:latest
```
Then open:
* **JupyterLab (notebooks, editor, terminals):** http://localhost:8888
* **Desktop (xschem, GTKWave, KLayout, ngspice plots):** http://localhost:6080/vnc.html?autoconnect=1&resize=remote *(right-click anywhere for one-click xschem, GTKWave digital waveform, and KLayout shortcuts)*

## Catch-Up Commands (Never Get Stuck!)
* **Module 01:** Click *Solution* under the exercise in the notebook.
* **Module 02:** All 7 sky130 schematics are fully wired; run `make all` to simulate everything headless in ~15 seconds.
* **Module 03:** `make all SRC=solutions` runs with the completed multiplier and MAC.
* **Modules 04–05:** Default to the finished MAC so they always build and verify bit-for-bit against NumPy.

## Repository Layout
```
modules/            the 1.5-2 hr restructured course (Modules 00-05 + optional 06)
extras/             take-home material: interactive slider notebooks, parallel FIR filters, CMOS circuits
common/dsplab/      small Python helpers (fixed point, hex files, filter design, ngspice wrdata reader)
scripts/            run.ps1 (Windows), run.sh (Linux/macOS), smoke_test.sh (inside container)
docker/             Dockerfile, entrypoint.sh, build.sh, fetch_pdk.sh
instructor/         1.5-2 hr run-of-show, build notes, and schematic generators (gen_ams.py)
```
Everything is 100% open source: Python/NumPy/JupyterLab, xschem, ngspice, Icarus Verilog, Verilator, Yosys, GTKWave, LibreLane (OpenROAD, OpenSTA, Magic, KLayout, Netgen), and the SkyWater **sky130** PDK.
