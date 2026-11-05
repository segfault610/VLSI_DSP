"""Minimal VCD reader + plotter, so waveforms can be viewed inside Jupyter (no GTKWave needed)."""
import numpy as np


def read_vcd(path, signals=None):
    """Return {signal_name: (times, values)}; values are ints (vectors) or NaN for x/z.
    `signals`: optional list of names (leaf names like 'y_out' or full 'tb_fir.dut.y_out')."""
    ids, scope, data, t = {}, [], {}, 0
    with open(path) as f:
        for line in f:
            tok = line.split()
            if not tok:
                continue
            if tok[0] == "$scope":
                scope.append(tok[2])
            elif tok[0] == "$upscope":
                scope.pop()
            elif tok[0] == "$var":
                code, name = tok[3], tok[4]
                full = ".".join(scope + [name])
                if signals is None or name in signals or full in signals:
                    ids.setdefault(code, []).append((full, int(tok[2])))
            elif tok[0].startswith("#"):
                t = int(tok[0][1:])
            elif tok[0][0] in "bB" and len(tok) > 1 and tok[1] in ids:
                bits = tok[0][1:]
                v = np.nan if any(c in bits for c in "xXzZ") else int(bits, 2)
                for full, w in ids[tok[1]]:
                    if not np.isnan(v) and v >> (w - 1):   # assume signed for vectors
                        v2 = v - (1 << w) if w > 1 else v
                    else:
                        v2 = v
                    data.setdefault(full, ([], []))
                    data[full][0].append(t); data[full][1].append(v2)
            elif tok[0][0] in "01xXzZ" and tok[0][1:] in ids:
                v = np.nan if tok[0][0] in "xXzZ" else int(tok[0][0])
                for full, _ in ids[tok[0][1:]]:
                    data.setdefault(full, ([], []))
                    data[full][0].append(t); data[full][1].append(v)
    return {k: (np.array(a), np.array(b, dtype=float)) for k, (a, b) in data.items()}


def plot_vcd(path, signals, tmax=None, analog=()):
    """Plot signals as stacked step waveforms. Names in `analog` are drawn as line plots."""
    import matplotlib.pyplot as plt
    d = read_vcd(path, signals)
    keys = [k for s in signals for k in d if k == s or k.endswith("." + s)]
    fig, axs = plt.subplots(len(keys), 1, sharex=True, figsize=(11, 1.4 * len(keys) + 0.6), squeeze=False)
    for ax, k in zip(axs[:, 0], keys):
        t, v = d[k]
        if tmax is not None:
            t, v = np.append(t, tmax), np.append(v, v[-1])
        ax.step(t, v, where="post") if k.split(".")[-1] not in analog else ax.plot(t, v)
        ax.set_ylabel(k.split(".")[-1], rotation=0, ha="right"); ax.grid(alpha=.3)
    axs[-1, 0].set_xlabel("time (VCD units, ps here)")
    if tmax is not None:
        axs[-1, 0].set_xlim(0, tmax)
    fig.tight_layout()
    return fig
