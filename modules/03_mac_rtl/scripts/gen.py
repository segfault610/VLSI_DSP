#!/usr/bin/env python3
"""Stimulus + golden results for tb_mac.v  (writes build/)."""
import os
import numpy as np

rng = np.random.default_rng(1)
LO, HI = -2048, 2047                                        # 12-bit signed range

# each entry: one dot product (a-vector, b-vector)
runs = [([3], [4]), ([1, 2, 3], [4, 5, 6]), ([-5, 7], [3, -2]),
        ([LO] * 256, [LO] * 256),                           # worst case: needs all 8 guard bits
        ([HI] * 256, [LO] * 256)]
runs += [(rng.integers(LO, HI + 1, n), rng.integers(LO, HI + 1, n)) for n in (1, 8, 31, 64, 200)]

stim, gold, acc = [], [], 0
for a, b in runs:
    for i, (ai, bi) in enumerate(zip(a, b)):
        ai, bi = int(ai), int(bi)
        acc = ai * bi if i == 0 else acc + ai * bi
        stim.append((i == 0, 1, ai, bi)); gold.append(acc)
        if rng.random() < 0.2:                              # idle cycle: en = 0 must hold acc
            stim.append((1, 0, 1234, -77)); gold.append(acc)

os.makedirs("build", exist_ok=True)
with open("build/stim.hex", "w") as f:
    for s, e, a, b in stim:
        f.write(f"{s << 25 | e << 24 | (a & 0xFFF) << 12 | (b & 0xFFF):07x}\n")
with open("build/golden.hex", "w") as f:
    for acc in gold:
        y = min(max((acc + 1024) >> 11, LO), HI)            # round, then saturate
        f.write(f"{(acc & 0xFFFFFFFF) << 12 | (y & 0xFFF):011x}\n")
open("build/params.vh", "w").write(f"`define NCYC {len(stim)}\n")
