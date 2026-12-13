# Module 02 — Low-, high- and band-pass filters in sky130  ⏱ 35 min
You draw and simulate the filters of notebook section **B10**, first with ideal parts, then with devices that a fab can make.

| schematic | circuit | design value |
|---|---|---|
| `rc_lowpass.sch` | R in series, C to ground | $f_c = 1/(2\pi RC)$ = 1.59 MHz (100 kΩ, 1 pF) |
| `rc_highpass.sch` | C in series, R to ground | the same R, C and $f_c$, only swapped |
| `rc_bandpass.sch` | high-pass, then low-pass | 318 kHz … 3.18 MHz |

Each schematic holds the filter twice: **ideal R and C** on top, **sky130 devices** below.

## 1. Look and simulate (10 min)
Desktop tab → right-click → *xschem: 02 RC low-pass*. Or from a JupyterLab terminal:
```bash
cd ~/work/numpy-to-silicon/modules/02_analog_filters     # xschem must start HERE (it reads ./xschemrc)
xschem rc_lowpass.sch &
```
Click **Netlist**, then **Simulate** (top right). ngspice opens, prints the corner frequencies and plots both curves.

Useful keys: `f` = fit the drawing, mouse wheel = zoom, double-click = edit a part, `Esc` = cancel.

## 2. How do you make R and C on a chip? (5 min)
* **R: a strip of polysilicon** (`res_xhigh_po_0p35`). Rule of thumb: 2 kΩ per square. A strip 0.35 µm wide and 17.5 µm long is 50 squares → "100 kΩ". Its third pin is the silicon below; we ground it.
* **C: two metal plates** (`cap_mim_m3_1`) with a thin insulator: about 2 fF per µm². 22 × 22 µm → about 1 pF.

A 1 pF capacitor is as large as dozens of logic gates. That is why on-chip RC filters work at MHz, not at audio frequencies, and why audio filters are *digital* (Module 04).

## 3. ✍ The chip is not the textbook (10 min)
The simulation says:

| low-pass | corner frequency |
|---|---|
| ideal R and C | 1.59 MHz |
| sky130 devices | **1.26 MHz** (21 % too low) |

1. Why? *(Hint: the real strip is a little narrower than drawn.)*
2. Change the **length** of the resistor until the corner is back at 1.59 MHz.
3. Every wafer is different. Double-click the **Corner** symbol and set `corner=ll` (low R, low C), then `hh` (high R, high C). How far does $f_c$ move?

<details><summary><b>Answers</b></summary>

1. The device model gives 129 kΩ instead of 100 kΩ. The capacitor is fine (0.98 pF).
2. L ≈ 13.8 µm gives 1.60 MHz.
3. With the original size: 1.68 MHz (`ll`), 1.26 MHz (`tt`), 0.97 MHz (`hh`). An analog filter needs tuning or margin. A digital filter has *exactly* the same response on every chip.
</details>

## 4. High-pass and band-pass (10 min)
Open the other two. In the band-pass, stage 2 has **10× the impedance** of stage 1 (500 kΩ / 0.1 pF after 50 kΩ / 10 pF), so it hardly loads it.

**✍** In the *ideal* row set stage 2 to R = 50k, C = 1p: the same corner frequency, but the peak drops from −0.9 dB to −1.6 dB. That is **loading**: stage 2 now draws current from stage 1.

## Without the GUI
```bash
make all      # netlist + simulate all three, then compare with the NumPy formula
```
Open `simulations/filters.png`: formula and ideal simulation lie on top of each other (difference below 0.1 dB).
