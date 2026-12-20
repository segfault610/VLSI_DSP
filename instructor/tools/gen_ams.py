"""Generate all Analog & Mixed-Signal (AMS) schematics for Module 02 using sky130 devices.

Every schematic uses real drawn wires (not virtual-only labels) and simulates cleanly
in open-source xschem + ngspice + SkyWater sky130A:
  1. rc_lowpass.sch       - Anti-aliasing / reconstruction RC low-pass (ideal vs. sky130)
  2. rc_highpass.sch      - AC-coupling / RC high-pass (ideal vs. sky130)
  3. rc_bandpass.sch      - Cascaded RC band-pass (ideal vs. sky130)
  4. sample_hold.sch      - CMOS Sample-and-Hold: NMOS-only switch vs. CMOS Transmission Gate
  5. cmos_mixer.sch       - 4-MOSFET Passive Double-Balanced CMOS Switching Mixer (sky130)
  6. r2r_dac_4bit.sch     - Conceptual 4-bit R-2R Ladder DAC using sky130 poly resistors
  7. flash_adc_3bit.sch   - Conceptual 3-bit Flash ADC (sky130 reference ladder + comparators)
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from schgen import Sch, fet

OUT = os.path.join(
    os.path.dirname(os.path.abspath(__file__)),
    "..", "..", "modules", "02_analog_mixed_signal",
)
os.makedirs(OUT, exist_ok=True)


class AmsSch(Sch):
    """Helper subclass for fully-wired sky130 xschem schematics."""

    def __init__(self):
        super().__init__()
        self.part_idx = 0

    def inst(self, sym, x, y, rot, flip, props):
        """Place a raw xschem symbol instance with no automatic stubs."""
        self.lines.append(f"C {{{sym}}} {x} {y} {rot} {flip} {{{props}}}")

    def gnd(self, x, y, rot=0):
        self.part_idx += 1
        self.lines.append(f"C {{gnd.sym}} {x} {y} {rot} 0 {{name=gnd{self.part_idx} lab=0}}")

    def two_pin(self, kind, x, y, value, horizontal=False, name_override=None):
        """Place ideal or sky130 R/C centered at (x, y) with pins +/-30 units away."""
        self.part_idx += 1
        rot = 1 if horizontal else 0
        if kind == "R":
            nm = name_override or f"R{self.part_idx}"
            sym = "res.sym"
            p = f"name={nm}\nvalue={value}\nfootprint=1206\ndevice=resistor\nm=1"
        elif kind == "C":
            nm = name_override or f"C{self.part_idx}"
            sym = "capa.sym"
            p = f"name={nm}\nm=1\nvalue={value}\nfootprint=1206\ndevice=\"ceramic capacitor\""
        elif kind == "RS":
            nm = name_override or f"R{self.part_idx}"
            sym = "sky130_fd_pr/res_xhigh_po_0p35.sym"
            p = f"name={nm}\nL={value}\nmodel=res_xhigh_po_0p35\nspiceprefix=X\nmult=1"
        elif kind == "CS":
            nm = name_override or f"C{self.part_idx}"
            sym = "sky130_fd_pr/cap_mim_m3_1.sym"
            p = f"name={nm} model=cap_mim_m3_1 W={value} L={value} MF=1 spiceprefix=X"
        else:
            raise ValueError(f"Unknown kind: {kind}")

        self.lines.append(f"C {{{sym}}} {x} {y} {rot} 0 {{{p}}}")
        # Connect polysilicon resistor substrate/body pin to ground (0)
        if kind == "RS":
            bx, by = (x, y - 20) if horizontal else (x - 20, y)
            ex, ey = (x, y - 40) if horizontal else (x - 40, y)
            self.wire(bx, by, ex, ey, "0")
            if horizontal:
                self.gnd(ex, ey, rot=2)
            else:
                self.gnd(ex, ey, rot=0)

    def rc_stage(self, x, y, kinds, values, nin, nout):
        """One series + one shunt passive stage. Returns output x coordinate."""
        self.two_pin(kinds[0], x + 70, y, values[0], horizontal=True)
        self.wire(x, y, x + 40, y, nin)
        self.wire(x + 100, y, x + 240, y, nout)
        self.two_pin(kinds[1], x + 190, y + 70, values[1], horizontal=False)
        self.wire(x + 190, y, x + 190, y + 40, nout)
        self.wire(x + 190, y + 100, x + 190, y + 130, "0")
        self.gnd(x + 190, y + 130)
        return x + 240


# ============================================================================
# 1. Anti-Aliasing & Reconstruction RC Filters (ideal vs. sky130) — fully wired
# ============================================================================
def build_rc_filter(name, title, hint, stages, control):
    s = AmsSch()
    s.text(title, -300, -330, 0.55)
    s.text(hint, -300, -280, 0.30)
    for row, y, pre, out in (
        ("Ideal R and C", -100, "", "out_ideal"),
        ("sky130 poly resistor + MIM capacitor", 160, "S", "out"),
    ):
        s.text(row, -90, y - 85, 0.35)
        x, net = -120, "in"
        for i, (kinds, ideal, sized) in enumerate(stages):
            nxt = out if i == len(stages) - 1 else ("mid_ideal" if not pre else "mid")
            x = s.rc_stage(x, y, [k + pre for k in kinds], sized if pre else ideal, net, nxt)
            net = nxt
        s.label(x, y, out, "R")
    s.wire(-120, -100, -120, 160, "in")
    s.wire(-240, 30, -120, 30, "in")
    s.wire(-240, 30, -240, 50, "in")
    s.label(-240, 30, "in", "L")
    s.inst("vsource.sym", -240, 80, 0, 0, 'name=Vin value="dc 0 ac 1" savecurrent=false')
    s.wire(-240, 110, -240, 130, "0")
    s.gnd(-240, 130)
    s.corner(-300, 240)
    s.code("CONTROL", x + 130, -200, control)
    s.save(os.path.join(OUT, f"{name}.sch"))


def rc_ctl(name, measures):
    return f""".control
  save all
  ac dec 100 1k 1g
  let ideal_dB = vdb(out_ideal)
  let sky130_dB = vdb(out)
{measures}
  wrdata {name}.txt ideal_dB sky130_dB
  plot ideal_dB sky130_dB xlog ylimit -60 5 title '{name}'
