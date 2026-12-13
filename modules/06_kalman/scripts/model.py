#!/usr/bin/env python3
"""The scalar Kalman filter in NumPy: textbook floats next to the bit-exact integers.
  model.py gen    measurements + expected outputs -> build/
  model.py plot   RTL estimate, gain and errors   -> build/kalman.png"""
import os, sys
import numpy as np
sys.path.insert(0, "../../common")
from dsplab import to_fixed, write_hex, read_hex

N, Q, R, P0 = 400, 8, 4000, 8191                     # <- change Q and R and re-run `make sim plot`

rng = np.random.default_rng(3)
n = np.arange(N)
truth = np.where(n < 200, 0.3, -0.2) + 0.05 * np.sin(2 * np.pi * n / 400)
z = to_fixed(truth + 0.15 * rng.standard_normal(N), 12, 11)
z_worst = np.where(np.arange(60) // 10 % 2, -2048, 2047)                  # rail to rail
TESTS = [(Q, R, z), (0, 1, z_worst), (8191, 8191, z_worst), (8191, 1, z_worst), (0, 8191, z)]


def kalman_float(z, q, r, p=P0):
    x, out = 0.0, []
    for zi in z / 2048:
        p = p + q                                    # predict
        k = p / (p + r)                              # gain
        x = x + k * (zi - x)                         # update the estimate
        p = (1 - k) * p                              # update the uncertainty
        out.append((x, k))
    return np.array(out).T


def kalman_int(z, q, r, p=P0):
    """Exactly what rtl/kalman1d.v does."""
    x, out = 0, []
    for zi in z:
        zi, pp = int(zi), p + q
        k = (pp << 14) // (pp + r)
        x = ((x << 14) + k * ((zi << 4) - x) + (1 << 13)) >> 14
        p = ((pp << 14) - k * pp + (1 << 13)) >> 14
        out.append((x, k))
    return np.array(out).T


if sys.argv[1] == "gen":
    os.makedirs("build", exist_ok=True)
    xk = [kalman_int(t[2], t[0], t[1]) for t in TESTS]
    write_hex("build/z.hex", np.concatenate([t[2] for t in TESTS]), 12)
    write_hex("build/qr.hex", np.concatenate([np.full(len(t[2]), t[0] << 13 | t[1]) for t in TESTS]), 28)
    write_hex("build/new.hex", np.concatenate([np.arange(len(t[2])) == 0 for t in TESTS]), 4)
    write_hex("build/golden.hex", np.concatenate([(x & 0xFFFF) << 15 | k for x, k in xk]), 32)
    open("build/params.vh", "w").write(f"`define NZ {sum(len(t[2]) for t in TESTS)}\n")
    xf, _ = kalman_float(z, Q, R)
    print(f"integer vs float estimate: largest difference {np.max(np.abs(xk[0][0] / 2**15 - xf)):.5f}")
else:
    import matplotlib; matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    d = read_hex("build/xk_rtl.hex", 32)[:N]
    x, k = (d >> 15) / 2**15, (d & 0x7FFF) / 2**14
    s = Q / 2 + np.sqrt(Q * Q / 4 + Q * R)           # steady state: the gain stops changing
    k_inf = s / (s + R)
    iir = np.zeros(N)                                # ... and the filter is a digital RC low-pass
    for i in range(N):
        iir[i] = (iir[i-1] if i else 0) + k_inf * (z[i] / 2048 - (iir[i-1] if i else 0))
    fig, ax = plt.subplots(2, 1, figsize=(9, 6), sharex=True, height_ratios=(2.2, 1))
    ax[0].plot(z / 2048, ".", ms=3, color="0.7", label="measurement z")
    ax[0].plot(truth, "k", lw=1.5, label="true value")
    ax[0].plot(iir, "C2--", lw=1.2, label=f"fixed-gain RC-style low-pass (K = {k_inf:.3f})")
    ax[0].plot(x, "C1", lw=2, label="Kalman estimate (RTL)")
    ax[0].legend(); ax[0].grid(alpha=.3)
    ax[1].semilogy(k, "C3", label="gain K (RTL)"); ax[1].axhline(k_inf, color="C2", ls="--")
    ax[1].set_xlabel("step n"); ax[1].legend(); ax[1].grid(alpha=.3)
    fig.tight_layout(); fig.savefig("build/kalman.png", dpi=110)
    rms = lambda e: np.sqrt(np.mean(e[20:200]**2))
    print(f"rms error, steps 20-200:  sensor {rms(z/2048-truth):.4f}   Kalman {rms(x-truth):.4f}")
    print("open build/kalman.png")
