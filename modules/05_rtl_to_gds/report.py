#!/usr/bin/env python3
"""Summary of finished LibreLane runs.  report.py gds | build"""
import glob, json, os, sys

files = sorted(glob.glob("gds/*.json") if sys.argv[1] == "gds" else glob.glob("build/*/metrics.json"))
if not files:
    sys.exit("nothing in build/ yet: run  make gds DESIGN=mac  first")
print(f"\n{'design':<10}{'cells':>7}{'die um x um':>14}{'clock ns':>10}{'slack ns':>10}{'max MHz':>9}{'power mW':>10}   checks")
for f in files:
    name = os.path.basename(f)[:-5] if sys.argv[1] == "gds" else f.split("/")[1]
    m = json.load(open(f))
    w, h = m["design__die__bbox"].split()[2:]
    T = json.loads(open(f"designs/{name}.json").read())["CLOCK_PERIOD"]
    worst = lambda key: min(v for k, v in m.items() if k.startswith(key + "__corner:"))
    setup, hold = worst("timing__setup__ws"), worst("timing__hold__ws")
    bad = {"DRC": m["magic__drc_error__count"] + m["klayout__drc_error__count"], "LVS": m["design__lvs_error__count"],
           "antenna": m["antenna__violating__nets"], "setup": setup < 0, "hold": hold < 0,
           "slew": m["design__max_slew_violation__count"], "cap": m["design__max_cap_violation__count"]}
    failed = [k for k, v in bad.items() if v]
    print(f"{name:<10}{m['design__instance__count__stdcell']:>7}{float(w):>8.0f} x{float(h):>4.0f}{T:>10}{setup:>10.2f}"
          f"{1e3 / (T - setup):>9.0f}{m['power__total'] * 1e3:>10.2f}   " + ("all clean" if not failed else "FAILED: " + ", ".join(failed)))
print("\nslack and max MHz: the worst of 9 corners (slow transistors, 100 C, 1.60 V). Power: estimate at the clock shown, typical corner.")
