"""Read ngspice `wrdata` text files (columns: x1 y1 x2 y2 ...)."""
import numpy as np


def load_wrdata(path, names):
    """Return {'t': x_axis, name0: y0, name1: y1, ...} for a file written by
    `wrdata file v(a) v(b) ...` (ngspice repeats the x column before every vector)."""
    d = np.loadtxt(path)
    out = {"t": d[:, 0]}
    for i, n in enumerate(names):
        out[n] = d[:, 2 * i + 1]
    return out
