# Module 05 — CMOS circuits for DSP (xschem + ngspice, sky130)  ⏱ 40 min
From gates back down to transistors, and a DSP filter built **directly in analog**.

| part | schematic | what you learn |
|---|---|---|
| **5a** CMOS inverter | `a_inverter/tb_inverter.sch` | VTC, switching threshold, propagation delay vs. W |
| **5b** 4-bit ripple-carry adder | `b_ripple_adder/tb_ripple_adder.sch` | sky130 full-adder cells; carry delay ∝ bits = the critical path from Module 04 |
| **5c** switched-capacitor IIR | `c_sc_filter/tb_sc_filter.sch` | `y[n] = α·y[n-1] + (1-α)·x[n]` from 2 switches + 2 capacitors; checked against `scipy.signal.lfilter` |

## GUI (desktop tab)
Right-click the desktop → *xschem: 5a inverter* (or from a JupyterLab terminal):
```bash
cd ~/work/numpy-to-silicon/modules/05_cmos_circuits     # xschem must start HERE (reads ./xschemrc)
xschem a_inverter/tb_inverter.sch &
```
In xschem: **Netlist** → **Simulate** (top-right buttons). ngspice opens in a terminal and draws the plots.
Edit a device: double-click it (e.g. change the PMOS `W`), `Esc`, then Netlist + Simulate again.

## Headless (no GUI needed)
```bash
make inverter    # prints VM, gain, tphl, tplh, tpd
make adder       # prints t_carry, t_sum3
make sc          # writes simulations/sc_iir.txt
```
Then open **`05_cmos_analysis.ipynb`** for plots and the SC-filter vs. `lfilter` comparison.

Expected (tt corner): inverter t_p ≈ 46 ps, V_M ≈ 0.87 V · 4-bit carry ≈ 450 ps · SC filter α ≈ 0.897 vs 0.900 designed (charge injection).
