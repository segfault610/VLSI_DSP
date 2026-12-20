# Module 05 — From RTL to a chip layout  ⏱ 10 min (demo; repeat it at home)
**GDS** is the file a fab receives: all shapes on all layers. [LibreLane](https://librelane.readthedocs.io) makes it from Verilog, using only open-source tools. The finished layouts are in `gds/`, so nobody has to wait.

![DSP unit layout](gds/dsp_unit.png)

## Look at the result
```bash
cd ~/work/numpy-to-silicon/modules/05_rtl_to_gds
make report                  # size, speed, checks
make view DESIGN=dsp_unit    # KLayout on the desktop tab (also: mac, kalman1d)
make gls                     # simulate the GATES of the layouts: still equal to NumPy?
make wave DESIGN=dsp_unit    # GTKWave on the desktop tab: inspect post-layout gate-level waveforms (also: mac, kalman1d)
```
| design | cells | die µm | clock | checks |
|---|---|---|---|---|
| `mac` | 1586 | 157 × 168 | 25 ns | all clean |
| `dsp_unit` | 4092 | 259 × 270 | 25 ns | all clean |
| `kalman1d` | 3885 | 250 × 261 | 30 ns | all clean |

In KLayout: zoom in with the mouse wheel, and switch layers on and off with a double-click in the list on the right. Find a standard-cell row, the power stripes and the pins.

## What LibreLane does
| step | tool | result |
|---|---|---|
| synthesis | Yosys | Verilog → sky130 standard cells |
| floorplan + power | OpenROAD | chip size, pins, power stripes |
| placement | OpenROAD | every cell gets a position |
| clock tree | OpenROAD | the clock reaches all flip-flops almost at the same time |
| routing | OpenROAD | the metal wires |
| timing sign-off | OpenSTA | is it fast enough in 9 corners (slow/typical/fast, hot/cold)? |
| DRC | Magic, KLayout | can the fab manufacture these shapes? |
| LVS | Netgen | is the layout still the same circuit as the netlist? |

Why is the layout slower than the estimate of Module 03? Real wires add delay, and we sign off for the **slow corner**: slow transistors, 100 °C and only 1.60 V.

## Build it yourself
```bash
make gds DESIGN=mac          # 1-3 minutes; dsp_unit and kalman1d: 3-6 minutes
make report RES=build
```
The settings are in `designs/mac.json`. The result is in `build/mac/`, and all reports are in `designs/runs/mac/`.

**✍** Set `CLOCK_PERIOD` in `designs/mac.json` to 10 and build again. Which check fails?
