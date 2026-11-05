"""Tiny xschem .sch writer: place symbols, connect pins with short wire stubs + net labels."""
HDR = "v {xschem version=3.4.4 file_version=1.2}\nG {}\nK {}\nV {}\nS {}\nE {}\n"

PINS = {  # pin offsets for rotation 0
    "sky130_fd_pr/nfet_01v8.sym": {"D": (20, -30), "G": (-20, 0), "S": (20, 30), "B": (20, 0)},
    "sky130_fd_pr/pfet_01v8.sym": {"S": (20, -30), "G": (-20, 0), "D": (20, 30), "B": (20, 0)},
    "sky130_stdcells/fa_1.sym": {"A": (-60, -40), "B": (-60, 0), "CIN": (-60, 40),
                                 "COUT": (60, -40), "SUM": (60, 40)},
    "vsource.sym": {"p": (0, -30), "m": (0, 30)},
    "capa.sym": {"p": (0, -30), "m": (0, 30)},
}
FET_T = ("ad=\"expr('int((@nf + 1)/2) * @W / @nf * 0.29')\" "
         "pd=\"expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')\" "
         "as=\"expr('int((@nf + 2)/2) * @W / @nf * 0.29')\" "
         "ps=\"expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')\" "
         "nrd=\"expr('0.29 / @W ')\" nrs=\"expr('0.29 / @W ')\" sa=0 sb=0 sd=0")


def fet(kind, name, W, L=0.15, nf=1):
    return (f"name={name}\nW={W}\nL={L}\nnf={nf}\nmult=1\n{FET_T}\n"
            f"model={kind}_01v8\nspiceprefix=X\n")


class Sch:
    def __init__(self):
        self.lines = []

    def text(self, s, x, y, size=0.4):
        self.lines.append(f"T {{{s}}} {x} {y} 0 0 {size} {size} {{}}")

    def wire(self, x1, y1, x2, y2, lab):
        self.lines.append(f"N {x1} {y1} {x2} {y2} {{lab={lab}}}")

    def label(self, x, y, lab, side):
        # side: direction the stub leaves the pin: L, R, U, D
        rot, flip = {"L": (0, 0), "R": (2, 0), "U": (1, 0), "D": (3, 0)}[side]
        if lab == "0":
            self.lines.append(f"C {{gnd.sym}} {x} {y} 0 0 {{name=l{len(self.lines)} lab=0}}")
        else:
            self.lines.append(f"C {{lab_pin.sym}} {x} {y} {rot} {flip} "
                              f"{{name=p{len(self.lines)} sig_type=std_logic lab={lab}}}")

    def place(self, sym, x, y, props, nets, stub=30):
        self.lines.append(f"C {{{sym}}} {x} {y} 0 0 {{{props}}}")
        for pin, net in nets.items():
            dx, dy = PINS[sym][pin]
            px, py = x + dx, y + dy
            if sym.endswith(("vsource.sym", "capa.sym")) or (pin in "DS" and "fet" in sym):
                side = "U" if dy < 0 else "D"
            elif "fet" in sym and pin == "B":
                side = "R"
            else:
                side = "L" if dx < 0 else "R"
            ex, ey = {"L": (px - stub, py), "R": (px + stub, py),
                      "U": (px, py - stub), "D": (px, py + stub)}[side]
            self.wire(px, py, ex, ey, net)
            self.label(ex, ey, net, side)

    def code(self, name, x, y, value):
        v = value.replace("\\", "\\\\").replace("{", "\\{").replace("}", "\\}").replace('"', '\\"')
        self.lines.append(f"C {{code_shown.sym}} {x} {y} 0 0 "
                          f"{{name={name} only_toplevel=false value=\"{v}\"}}")

    def corner(self, x, y):
        self.lines.append(f"C {{sky130_fd_pr/corner.sym}} {x} {y} 0 0 "
                          f"{{name=CORNER only_toplevel=false corner=tt}}")

    def save(self, path):
        open(path, "w").write(HDR + "\n".join(self.lines) + "\n")