.endc"""


build_rc_filter(
    "rc_lowpass",
    "2a. Anti-Aliasing RC Low-Pass:  H(jw) = 1/(1+jwRC),  fc = 1.59 MHz",
    "Ideal (top) vs. sky130 poly resistor & MIM cap (bottom). Try corner=ll / hh.",
    [("RC", ("100k", "1p"), (17.5, 22))],
    rc_ctl(
        "rc_lowpass",
        "  meas ac fc_ideal  when ideal_dB=-3.01 fall=1\n"
        "  meas ac fc_sky130 when sky130_dB=-3.01 fall=1",
    ),
)

build_rc_filter(
    "rc_highpass",
    "2a. AC-Coupling RC High-Pass:  H(jw) = jwRC/(1+jwRC),  fc = 1.59 MHz",
    "C in series, R to ground. Blocks DC offset between analog stages.",
    [("CR", ("1p", "100k"), (22, 17.5))],
    rc_ctl(
        "rc_highpass",
        "  meas ac fc_ideal  when ideal_dB=-3.01 rise=1\n"
        "  meas ac fc_sky130 when sky130_dB=-3.01 rise=1",
    ),
)

build_rc_filter(
    "rc_bandpass",
    "2a. RC Band-Pass: High-Pass (318 kHz) -> Low-Pass (3.18 MHz)",
    "Stage 2 has 10x higher impedance to avoid loading Stage 1.",
    [("CR", ("10p", "50k"), (70, 8.75)), ("RC", ("500k", "0.1p"), (87.5, 6.8))],
    rc_ctl(
        "rc_bandpass",
        "  meas ac peak_ideal  max ideal_dB\n"
        "  meas ac peak_sky130 max sky130_dB\n"
        "  let lvl = peak_sky130 - 3.01\n"
        "  meas ac f_low  when sky130_dB=lvl rise=1\n"
        "  meas ac f_high when sky130_dB=lvl fall=1",
    ),
)


# ============================================================================
# 2. CMOS Sample-and-Hold (sky130 NMOS vs. Transmission Gate) — FULLY WIRED
# ============================================================================
def build_sample_hold():
    """
    Pin geometry note for sky130_fd_pr/nfet_01v8.sym and pfet_01v8.sym:
      rot=0:  D/S_top = (+20, -30), G = (-20, 0), S/D_bot = (+20, +30), B = (+20, 0)
      rot=1 (90 deg CW): (x,y)->(-y, x)
              D/S_left = (+30, +20), G = (0, -20), S/D_right = (-30, +20), B = (0, +20)
      rot=3 (270 deg CW / 90 CCW): (x,y)->(y, -x)
              D/S_left = (-30, -20), G = (0, +20), S/D_right = (+30, -20), B = (0, -20)
    We use rot=1 for horizontal NMOS (gate up, body down) and rot=3 for horizontal PMOS (gate down, body up)
    so the transmission gate looks just like a textbook pass-transistor pair!
    """
    s = AmsSch()
    s.text("2b. CMOS Sample-and-Hold (Track-and-Hold) in sky130 (VDD = 1.8 V)", -420, -340, 0.55)
    s.text("Top: NMOS-only switch (clips near VDD - Vthn). Bottom: CMOS Transmission Gate (rail-to-rail).", -420, -295, 0.30)

    # --- Top row: NMOS-only switch at (0, -140), rot=1 -> pins: (-30,-120) & (+30,-120), G=(0,-160), B=(0,-120)
    s.text("NMOS-only Sampler", -60, -225, 0.35)
    s.inst("sky130_fd_pr/nfet_01v8.sym", 0, -140, 1, 0, fet("nfet", "MN_only", 2.0, 0.15))
    # Body down to GND
    s.wire(0, -120, 0, -90, "0")
    s.gnd(0, -90)
    # Switch right pin (+30, -120) -> hold cap CH_nmos at (180, -40) -> output label v_nmos
    s.wire(30, -120, 260, -120, "v_nmos")
    s.label(260, -120, "v_nmos", "R")
    s.two_pin("CS", 180, -40, 22, horizontal=False, name_override="CH_nmos")
    s.wire(180, -120, 180, -70, "v_nmos")
    s.wire(180, -10, 180, 10, "0")
    s.gnd(180, 10)

    # --- Bottom row: CMOS Transmission Gate (NMOS on top at (0, 80) rot=1, PMOS below at (0, 260) rot=3)
    # MN_tg at (0, 80) rot=1: S=(-30,100), D=(+30,100), G=(0,60), B=(0,100)
    # MP_tg at (0, 260) rot=3: S=(-30,240), D=(+30,240), G=(0,280), B=(0,240)
    s.text("CMOS Transmission Gate Sampler", -90, 20, 0.35)
    s.inst("sky130_fd_pr/nfet_01v8.sym", 0, 80, 1, 0, fet("nfet", "MN_tg", 2.0, 0.15))
    s.inst("sky130_fd_pr/pfet_01v8.sym", 0, 260, 3, 0, fet("pfet", "MP_tg", 4.0, 0.15))
    # MN_tg body -> GND; MP_tg body -> VDD label
    s.wire(0, 100, 0, 130, "0")
    s.gnd(0, 130)
    s.wire(0, 240, 0, 205, "vdd")
    s.label(0, 205, "vdd", "U")
    # Parallel input & output wires connecting MN_tg and MP_tg
    s.wire(-60, 100, -30, 100, "vin")
    s.wire(-60, 240, -30, 240, "vin")
    s.wire(-60, 100, -60, 240, "vin")
    s.wire(30, 100, 80, 100, "v_tg")
    s.wire(30, 240, 80, 240, "v_tg")
    s.wire(80, 100, 80, 240, "v_tg")
    # Output wire to hold cap CH_tg at (180, 250)
    s.wire(80, 170, 260, 170, "v_tg")
    s.label(260, 170, "v_tg", "R")
    s.two_pin("CS", 180, 250, 22, horizontal=False, name_override="CH_tg")
    s.wire(180, 170, 180, 220, "v_tg")
    s.wire(180, 280, 180, 300, "0")
    s.gnd(180, 300)

    # --- Shared input bus: Vin source wired directly to both samplers!
    s.wire(-140, -120, -30, -120, "vin")
    s.wire(-140, -120, -140, 170, "vin")
    s.wire(-140, 170, -60, 170, "vin")
    s.wire(-220, 20, -140, 20, "vin")
    s.label(-220, 20, "vin", "L")
    s.inst("vsource.sym", -220, 50, 0, 0, 'name=Vin value="sin(0.9 0.75 100k)" savecurrent=false')
    s.wire(-220, 80, -220, 100, "0")
    s.gnd(-220, 100)

    # --- Clock wires: Vclk wired directly to MN_only gate (0,-160) & MN_tg gate (0,60)
    s.wire(-340, -190, 0, -190, "clk")
    s.wire(0, -190, 0, -160, "clk")
    s.wire(-100, -190, -100, 60, "clk")
    s.wire(-100, 60, 0, 60, "clk")
    s.wire(-340, -190, -340, -130, "clk")
    s.label(-340, -190, "clk", "L")
    s.inst("vsource.sym", -340, -100, 0, 0, 'name=Vclk value="pulse(0 1.8 0 2n 2n 480n 1u)" savecurrent=false')
    s.wire(-340, -70, -340, -50, "0")
    s.gnd(-340, -50)

    # --- Complementary clock Vclkb wired directly to MP_tg gate (0, 280)
    s.wire(-340, 280, 0, 280, "clkb")
    s.wire(-340, 280, -340, 310, "clkb")
    s.label(-340, 280, "clkb", "L")
    s.inst("vsource.sym", -340, 340, 0, 0, 'name=Vclkb value="pulse(1.8 0 0 2n 2n 480n 1u)" savecurrent=false')
    s.wire(-340, 370, -340, 390, "0")
    s.gnd(-340, 390)

    # --- VDD source cleanly separated to the left
    s.inst("vsource.sym", -460, 340, 0, 0, "name=VDD value=1.8 savecurrent=false")
    s.wire(-460, 310, -460, 290, "vdd")
    s.label(-460, 290, "vdd", "U")
    s.wire(-460, 370, -460, 390, "0")
    s.gnd(-460, 390)

    s.corner(-460, 120)
    s.code("CONTROL", 350, -220, """.ic v(v_nmos)=0.9 v(v_tg)=0.9
