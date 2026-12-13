"""Draws the three RC filter testbenches of modules/02_analog_filters with real wires.
Top row: ideal R and C.  Bottom row: the same filter from sky130 poly resistors + MIM capacitors."""
import os
from schgen import Sch

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "modules", "02_analog_filters")


class Filt(Sch):
    n = 0

    def two_pin(self, kind, x, y, value, horizontal):
        """R or C centred on (x, y), pins 30 units away. Horizontal parts are rotated once."""
        Filt.n += 1
        rot = 1 if horizontal else 0
        if kind == "R":
            sym, p = "res.sym", f"name=R{Filt.n}\nvalue={value}\nfootprint=1206\ndevice=resistor\nm=1"
        elif kind == "C":
            sym, p = "capa.sym", f"name=C{Filt.n}\nm=1\nvalue={value}\nfootprint=1206\ndevice=\"ceramic capacitor\""
        elif kind == "RS":
            sym, p = ("sky130_fd_pr/res_xhigh_po_0p35.sym",
                      f"name=R{Filt.n}\nL={value}\nmodel=res_xhigh_po_0p35\nspiceprefix=X\nmult=1")
        else:
            sym, p = ("sky130_fd_pr/cap_mim_m3_1.sym",
                      f"name=C{Filt.n} model=cap_mim_m3_1 W={value} L={value} MF=1 spiceprefix=X")
        self.lines.append(f"C {{{sym}}} {x} {y} {rot} 0 {{{p}}}")
        if kind == "RS":                                  # body pin of the poly resistor -> ground
            bx, by = (x, y - 20) if horizontal else (x - 20, y)
            ex, ey = (x, y - 40) if horizontal else (x - 40, y)
            self.wire(bx, by, ex, ey, "0")
            if horizontal:
                self.lines.append(f"C {{gnd.sym}} {ex} {ey} 2 0 {{name=lb{Filt.n} lab=0}}")
            else:
                self.label(ex, ey, "0", "D")

    def stage(self, x, y, kinds, values, nin, nout):
        """One series + one shunt element. (x, y) = input end of the wire. Returns the output x."""
        self.two_pin(kinds[0], x + 70, y, values[0], True)
        self.wire(x, y, x + 40, y, nin)
        self.wire(x + 100, y, x + 240, y, nout)
        self.two_pin(kinds[1], x + 190, y + 70, values[1], False)
        self.wire(x + 190, y, x + 190, y + 40, nout)
        self.wire(x + 190, y + 100, x + 190, y + 130, "0")
        self.label(x + 190, y + 130, "0", "D")
        return x + 240


def tb(name, title, hint, stages, control):
    """stages: list of (kinds, ideal values, sky130 sizes)"""
    s = Filt(); Filt.n = 0
    s.text(title, -300, -330, 0.6)
    s.text(hint, -300, -280, 0.3)
    for row, y, pre, out in (("ideal R and C", -100, "", "out_ideal"), ("sky130 devices", 160, "S", "out")):
        s.text(row, -90, y - 85, 0.35)
        x, net = -120, "in"
        for i, (kinds, ideal, sized) in enumerate(stages):
            nxt = out if i == len(stages) - 1 else ("mid_ideal" if not pre else "mid")
            x = s.stage(x, y, [k + pre for k in kinds], sized if pre else ideal, net, nxt)
            net = nxt
        s.label(x, y, out, "R")
    s.wire(-120, -100, -120, 160, "in"); s.wire(-240, 30, -120, 30, "in")
    s.wire(-240, 30, -240, 50, "in"); s.label(-240, 30, "in", "L")
    s.lines.append("C {vsource.sym} -240 80 0 0 {name=Vin value=\"dc 0 ac 1\" savecurrent=false}")
    s.wire(-240, 110, -240, 130, "0"); s.label(-240, 130, "0", "D")
    s.corner(-300, 240)
    s.code("CONTROL", x + 130, -200, control)
    s.save(f"{OUT}/{name}.sch")


def ctl(name, measures):
    return f""".control
  save all
  ac dec 100 1k 1g
  let ideal_dB = vdb(out_ideal)
  let sky130_dB = vdb(out)
{measures}
  wrdata {name}.txt ideal_dB sky130_dB
  plot ideal_dB sky130_dB xlog ylimit -60 5 title '{name}'
.endc"""


# sky130: poly resistor 2 kOhm/square, 0.35 um wide -> L = R / 2k * 0.35.   MIM cap ~ 2 fF/um^2
tb("rc_lowpass", "RC low-pass:   H = 1 / (1 + jwRC),   fc = 1 / (2 pi R C) = 1.59 MHz",
   "R in series, C to ground. Try: double-click R or C, change its size, then Netlist + Simulate.",
   [("RC", ("100k", "1p"), (17.5, 22))],
   ctl("rc_lowpass", "  meas ac fc_ideal  when ideal_dB=-3.01 fall=1\n  meas ac fc_sky130 when sky130_dB=-3.01 fall=1"))

tb("rc_highpass", "RC high-pass:   H = jwRC / (1 + jwRC),   same R, C and fc: only the places are swapped",
   "C in series, R to ground. C blocks DC, so this is also how stages are AC-coupled.",
   [("CR", ("1p", "100k"), (22, 17.5))],
   ctl("rc_highpass", "  meas ac fc_ideal  when ideal_dB=-3.01 rise=1\n  meas ac fc_sky130 when sky130_dB=-3.01 rise=1"))

tb("rc_bandpass", "RC band-pass = high-pass (318 kHz) followed by low-pass (3.18 MHz)",
   "Stage 2 has 10x the impedance of stage 1, so it hardly loads it. Try R = 50k, C = 1p in stage 2: same fc, but a lower peak.",
   [("CR", ("10p", "50k"), (70, 8.75)), ("RC", ("500k", "0.1p"), (87.5, 6.8))],
   ctl("rc_bandpass", """  meas ac peak_ideal  max ideal_dB
  meas ac peak_sky130 max sky130_dB
  let lvl = peak_sky130 - 3.01
  meas ac f_low  when sky130_dB=lvl rise=1
  meas ac f_high when sky130_dB=lvl fall=1"""))
print("written")
