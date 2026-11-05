import sys
sys.path.insert(0, sys.path[0])
from schgen import Sch, fet

import os
M5 = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "modules", "05_cmos_circuits")
INC_STD = "tcleval(.include $::SKYWATER_STDCELLS/sky130_fd_sc_hd.spice)"

# ---------------------------------------------------------------- a) inverter
s = Sch()
s.text("5a - CMOS inverter (sky130, 1.8 V)", -560, -380, 0.6)
s.text("Try: double-click a transistor and change W, then re-run (Netlist + Simulate).", -560, -330, 0.3)
# transistors: supply/body pins via labels, gates and drains drawn as real wires
s.place("sky130_fd_pr/pfet_01v8.sym", 0, -90, fet("pfet", "M2", 2), {"S": "VDD", "B": "VDD"})
s.place("sky130_fd_pr/nfet_01v8.sym", 0, 90, fet("nfet", "M1", 1), {"S": "0", "B": "0"})
s.wire(20, -60, 20, 60, "out")                    # drain to drain
s.wire(20, 0, 160, 0, "out")                      # output node
s.wire(-20, -90, -60, -90, "in"); s.wire(-60, -90, -60, 90, "in"); s.wire(-60, 90, -20, 90, "in")
s.wire(-120, 0, -60, 0, "in")
s.label(-120, 0, "in", "L"); s.label(160, 0, "out", "R")
s.place("capa.sym", 240, 60, "name=CL\nm=1\nvalue=10f\nfootprint=1206\ndevice=\"ceramic capacitor\"", {"p": "out", "m": "0"})
s.place("vsource.sym", -540, 60, "name=VDD value=1.8 savecurrent=false", {"p": "VDD", "m": "0"})
s.place("vsource.sym", -400, 60, "name=Vin value=\"dc 0 pulse(0 1.8 0.5n 50p 50p 1n 2n)\" savecurrent=false",
        {"p": "in", "m": "0"})
s.corner(-560, -250)
s.code("CONTROL", 380, -260, """.option savecurrents
.control
  save all
  * ---- 1. DC sweep -> voltage transfer characteristic (VTC)
  dc Vin 0 1.8 0.005
  meas dc VM when v(out)=v(in)
  let gain = deriv(v(out))
  meas dc gain_max min gain
  wrdata inv_vtc.txt v(out)
  plot v(out) v(in) title 'Inverter VTC'
  * ---- 2. Transient -> propagation delay
  tran 1p 5n
  meas tran tphl trig v(in) val=0.9 rise=1 targ v(out) val=0.9 fall=1
  meas tran tplh trig v(in) val=0.9 fall=1 targ v(out) val=0.9 rise=1
  let tpd = (tphl + tplh) / 2
  print tpd
  wrdata inv_tran.txt v(in) v(out)
  plot v(in) v(out) title 'Inverter transient'
.endc""")
s.save(f"{M5}/a_inverter/tb_inverter.sch")

# ---------------------------------------------------------------- b) ripple-carry adder
s = Sch()
s.text("5b - 4-bit ripple-carry adder from sky130 full-adder cells (sky130_fd_sc_hd__fa_1)", -260, -420, 0.6)
s.text("Same sky130 library as Module 04. Yosys built the FIR adders from its XOR/MAJ/NAND cells; here: the full-adder cell.", -260, -370, 0.3)
s.text("Carry ripples c0 -> c4: the delay grows linearly with the number of bits = the adder chain in your critical path.", -260, -345, 0.3)
s.text("Exercise: copy a cell to build 8 bits, rewire, and re-measure t_carry.", -260, -320, 0.3)
for i in range(4):
    x = i * 260
    props = f"name=XFA{i} VGND=0 VNB=0 VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__"
    s.place("sky130_stdcells/fa_1.sym", x, 0, props,
            {"A": f"a{i}", "B": f"b{i}", "CIN": f"c{i}", "COUT": f"c{i+1}", "SUM": f"s{i}"})
s.corner(-260, -260)
s.code("STDCELLS", -40, -260, INC_STD)
s.code("CONTROL", 1050, -260, """* --- stimulus: A=1111, B=0000, carry-in toggles -> worst-case ripple
VDD VDD 0 1.8
Va0 a0 0 1.8
Va1 a1 0 1.8
Va2 a2 0 1.8
Va3 a3 0 1.8
Vb0 b0 0 0
Vb1 b1 0 0
Vb2 b2 0 0
Vb3 b3 0 0
Vc0 c0 0 pulse(0 1.8 1n 50p 50p 2n 4n)
CL4 c4 0 5f
.control
  save all
  tran 1p 6n
  meas tran t_carry trig v(c0) val=0.9 rise=1 targ v(c4) val=0.9 rise=1
  meas tran t_sum3  trig v(c0) val=0.9 rise=1 targ v(s3) val=0.9 fall=1
  wrdata rca_tran.txt v(c0) v(c1) v(c2) v(c3) v(c4) v(s3)
  plot v(c0) v(c1)+2 v(c2)+4 v(c3)+6 v(c4)+8 title 'Carry ripple (offset)'
.endc""")
s.save(f"{M5}/b_ripple_adder/tb_ripple_adder.sch")

# ---------------------------------------------------------------- c) switched-capacitor IIR
s = Sch()
s.text("5c - Passive switched-capacitor IIR low-pass: y[n] = a*y[n-1] + (1-a)*x[n],  a = Ch/(Cs+Ch)", -1000, -420, 0.6)
s.text("phi1: Cs samples x[n].   phi2: Cs shares charge with Ch.   fs = 1 MHz (non-overlapping clocks)", -1000, -370, 0.3)
s.text("Analyse the result in ../05_cmos_analysis.ipynb (section 5c) and compare with scipy.signal.lfilter", -1000, -340, 0.3)
s.place("sky130_fd_pr/nfet_01v8.sym", 0, 0, fet("nfet", "S1", 1), {"D": "in", "G": "phi1", "S": "a", "B": "0"})
s.place("sky130_fd_pr/nfet_01v8.sym", 200, 0, fet("nfet", "S2", 1), {"D": "a", "G": "phi2", "S": "out", "B": "0"})
s.place("capa.sym", 80, 160, "name=Cs\nm=1\nvalue=100f\nfootprint=1206\ndevice=\"ceramic capacitor\"", {"p": "a", "m": "0"})
s.place("capa.sym", 300, 160, "name=Ch\nm=1\nvalue=900f\nfootprint=1206\ndevice=\"ceramic capacitor\"", {"p": "out", "m": "0"})
s.place("vsource.sym", -960, 120, "name=Vin value=\"pwl(0 0.3 10u 0.3 10.05u 0.7)\" savecurrent=false", {"p": "in", "m": "0"})
s.place("vsource.sym", -660, 120, "name=Vphi1 value=\"pulse(0 1.8 20n 5n 5n 430n 1u)\" savecurrent=false", {"p": "phi1", "m": "0"})
s.place("vsource.sym", -360, 120, "name=Vphi2 value=\"pulse(0 1.8 520n 5n 5n 430n 1u)\" savecurrent=false", {"p": "phi2", "m": "0"})
s.corner(-1000, -260)
s.code("CONTROL", 450, -260, """.ic v(out)=0.3 v(a)=0.3
.control
  save all
  tran 2n 60u uic
  wrdata sc_iir.txt v(in) v(a) v(out) v(phi1) v(phi2)
  plot v(in) v(out) title 'SC IIR step response'
.endc""")
s.save(f"{M5}/c_sc_filter/tb_sc_filter.sch")
print("written")