.control
  save v(vin) v(v_nmos) v(v_tg) v(clk)
  tran 5n 20u uic
  meas tran vmax_in   max v(vin)    from=5u to=20u
  meas tran vmax_nmos max v(v_nmos) from=5u to=20u
  meas tran vmax_tg   max v(v_tg)   from=5u to=20u
  wrdata sample_hold.txt v(vin) v(v_nmos) v(v_tg) v(clk)
  plot v(vin) v(v_nmos) v(v_tg) title 'Sample-and-Hold: NMOS vs CMOS Transmission Gate'
.endc""")
    s.save(os.path.join(OUT, "sample_hold.sch"))


# ============================================================================
# 3. 4-MOSFET Passive Double-Balanced CMOS Switching Mixer — FULLY WIRED
# ============================================================================
def build_cmos_mixer():
    """
    4-MOSFET passive switching quad wired horizontally (rot=1: S=(-30,+20), D=(+30,+20), G=(0,-20), B=(0,+20)):
      M1 at (0, -140): vinp -> voutp, gate=lo
      M3 at (0,  -40): vinp -> voutm, gate=lob
      M4 at (0,   60): vinm -> voutp, gate=lob
      M2 at (0,  160): vinm -> voutm, gate=lo
    All input rails, output rails, load R/C, and LO lines are wired cleanly with orthogonal wires.
    """
    s = AmsSch()
    s.text("2c. Passive Double-Balanced CMOS Switching Mixer in sky130", -460, -340, 0.55)
    s.text("Switching quad flips differential input (fin = 200 kHz) at fLO = 1 MHz -> sidebands at 0.8 & 1.2 MHz.", -460, -295, 0.30)

    # Place 4 horizontal sky130 NMOS switches stacked vertically with generous vertical spacing (140 units)
    # At (0, yc) rot=1: left=(-30, yc+20), right=(+30, yc+20), gate=(0, yc-20), body=(0, yc+20)
    fets = [
        ("M1", -210, "vinp", "voutp", "lo"),
        ("M3",  -70, "vinp", "voutm", "lob"),
        ("M4",   70, "vinm", "voutp", "lob"),
        ("M2",  210, "vinm", "voutm", "lo"),
    ]
    for nm, yc, n_in, n_out, gnet in fets:
        s.inst("sky130_fd_pr/nfet_01v8.sym", 0, yc, 1, 0, fet("nfet", nm, 4.0, 0.15))
        # Body down 20 units to local GND
        s.wire(0, yc + 20, 0, yc + 40, "0")
        s.gnd(0, yc + 40)
        # Gate up 20 units with clear gate label
        s.wire(0, yc - 20, 0, yc - 40, gnet)
        s.label(0, yc - 40, gnet, "U")

    # Input vertical rails: vinp feeds M1 (-190) & M3 (-50); vinm feeds M4 (90) & M2 (230)
    s.wire(-100, -190, -30, -190, "vinp")
    s.wire(-100, -50, -30, -50, "vinp")
    s.wire(-100, -190, -100, -50, "vinp")
    s.wire(-220, -120, -100, -120, "vinp")
    s.label(-220, -120, "vinp", "L")

    s.wire(-100, 90, -30, 90, "vinm")
    s.wire(-100, 230, -30, 230, "vinm")
    s.wire(-100, 90, -100, 230, "vinm")
    s.wire(-220, 160, -100, 160, "vinm")
    s.label(-220, 160, "vinm", "L")

    # Output vertical buses:
    # voutp connects M1 (+30, -190) and M4 (+30, 90) along x=100
    s.wire(30, -190, 100, -190, "voutp")
    s.wire(30, 90, 100, 90, "voutp")
    s.wire(100, -190, 100, 90, "voutp")
    s.wire(100, -190, 320, -190, "voutp")
    s.label(320, -190, "voutp", "R")

    # voutm connects M3 (+30, -50) and M2 (+30, 230) along x=140
    s.wire(30, -50, 140, -50, "voutm")
    s.wire(30, 230, 140, 230, "voutm")
    s.wire(140, -50, 140, 230, "voutm")
    s.wire(140, 230, 320, 230, "voutm")
    s.label(320, 230, "voutm", "R")

    # Load resistors to Vcm & parasitic caps to GND wired directly on voutp/voutm rails
    s.two_pin("R", 200, -80, "10k", horizontal=False, name_override="RLp")
    s.wire(200, -190, 200, -110, "voutp")
    s.wire(200, -50, 200, 20, "vcm")

    s.two_pin("R", 200, 120, "10k", horizontal=False, name_override="RLm")
    s.wire(200, 230, 200, 150, "voutm")
    s.wire(200, 90, 200, 20, "vcm")
    s.wire(200, 20, 240, 20, "vcm")
    s.label(240, 20, "vcm", "R")

    s.two_pin("C", 280, -80, "0.5p", horizontal=False, name_override="CLp")
    s.wire(280, -190, 280, -110, "voutp")
    s.wire(280, -50, 280, -30, "0")
    s.gnd(280, -30)

    s.two_pin("C", 280, 120, "0.5p", horizontal=False, name_override="CLm")
    s.wire(280, 230, 280, 150, "voutm")
    s.wire(280, 90, 280, 70, "0")
    s.gnd(280, 70, rot=2)

    # Sources: Vinp & Vinm wired directly onto their input rails!
    s.inst("vsource.sym", -220, -90, 0, 0, 'name=Vinp value="sin(0.6 0.25 200k)" savecurrent=false')
    s.wire(-220, -60, -220, -40, "0")
    s.gnd(-220, -40)

    s.inst("vsource.sym", -220, 190, 0, 0, 'name=Vinm value="sin(0.6 -0.25 200k)" savecurrent=false')
    s.wire(-220, 220, -220, 240, "0")
    s.gnd(-220, 240)

    # Vcm, Vlo, Vlob sources neatly arranged on the left
    s.inst("vsource.sym", -380, -140, 0, 0, "name=Vcm value=0.6 savecurrent=false")
    s.wire(-380, -170, -380, -190, "vcm"); s.label(-380, -190, "vcm", "U")
    s.wire(-380, -110, -380, -90, "0"); s.gnd(-380, -90)

    s.inst("vsource.sym", -380, 0, 0, 0, 'name=Vlo value="pulse(0 1.8 0 2n 2n 498n 1u)" savecurrent=false')
    s.wire(-380, -30, -380, -50, "lo"); s.label(-380, -50, "lo", "U")
    s.wire(-380, 30, -380, 50, "0"); s.gnd(-380, 50)

    s.inst("vsource.sym", -380, 150, 0, 0, 'name=Vlob value="pulse(1.8 0 0 2n 2n 498n 1u)" savecurrent=false')
    s.wire(-380, 120, -380, 100, "lob"); s.label(-380, 100, "lob", "U")
    s.wire(-380, 180, -380, 200, "0"); s.gnd(-380, 200)

    s.corner(-460, 260)
    s.code("CONTROL", 410, -220, """.control
  save v(vinp) v(vinm) v(voutp) v(voutm) v(lo)
  tran 10n 50u uic
  let vin_diff  = v(vinp) - v(vinm)
  let vout_diff = v(voutp) - v(voutm)
  meas tran vout_pp pp vout_diff from=10u to=30u
  wrdata cmos_mixer.txt vin_diff vout_diff v(lo)
  plot vin_diff vout_diff title 'Passive CMOS Mixer (fin=200kHz, fLO=1MHz)'
