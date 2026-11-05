"""Fixed-point helpers (two's complement, Q-format).

A signed Qm.f number with W = 1 + m + f bits stores the integer  round(x * 2**f).
In this course we mostly use Q0.f ("Q1.f" in some books): W = 1 + f, range [-1, 1).
"""
import numpy as np


def qformat_str(total_bits, frac_bits):
    return f"Q{total_bits - frac_bits - 1}.{frac_bits} ({total_bits}-bit signed)"


def to_fixed(x, total_bits, frac_bits, rounding="round", overflow="saturate"):
    """Real -> integer code.  rounding: 'round' | 'floor' (truncate);
    overflow: 'saturate' | 'wrap' (what plain hardware adders do)."""
    x = np.asarray(x, dtype=float) * (1 << frac_bits)
    q = np.round(x) if rounding == "round" else np.floor(x)
    lo, hi = -(1 << (total_bits - 1)), (1 << (total_bits - 1)) - 1
    q = q.astype(np.int64)
    if overflow == "saturate":
        return np.clip(q, lo, hi)
    m = 1 << total_bits                       # wrap-around (two's complement overflow)
    return ((q - lo) % m) + lo


def from_fixed(q, frac_bits):
    """Integer code -> real value."""
    return np.asarray(q, dtype=float) / (1 << frac_bits)
