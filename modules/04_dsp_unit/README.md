# Module 04 — Digital Filter Architectures & DSP Unit  ⏱ 15 min
The same three filters (low-, band-, high-pass) as Module 02a, now implemented **digitally** via convolution: 31 taps, 12-bit Q1.11 samples & coefficients, $f_s$ = 48 kHz, folded onto your single MAC from Module 03.

| `mode` | filter | keeps from 1 + 7 + 16 kHz |
|---|---|---|
| 0 | low-pass 3.5 kHz | 1 kHz |
| 1 | band-pass 5–9 kHz | 7 kHz |
| 2 | high-pass 12 kHz | 16 kHz |

```bash
cd ~/work/numpy-to-silicon/modules/04_dsp_unit
make sim            # NumPy designs the filters -> rtl/coeffs.vh; simulate; compare bit by bit
make plot           # then open build/spectrum.png
make wave           # GTKWave (desktop tab): watch mode, k count, acc grow, and x_in/y_out waveforms
make sim MAC=rtl    # with YOUR mac.v from Module 03
```
*(You can also right-click anywhere on the Desktop tab → **03–05 Digital Waveforms — GTKWave → 04 DSP Unit**.)*

## Read `rtl/dsp_unit.v` (10 min)
It has four parts, and you already know the important one:
1. **sample memory**: the last 31 samples. A new one pushes out the oldest.
2. **coefficient ROM**: 3 × 31 numbers. `mode` picks the set.
3. **control**: a counter `k` that runs from 0 to 30
4. **datapath**: your MAC, then `round_sat`

This is how a DSP processor works: *few multipliers, used many times*.

| | one MAC (here) | 31 multipliers in parallel |
|---|---|---|
| clock cycles per sample | 34 | 1 |
| samples/s at 40 MHz | 1.2 million | 40 million |
| area | small | about 31 multipliers |

Audio needs 0.048 million samples per second, so one MAC is already 25× faster than necessary.

**Why the registers `a_r`, `b_r`?** Without them, memory, ROM, multiplier and adder share one clock cycle. The first layout missed its 25 ns clock at the slow corner for that reason. One pipeline register fixed it (the idea from Module 03, step 3).

## ✍ Exercise (5 min)
In `scripts/model.py`, change the low-pass corner to 8 kHz. Run `make sim plot`. Which tones pass now? Which Verilog file did you have to edit?

<details><summary><b>Answer</b></summary>

1 kHz and 7 kHz pass. No Verilog was edited by hand: only the generated coefficients changed. The same chip with a writable coefficient memory could switch filters while running.
</details>

Going further: `extras/03_fir_rtl` and `extras/04_synthesis` build *parallel* FIR filters (direct, transposed, pipelined) and compare them.
