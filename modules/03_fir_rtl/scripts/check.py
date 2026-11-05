#!/usr/bin/env python3
"""Compare the RTL output (build/y_rtl.hex) with the Python golden model (vectors/y_golden.hex).
Usage: python3 scripts/check.py [--plot]"""
import os, re, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "..", "common"))
from dsplab import read_hex

root = os.path.join(HERE, "..")
vh = open(os.path.join(root, "vectors", "fir_coeffs.vh")).read()
ow = int(re.search(r"`define FIR_OW (\d+)", vh).group(1))
gold = read_hex(os.path.join(root, "vectors", "y_golden.hex"), ow)
try:
    rtl = read_hex(os.path.join(root, "build", "y_rtl.hex"), ow)
except FileNotFoundError:
    sys.exit("No build/y_rtl.hex - run `make sim` first.")
except ValueError:
    sys.exit("FAIL  ❌  the RTL output contains X (unknown) values.\n"
             "   hint: is `acc` ever computed?  Fill in the TODOs in rtl/fir_direct.v\n"
             "   (or catch up with:  make SRC=solutions)")

if len(rtl) == 0:
    sys.exit("FAIL  ❌  the design produced no outputs (out_valid never went high).\n"
             "   hint: check your valid pipeline (e.g. p_valid <= x_valid)")
if len(rtl) < len(gold):
    print(f"WARNING: RTL produced {len(rtl)} outputs, expected {len(gold)}")
n = min(len(rtl), len(gold))
bad = np.nonzero(rtl[:n] != gold[:n])[0]
if n and not len(bad) and len(rtl) >= len(gold):
    print(f"PASS  ✅  all {n} outputs match the Python golden model bit-for-bit")
else:
    print(f"FAIL  ❌  {len(bad)} of {n} outputs differ")
    for i in bad[:8]:
        print(f"   n={i:4d}  rtl={rtl[i]:>10d}  golden={gold[i]:>10d}")
    if np.all(rtl == 0):
        print("   hint: output is always 0 - did you fill in the TODOs in rtl/fir_direct.v?")

if "--plot" in sys.argv:
    import matplotlib; matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    plt.figure(figsize=(10, 3)); plt.plot(gold, label="golden"); plt.plot(rtl, "--", label="rtl")
    plt.legend(); plt.tight_layout(); plt.savefig(os.path.join(root, "build", "check.png"))
    print("plot -> build/check.png")
sys.exit(0 if n and not len(bad) else 1)