.endc""")
    s.save(os.path.join(OUT, "cmos_mixer.sch"))


# ============================================================================
# 4. Conceptual 4-bit R-2R Ladder DAC using sky130 poly resistors — FULLY WIRED
# ============================================================================
def build_r2r_dac():
    s = AmsSch()
    s.text("2d. Conceptual 4-bit R-2R Ladder DAC using sky130 Poly Resistors", -340, -220, 0.55)
    s.text("Only TWO resistor ratios (R and 2R) -> binary-weighted output Vout = VDD * (D / 16) for codes 0..15.", -340, -175, 0.30)

    L_R = 1.75
    L_2R = 3.50

    # Shunt termination 2R at left end (n0 -> GND)
    s.two_pin("RS", -160, 0, L_2R, horizontal=True, name_override="Rterm")
    s.wire(-220, 0, -190, 0, "0")
    s.gnd(-220, 0)
    s.wire(-130, 0, -60, 0, "n0")

    nodes = ["n0", "n1", "n2", "vout"]
    bits = ["b0", "b1", "b2", "b3"]
    xs = [-60, 120, 300, 480]
    periods = [(1, 2), (2, 4), (4, 8), (8, 16)]

    for idx, (x, nd, bit, (pw, per)) in enumerate(zip(xs, nodes, bits, periods)):
        # Vertical 2R directly wired down to its digital bit voltage source Vb{idx}!
        s.two_pin("RS", x, 90, L_2R, horizontal=False, name_override=f"R2_{idx}")
        s.wire(x, 0, x, 60, nd)
        s.wire(x, 120, x, 190, bit)
        s.label(x, 155, bit, "R")
        pw_ns = pw * 1000 - 5
        val = f"pulse(0 1.8 {pw}u 5n 5n {pw_ns}n {per}u)"
        s.inst("vsource.sym", x, 220, 0, 0, f'name=Vb{idx} value="{val}" savecurrent=false')
        s.wire(x, 250, x, 270, "0")
        s.gnd(x, 270)
        # Horizontal R to next ladder node
        if idx < 3:
            nxt = nodes[idx + 1]
            s.two_pin("RS", x + 90, 0, L_R, horizontal=True, name_override=f"R1_{idx}")
            s.wire(x, 0, x + 60, 0, nd)
            s.wire(x + 120, 0, xs[idx + 1], 0, nxt)

    s.wire(480, 0, 560, 0, "vout")
    s.label(560, 0, "vout", "R")

    s.corner(-340, 160)
    s.code("CONTROL", 630, -140, """.control
  save v(b0) v(b1) v(b2) v(b3) v(vout)
  tran 10n 16u
  meas tran v_code0  find v(vout) at=0.5u
  meas tran v_code8  find v(vout) at=8.5u
  meas tran v_code15 find v(vout) at=15.5u
  wrdata r2r_dac_4bit.txt v(vout) v(b3) v(b2) v(b1) v(b0)
  plot v(vout) title '4-bit sky130 R-2R DAC Staircase (codes 0..15)'
