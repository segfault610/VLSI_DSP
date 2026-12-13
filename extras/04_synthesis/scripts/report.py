#!/usr/bin/env python3
"""Summarise Yosys/ABC logs: cells, area, critical-path delay, fmax, latency."""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
BUILD = os.path.join(HERE, "..", "build")
SRC = {"fir_direct": "../../03_fir_rtl/solutions/fir_direct.v",
       "fir_transposed": "../rtl/fir_transposed.v",
       "fir_pipelined": f"../{os.environ.get('PIPE', 'rtl')}/fir_pipelined.v"}

args = sys.argv[1:]
if args[0] == "--build":          # logs of another module (used by modules/03_mac_rtl)
    BUILD, args = args[1], args[2:]
rows = []
for d in args:
    log = open(os.path.join(BUILD, f"{d}.log")).read()
    area = float(re.findall(r"Chip area for (?:top )?module '\\?\w+':\s*([\d.]+)", log)[-1])
    delays = re.findall(r"Delay\s*=\s*([\d.]+)\s*ps", log)
    delay = float(delays[-1]) if delays else float("nan")
    cells = {}
    stat = log[log.rfind("Printing statistics"):]
    pairs = re.findall(r"^\s+(sky130_fd_sc_hd__\w+)\s+(\d+)\s*$", stat, re.M)           # yosys <= 0.4x
    pairs += [(n, c) for c, n in re.findall(r"^\s+(\d+)\s+[\d.E+-]+\s+(sky130_fd_sc_hd__\w+)", stat, re.M)]
    for name, cnt in pairs:
        cells[name] = int(cnt)
    ff = sum(v for k, v in cells.items() if re.search(r"__(dfxtp|dfrtp|dfstp|dfbbp|edfxtp)", k))
    xor = sum(v for k, v in cells.items() if re.search(r"__x(n)?or", k))
    srcs = [os.path.join(HERE, SRC[d])] if d in SRC else [f"solutions/{d}.v", f"rtl/{d}.v"]
    src = next((f for f in srcs if os.path.exists(f)), None)
    lat = re.search(r"Latency:\s*(\d+)", open(src).read()) if src else None
    rows.append((d, sum(cells.values()), ff, xor, area, delay, lat.group(1) if lat else "-"))

print(f"\n{'design':<16}{'cells':>7}{'FFs':>6}{'XOR':>7}{'area um^2':>12}{'delay ps':>10}{'fmax MHz':>10}{'latency':>9}")
print("-" * 77)
for d, n, ff, xo, a, t, lat in rows:
    print(f"{d:<16}{n:>7}{ff:>6}{xo:>7}{a:>12.0f}{t:>10.0f}{1e6 / t:>10.0f}{lat:>9}")
print("\ndelay = longest logic path between registers (sky130 tt corner, ABC estimate, no wires)")
