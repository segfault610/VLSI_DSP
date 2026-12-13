#!/usr/bin/env python3
"""Copy a liberty file without the cells real flows mark 'dont_use' (works with any Yosys
version, unlike the -dont_use option).  Usage: filter_lib.py in.lib out.lib"""
import re, sys
DONT_USE = re.compile(r"lpflow|probe|_0$|clkbuf|clkinv|clkdly|dlygate|dlymetal|bufbuf|einv|ebufn|conb")

src, dst = sys.argv[1:3]
text = open(src).read()
out, i, removed = [], 0, 0
for m in re.finditer(r'^\s*cell\s*\(\s*"?([\w]+)"?\s*\)\s*\{', text, re.M):
    if m.start() < i:
        continue
    name = m.group(1)
    if not DONT_USE.search(name.replace("sky130_fd_sc_hd__", "")):
        continue
    depth, j = 0, m.end() - 1                     # find the matching closing brace
    while True:
        c = text[j]
        depth += (c == "{") - (c == "}")
        j += 1
        if depth == 0:
            break
    out.append(text[i:m.start()]); i = j; removed += 1
out.append(text[i:])
open(dst, "w").write("".join(out))
print(f"filter_lib: removed {removed} dont_use cells -> {dst}")
