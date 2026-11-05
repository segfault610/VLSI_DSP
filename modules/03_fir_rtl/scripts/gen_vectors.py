#!/usr/bin/env python3
"""Generate the default FIR design + test vectors (same as the end of 02_fixed_point.ipynb).
Run:  python3 scripts/gen_vectors.py      (writes vectors/)"""
import os, sys
import numpy as np
from scipy import signal
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "..", "common"))
from dsplab import to_fixed, export_fir_design

NTAPS, DW, CW = 8, 12, 12          # taps, input bits, coefficient bits
FX, FH = DW - 1, CW - 1            # Q0.11 for both
NSAMP, FS = 256, 48_000

h = signal.firwin(NTAPS, 6_000, fs=FS)                       # 8-tap low-pass, fc = 6 kHz
n = np.arange(NSAMP)
x = 0.45 * np.sin(2 * np.pi * 1_000 * n / FS) + 0.45 * np.sin(2 * np.pi * 15_000 * n / FS)

h_int = to_fixed(h, CW, FH)
x_int = to_fixed(x, DW, FX)
y_int, ow = export_fir_design(os.path.join(HERE, "..", "vectors"), h_int, x_int, DW, CW, FX, FH)
print(f"h_int = {h_int.tolist()}\nwrote vectors/ : {NSAMP} samples, output width {ow} bits")
