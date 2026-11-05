# Module 04 — Synthesis & architecture  ⏱ 30 min
Same filter, three hardware architectures, real sky130 standard cells:

| design | file | idea |
|---|---|---|
| direct form | `../03_fir_rtl/solutions/fir_direct.v` | multipliers → one long adder chain |
| transposed form | `rtl/fir_transposed.v` | registers *between* the adders → short critical path |
| pipelined direct | `rtl/fir_pipelined.v` (**challenge: TODO**) | a register stage after the multipliers |

```bash
cd ~/work/numpy-to-silicon/modules/04_synthesis
make synth DESIGN=fir_direct        # one design: Yosys -> sky130 cells, ABC timing
make compare PIPE=solutions         # table: cells, FFs, area, delay, fmax, latency
# challenge: complete rtl/fir_pipelined.v, then
make verify                         # all designs still match Python bit-for-bit?
make compare                        # ...and how fast is yours?
```
Flow: `read_verilog → synth → dfflibmap → abc (map + gate sizing + stime) → stat`. The liberty file is the sky130 `tt_025C_1v80` corner, with power-gating, clock and delay cells filtered out (`scripts/filter_lib.py`).
`delay` is ABC's longest register-to-register logic path (no wires, no clk→Q/setup), which is good enough to *compare* architectures.

**Discuss:** Why is the transposed form faster *and* smaller here? What does pipelining cost (FFs, latency)? Which would you pick for 48 kHz audio, and which for a 300 MHz radio?
Gate-level netlists are in `build/<design>_netlist.v`.
