# Instructor Notes — VLSI for Digital Signal Processing (1.5–2 Hours)

Target audience: **Sophomores in Electronics & Communication Engineering (ECE) and VLSI Design & Technology**.

## Before the Event
| when | what |
|---|---|
| T-7 days | `docker/build.sh --push` → share `docker pull segfault610/numpy-to-silicon:latest` + `modules/00_setup/README.md` (emphasize Windows PowerShell + WSL2 Docker Desktop). |
| T-7 days | Pre-check form: ask students to paste the last line of `smoke_test.sh` (*All 21 checks passed*). |
| T-2 days | Dry run the entire 1.5–2 hr session **inside the container** and open `slides/VLSI_DSP_Course.pptx`. |
| T-0 | Start your container 15 min early; open JupyterLab (`:8888`), Desktop (`:6080`), and slides; set browser zoom to 125%. |

## Run of Show (1 hr 50 min — fits cleanly in 1.5–2 hours)
| clock | min | module | instructor does | students do |
|---|---|---|---|---|
| 0:00 | 5–10 | **00 Setup & Big Picture** | Show mixed-signal DSP chain (Baker Fig. 2.1); verify both browser tabs open | Run `smoke_test.sh` (ideally done before class) |
| 0:10 | 25 | **01 Python DSP Foundations** | Walk `01_numpy_and_dsp.ipynb`: Part A (MAC/overflow), Part B (sampling/aliasing & mixing), Part C (3-bit quantization/SQNR), Part D (31-tap FIR convolution & Q1.11) | Execute cells top-to-bottom; try cutoff exercise |
| 0:35 | 30 | **02 AMS Front-End (sky130)** | Open `rc_lowpass.sch` (ideal vs sky130 corners), `sample_hold.sch` (NMOS clipping vs TG), `cmos_mixer.sch` (800 kHz & 1.2 MHz sidebands); 5-min conceptual demo of `r2r_dac_4bit.sch` & `flash_adc_3bit.sch` | Run `make all`, inspect `simulations/*.png` & open 1–2 schematics in xschem |
| 1:05 | 25 | **03 Multiplier & MAC (Verilog)** | Explain two's-complement partial products (`mult_array.v`) & convolution MAC (`mac.v`); show `FAIL`, live-code TODO 1 & 2, open GTKWave (`make wave-mult`, `make wave`, `make wave-pipe`), compare `make synth` area/fmax (`mac` vs `mac_pipe`) | Complete TODO 1 & 2 (or `SRC=solutions`), run `make all`, inspect waveforms in GTKWave |
| 1:30 | 15 | **04 Digital Filters & DSP Unit** | Walk `dsp_unit.v`: folded 1-MAC architecture vs. 31-MAC parallel FIR; run `make sim plot` + `make wave` in GTKWave and compare digital sharpness against Module 02a analog RC curves | Run `make sim plot`, open GTKWave (`make wave`), change LPF cutoff in `scripts/model.py` |
| 1:45 | 10 | **05 RTL-to-GDS Silicon Layout** | Open `mac` and `dsp_unit` GDS in KLayout; show standard-cell rows, power stripes, pins; run `make report`, `make gls`, and `make wave DESIGN=dsp_unit` for post-layout waveforms | Inspect layouts in KLayout & GLS waveforms in GTKWave; rebuild `mac` at home (`make gds DESIGN=mac`) |

**Running tight on 90 minutes?** Trim in this order: Module 02d–e (show plot only, skip opening schematics) → Module 04 cutoff edit → Module 01 exercise. **Never cut Module 02b–c or Module 03.**

## Expected Verified Numbers (inside Docker container)
* **Module 02 AMS (`make all`)**:
  * `rc_lowpass`: 1.59 MHz (ideal), 1.26 MHz (sky130 tt)
  * `sample_hold`: `vmax_in` = 1.65 V, `vmax_nmos` = 1.19 V (clips near $V_{DD}-V_{THN}$), `vmax_tg` = 1.65 V (rail-to-rail)
  * `cmos_mixer`: clean sidebands at $f_{LO} - f_{in} = 0.8\text{ MHz}$ and $f_{LO} + f_{in} = 1.2\text{ MHz}$
  * `r2r_dac_4bit`: code 0 = 0.000 V, code 8 = 0.898 V, code 15 = 1.687 V
  * `flash_adc_3bit`: mid-rail tap `vr4` = 0.900 V, quantization error bounded by 225 mV (1 LSB)
* **Module 03 MAC**: `make all SRC=solutions` = 3 × PASS; `mac` ~289 MHz, `mac_pipe` ~420 MHz (Yosys/ABC)
* **Module 04 DSP Unit**: 3 × PASS (LPF, BPF, HPF), 34 clock cycles/sample
* **Module 05 RTL-to-GDS**: `mac` (1586 cells, 157×168 µm), `dsp_unit` (4092 cells, 259×270 µm), `kalman1d` (3885 cells, 250×261 µm) — all 9 corners clean, 5 × PASS in `make gls`

## Rebuilding the Course Docker Image
```bash
docker/fetch_pdk.sh              # once: populates docker/.pdk/sky130A (~165 MB)
docker/build.sh                  # builds segfault610/numpy-to-silicon:<yyyy.mm> + :latest
docker/build.sh --push           # builds and pushes to Docker Hub
```
Regenerating Module 02 schematics: `python3 instructor/tools/gen_ams.py`.
Regenerating the slide deck (local `slides/` folder, gitignored): `python3 slides/build_slides.py`.
