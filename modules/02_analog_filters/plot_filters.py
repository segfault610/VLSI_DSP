#!/usr/bin/env python3
"""Compare the ngspice results with the formulas from notebook 01 -> simulations/filters.png"""
import sys
import numpy as np
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
sys.path.insert(0, "../../common")
from dsplab import load_wrdata

lp = lambda f, R, C: 1 / (1 + 2j * np.pi * f * R * C)
hp = lambda f, R, C: 1 - lp(f, R, C)
formula = {"rc_lowpass":  lambda f: lp(f, 100e3, 1e-12),
           "rc_highpass": lambda f: hp(f, 100e3, 1e-12),
           "rc_bandpass": lambda f: hp(f, 50e3, 10e-12) * lp(f, 500e3, 0.1e-12)}   # ignores loading

fig, ax = plt.subplots(1, 3, figsize=(13, 3.6), sharey=True)
for a, (name, H) in zip(ax, formula.items()):
    d = load_wrdata(f"simulations/{name}.txt", ["ideal", "sky130"])
    db = 20 * np.log10(np.abs(H(d["t"])))
    a.semilogx(d["t"], db, "k:", lw=3, label="NumPy formula")
    a.semilogx(d["t"], d["ideal"], label="ngspice, ideal R and C")
    a.semilogx(d["t"], d["sky130"], "--", label="ngspice, sky130 devices")
    a.axhline(-3, color="0.7", lw=.8); a.set_ylim(-50, 3); a.grid(alpha=.3)
    a.set_title(name); a.set_xlabel("Hz")
    print(f"{name:12s} largest difference ideal simulation vs formula: {np.max(np.abs(d['ideal'] - db)):.2f} dB")
ax[0].set_ylabel("dB"); ax[0].legend(fontsize=8)
fig.tight_layout(); fig.savefig("simulations/filters.png", dpi=110)
print("open simulations/filters.png")
