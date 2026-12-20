# Module 03 — Multipliers & MAC for Convolution in Verilog  ⏱ 25 min
`acc = acc + a*b` is the digital hardware kernel of **discrete-time convolution** ($y[n] = \sum_k h[k]\,x[n-k]$), FIR filters, FFTs, and neural networks. Here you build it in Verilog in four steps and verify every step bit-for-bit against NumPy.

```
rtl/mult_array.v    step 1   TODO 1: a signed multiplier from AND gates and adders
rtl/mac.v           step 2   TODO 2: multiplier + accumulator
rtl/mac_pipe.v      step 3   pipelined version (finished, read it)
rtl/round_sat.v     step 4   back to 12 bits (finished, read it)
solutions/          finished step 1 and 2
tb/  scripts/       testbenches, NumPy reference
```
```bash
cd ~/work/numpy-to-silicon/modules/03_mac_rtl
make all            # fails now, because the TODOs are open.   Behind? make all SRC=solutions
```

## Step 1 — What is inside `a * b`? (10 min)
Multiply on paper, in binary: one row per bit of `b`. A row is `a` if the bit is 1, otherwise 0 (that is an AND gate per bit). Then add the rows, each shifted one place further left.

**Signed numbers need one change.** In two's complement the top bit counts *negative*. For 4 bits the weights are −8, 4, 2, 1:

`1011` = −8 + 0 + 2 + 1 = **−5**

So the row of the top bit must be **subtracted**.

**✍ TODO 1** in `rtl/mult_array.v`: add that last row. Then run `make mult`. It tests all 65 536 pairs of 8-bit numbers. Before your change exactly the negative `b` are wrong.
Inspect the signed corner cases (`a`, `b`, `p`, `expected`, `err`) in GTKWave with `make wave-mult` (or right-click Desktop → **03–05 Digital Waveforms — GTKWave**).

## Step 2 — Accumulate (10 min)
```
 a ──┐                 start
     (×)── p ──►(+)──►[mux]──►[ acc ]──┬──►
 b ──┘           ▲                     │
                 └─────────────────────┘
```
| input | meaning |
|---|---|
| `en` | this cycle carries a valid pair; otherwise `acc` holds its value |
| `start` | first pair of a new sum: load `p` instead of adding it |

`start` avoids a separate "clear" cycle: one sum can follow the next without a gap.

**How wide is `acc`?** 12 × 12 bits give 24. Adding up to 256 products needs log₂ 256 = 8 **guard bits** more: 32 bits.

**✍ TODO 2** in `rtl/mac.v`: one line. Then run `make mac`. The test includes the worst case, 256 × (−2048 · −2048).
Inspect the waveforms in GTKWave with `make wave` (desktop tab — shows `clk`, `en`, `start`, `a`, `b`, `acc`, and rounded output `y`).

<details><summary><b>Both solutions</b></summary>

```verilog
if (b[BW-1]) p = p - (a_ext <<< (BW-1));        // TODO 1
else if (en) acc <= start ? p : acc + p;        // TODO 2
```
</details>

## Step 3 — Make it faster (10 min)
The clock can only be as fast as the **longest path between two registers**. In `mac.v` that path is multiplier + adder. `rtl/mac_pipe.v` puts a register between them. `en` and `start` need the same delay, otherwise they would arrive with the wrong product.
```bash
make pipe           # same results, one cycle later
make wave-pipe      # GTKWave: see the pipeline registers (p_r, en_r, start_r)
make synth          # sky130 gates: about 20 s
```
| design | cells | FFs | area µm² | delay ps | fmax MHz | latency |
|---|---|---|---|---|---|---|
| `mult_array` (your step 1) | 1461 | 0 | 7 490 | 6293 | 159 | – |
| `mult_star` (just `a * b`) | 1521 | 0 | 7 639 | 2303 | 434 | – |
| `mac` | 2039 | 32 | 10 355 | 3456 | 289 | 1 |
| `mac_pipe` | 2040 | 58 | 10 636 | 2380 | 420 | 2 |

**Discuss**
* `mult_array` adds its rows one after the other. For `a * b` the tool adds them in a *tree*: the same area, 2.7× faster. So write `*` in real designs, but know what it costs.
* The pipeline gives 45 % more speed for 3 % more area. What is the price? One more cycle of latency.

These numbers are estimates without wires. Module 05 shows the real layout.

## Step 4 — Back to 12 bits (5 min)
Read `rtl/round_sat.v`. Two short rules:
* **Round**, do not cut: cutting always rounds down, and a filter would add a small DC offset.
* **Saturate**, do not wrap: at overflow, +2048 would turn into −2048. Clipping to +2047 is far less harmful.

Do both **once**, at the end. Rounding after every product would add up 31 rounding errors.
