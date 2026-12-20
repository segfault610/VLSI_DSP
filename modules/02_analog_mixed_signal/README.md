# Module 02 — Analog & Mixed-Signal Front-End in sky130  ⏱ 30 min

Real-world signals are continuous in time and amplitude. Before a digital VLSI core can process them, an **analog/mixed-signal (AMS) front-end** must band-limit, translate, sample, and digitize the signal — and convert it back afterward.

Here we simulate all of these blocks using open-source **xschem + ngspice + SkyWater sky130** device models:

| block | schematic | sky130 devices | key concept |
|---|---|---|---|
| **2a. Anti-Aliasing RC Filters** | `rc_lowpass.sch`, `rc_highpass.sch`, `rc_bandpass.sch` | poly resistor (`res_xhigh_po_0p35`) + MIM cap (`cap_mim_m3_1`) | Cutoff $f_c = \frac{1}{2\pi RC}$, real silicon vs. ideal, process corners (`ll`, `tt`, `hh`) |
| **2b. CMOS Sample-and-Hold** | `sample_hold.sch` | NMOS switch vs. CMOS Transmission Gate + 1 pF MIM cap | Rail-to-rail tracking, $V_{DD}-V_{TH}$ clipping, charge injection |
| **2c. Passive CMOS Mixer** | `cmos_mixer.sch` | 4-MOSFET switching quad (`nfet_01v8`) | Frequency translation $f_{LO} \pm f_{in}$ (800 kHz & 1.2 MHz) |
| **2d. 4-bit R-2R DAC** *(overview)* | `r2r_dac_4bit.sch` | sky130 poly resistors ($R$, $2R$) | Binary-weighted 16-level staircase using only ratioed resistors |
| **2e. 3-bit Flash ADC** *(overview)* | `flash_adc_3bit.sch` | 8-resistor sky130 reference ladder + 7 comparators | 1-step parallel quantization & sawtooth quantization error |

## Quick Run (Terminal / Headless)
Inside the Docker container (JupyterLab Terminal):
```bash
cd ~/work/numpy-to-silicon/modules/02_analog_mixed_signal
make all
```
Then open the generated figures in JupyterLab:
* `simulations/filters.png`
* `simulations/sample_hold.png`
* `simulations/cmos_mixer.png`
* `simulations/data_converters.png`

Or run individual blocks: `make filters`, `make sampler`, `make mixer`, `make converters`, `make plot`.

## Interactive GUI (Desktop Tab)
Open the **Desktop** tab (`http://localhost:6080/vnc.html?autoconnect=1&resize=remote`), **right-click** → choose any Module 02 schematic, or launch from a terminal:
```bash
cd ~/work/numpy-to-silicon/modules/02_analog_mixed_signal   # must start HERE to load ./xschemrc
xschem sample_hold.sch &
```
Click **Netlist**, then **Simulate** (top right). Useful keys: `f` = fit schematic, scroll = zoom, double-click = inspect/edit a device.

## Hands-on Experiments (pick 2 during the live session)
1. **RC Filter Process Corners (`rc_lowpass.sch`)**: Compare `ideal_dB` (1.59 MHz) vs. `sky130_dB` (1.26 MHz). Double-click the `CORNER` symbol and try `ll` and `hh`. Notice how much analog cutoffs drift across silicon wafers — motivating **digital** filters in Modules 03–04!
2. **Sample-and-Hold (`sample_hold.sch`)**: Compare `v_nmos` and `v_tg` when $V_{in}$ climbs above 1.2 V. Why does the NMOS-only switch clip while the complementary transmission gate tracks rail-to-rail?
3. **CMOS Mixer (`cmos_mixer.sch`)**: Inspect `simulations/cmos_mixer.png`. Why do two sidebands appear at $f_{LO} - f_{in} = 0.8\text{ MHz}$ and $f_{LO} + f_{in} = 1.2\text{ MHz}$?
4. **Data Converters (`r2r_dac_4bit.sch` & `flash_adc_3bit.sch`)**: Observe how R-2R uses only resistor **ratios** (insensitive to uniform process drift!), and observe how the Flash ADC quantization error stays bounded within 1 LSB.