.endc""")
    s.save(os.path.join(OUT, "r2r_dac_4bit.sch"))


# ============================================================================
# 5. Conceptual 3-bit Flash ADC (sky130 reference ladder + 7 comparators)
# ============================================================================
def build_flash_adc():
    s = AmsSch()
    s.text("2e. Conceptual 3-bit Flash ADC: sky130 Reference Ladder + 7 Comparators", -460, -340, 0.55)
    s.text("8 equal sky130 poly resistors create 7 thresholds (vr1..vr7); 7 comparators quantize Vin in 1 step.", -460, -295, 0.30)

    L_UNIT = 1.75
    x_lad = -100
    y_top = -220
    step_y = 90

    # Wire VREF directly to top of resistor ladder!
    s.inst("vsource.sym", -320, -140, 0, 0, "name=VREF value=1.8 savecurrent=false")
    s.wire(-320, -170, -320, y_top, "vref")
    s.wire(-320, y_top, x_lad, y_top, "vref")
    s.label(-210, y_top, "vref", "U")
    s.wire(-320, -110, -320, -90, "0")
    s.gnd(-320, -90)

    # Input ramp Vin
    s.inst("vsource.sym", -320, 60, 0, 0, 'name=Vin value="pwl(0 0 10u 1.8)" savecurrent=false')
    s.wire(-320, 30, -320, 10, "vin")
    s.label(-320, 10, "vin", "U")
    s.wire(-320, 90, -320, 110, "0")
    s.gnd(-320, 110)

    # 8-resistor sky130 vertical reference ladder
    for k in range(8):
        yc = y_top + k * step_y + 45
        top_net = "vref" if k == 0 else f"vr{8 - k}"
        bot_net = "0" if k == 7 else f"vr{7 - k}"
        s.two_pin("RS", x_lad, yc, L_UNIT, horizontal=False, name_override=f"Rref{8 - k}")
        s.wire(x_lad, yc - 45, x_lad, yc - 30, top_net)
        s.wire(x_lad, yc + 30, x_lad, yc + 45, bot_net)
        if bot_net != "0":
            s.wire(x_lad, yc + 45, x_lad + 60, yc + 45, bot_net)
            s.label(x_lad + 60, yc + 45, bot_net, "R")
        else:
            s.gnd(x_lad, yc + 45)

    s.corner(-420, 240)
    s.code("COMPARATORS_AND_CONTROL", 120, -220, """* --- 7 conceptual comparators (smooth tanh step, 0 -> 1 V thermometer bits)
