# Module 06 — A Kalman filter on the same MAC  ⏱ 10 min (demo + take-home)
You want to know a value $x$ (a temperature, a position), but the sensor is noisy. Two sources of information:
* a **prediction**: "probably the same as before". It gets less certain with every step, by $Q$.
* a **measurement** $z$, with noise variance $R$

The Kalman filter mixes them. The gain $K$ says how much to trust the measurement:

| step | formula | in words |
|---|---|---|
| predict | $P_p = P + Q$ | a little less certain |
| gain | $K = P_p / (P_p + R)$ | 1 = trust the sensor, 0 = trust the prediction |
| update | $x \leftarrow x + K\,(z - x)$ | move towards the measurement |
| update | $P \leftarrow (1-K)\,P_p$ | more certain again |

Look at the third line: it is the **digital RC low-pass** of notebook section B11, with a $K$ that adapts. At the start $K$ is large (learn quickly), later small (smooth well).

```bash
cd ~/work/numpy-to-silicon/modules/06_kalman
make sim plot       # 980 samples, bit by bit against NumPy; then open build/kalman.png
make wave           # GTKWave (desktop tab): watch state, gain k settle, noisy z vs. estimate x
```
With the default settings the error falls from 0.151 (sensor) to 0.027 (Kalman), measured over steps 20–200.

## The hardware: `rtl/kalman1d.v`
Four MAC operations and one division per measurement, 21 clock cycles:

| cycle | MAC | result |
|---|---|---|
| 1–15 | (idle) | $K$, one bit per cycle from a serial divider |
| 16, 17 | $x\cdot 1$, then $+\,(z-x)\cdot K$ | new $x$ |
| 18, 19 | $P_p\cdot 1$, then $-\,P_p\cdot K$ | new $P$ |

The MAC is the file from Module 03, only with wider inputs. Its layout is in Module 05: `make view DESIGN=kalman1d`.

## ✍ Exercises
1. In `scripts/model.py` set `Q = 200`, then `make sim plot`. Faster after the jump at n = 200? Noisier?
2. $K$ settles at a constant. Then the Kalman filter *is* an RC low-pass (the dashed curve). When is the adaptive gain worth its divider?
3. Harder: track position **and** velocity. $x$ becomes a vector, $P$ a 2 × 2 matrix, and all products are dot products: more MAC cycles, the same hardware.