Bcmp1 t1 0 V = 0.5 * (1 + tanh(200 * (v(vin) - v(vr1))))
Bcmp2 t2 0 V = 0.5 * (1 + tanh(200 * (v(vin) - v(vr2))))
Bcmp3 t3 0 V = 0.5 * (1 + tanh(200 * (v(vin) - v(vr3))))
Bcmp4 t4 0 V = 0.5 * (1 + tanh(200 * (v(vin) - v(vr4))))
Bcmp5 t5 0 V = 0.5 * (1 + tanh(200 * (v(vin) - v(vr5))))
Bcmp6 t6 0 V = 0.5 * (1 + tanh(200 * (v(vin) - v(vr6))))
Bcmp7 t7 0 V = 0.5 * (1 + tanh(200 * (v(vin) - v(vr7))))
* --- Thermometer sum = 3-bit digital code D in [0..7], and quantized voltage Vq
Bcode d_code 0 V = v(t1) + v(t2) + v(t3) + v(t4) + v(t5) + v(t6) + v(t7)
Bvq   vq     0 V = (1.8 / 8.0) * v(d_code)

.control
  save v(vin) v(vq) v(d_code) v(vr1) v(vr4) v(vr7) v(t1) v(t4) v(t7)
  tran 10n 10u
  let q_err = v(vin) - v(vq)
  meas tran vr4_mid find v(vr4) at=5u
  meas tran d_mid   find v(d_code) at=5u
  wrdata flash_adc_3bit.txt v(vin) v(vq) v(d_code) q_err
  plot v(vin) v(vq) title '3-bit Flash ADC: Input Ramp vs Quantized Staircase'
.endc""")
    s.save(os.path.join(OUT, "flash_adc_3bit.sch"))


build_sample_hold()
build_cmos_mixer()
build_r2r_dac()
build_flash_adc()
print("All 7 fully-wired Module 02 AMS schematics generated in", OUT)
