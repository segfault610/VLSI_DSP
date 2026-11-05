v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {5b - 4-bit ripple-carry adder from sky130 full-adder cells (sky130_fd_sc_hd__fa_1)} -260 -420 0 0 0.6 0.6 {}
T {Same sky130 library as Module 04. Yosys built the FIR adders from its XOR/MAJ/NAND cells; here: the full-adder cell.} -260 -370 0 0 0.3 0.3 {}
T {Carry ripples c0 -> c4: the delay grows linearly with the number of bits = the adder chain in your critical path.} -260 -345 0 0 0.3 0.3 {}
T {Exercise: copy a cell to build 8 bits, rewire, and re-measure t_carry.} -260 -320 0 0 0.3 0.3 {}
C {sky130_stdcells/fa_1.sym} 0 0 0 0 {name=XFA0 VGND=0 VNB=0 VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__}
N -60 -40 -90 -40 {lab=a0}
C {lab_pin.sym} -90 -40 0 0 {name=p6 sig_type=std_logic lab=a0}
N -60 0 -90 0 {lab=b0}
C {lab_pin.sym} -90 0 0 0 {name=p8 sig_type=std_logic lab=b0}
N -60 40 -90 40 {lab=c0}
C {lab_pin.sym} -90 40 0 0 {name=p10 sig_type=std_logic lab=c0}
N 60 -40 90 -40 {lab=c1}
C {lab_pin.sym} 90 -40 2 0 {name=p12 sig_type=std_logic lab=c1}
N 60 40 90 40 {lab=s0}
C {lab_pin.sym} 90 40 2 0 {name=p14 sig_type=std_logic lab=s0}
C {sky130_stdcells/fa_1.sym} 260 0 0 0 {name=XFA1 VGND=0 VNB=0 VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__}
N 200 -40 170 -40 {lab=a1}
C {lab_pin.sym} 170 -40 0 0 {name=p17 sig_type=std_logic lab=a1}
N 200 0 170 0 {lab=b1}
C {lab_pin.sym} 170 0 0 0 {name=p19 sig_type=std_logic lab=b1}
N 200 40 170 40 {lab=c1}
C {lab_pin.sym} 170 40 0 0 {name=p21 sig_type=std_logic lab=c1}
N 320 -40 350 -40 {lab=c2}
C {lab_pin.sym} 350 -40 2 0 {name=p23 sig_type=std_logic lab=c2}
N 320 40 350 40 {lab=s1}
C {lab_pin.sym} 350 40 2 0 {name=p25 sig_type=std_logic lab=s1}
C {sky130_stdcells/fa_1.sym} 520 0 0 0 {name=XFA2 VGND=0 VNB=0 VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__}
N 460 -40 430 -40 {lab=a2}
C {lab_pin.sym} 430 -40 0 0 {name=p28 sig_type=std_logic lab=a2}
N 460 0 430 0 {lab=b2}
C {lab_pin.sym} 430 0 0 0 {name=p30 sig_type=std_logic lab=b2}
N 460 40 430 40 {lab=c2}
C {lab_pin.sym} 430 40 0 0 {name=p32 sig_type=std_logic lab=c2}
N 580 -40 610 -40 {lab=c3}
C {lab_pin.sym} 610 -40 2 0 {name=p34 sig_type=std_logic lab=c3}
N 580 40 610 40 {lab=s2}
C {lab_pin.sym} 610 40 2 0 {name=p36 sig_type=std_logic lab=s2}
C {sky130_stdcells/fa_1.sym} 780 0 0 0 {name=XFA3 VGND=0 VNB=0 VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__}
N 720 -40 690 -40 {lab=a3}
C {lab_pin.sym} 690 -40 0 0 {name=p39 sig_type=std_logic lab=a3}
N 720 0 690 0 {lab=b3}
C {lab_pin.sym} 690 0 0 0 {name=p41 sig_type=std_logic lab=b3}
N 720 40 690 40 {lab=c3}
C {lab_pin.sym} 690 40 0 0 {name=p43 sig_type=std_logic lab=c3}
N 840 -40 870 -40 {lab=c4}
C {lab_pin.sym} 870 -40 2 0 {name=p45 sig_type=std_logic lab=c4}
N 840 40 870 40 {lab=s3}
C {lab_pin.sym} 870 40 2 0 {name=p47 sig_type=std_logic lab=s3}
C {sky130_fd_pr/corner.sym} -260 -260 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} -40 -260 0 0 {name=STDCELLS only_toplevel=false value="tcleval(.include $::SKYWATER_STDCELLS/sky130_fd_sc_hd.spice)"}
C {code_shown.sym} 1050 -260 0 0 {name=CONTROL only_toplevel=false value="* --- stimulus: A=1111, B=0000, carry-in toggles -> worst-case ripple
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
.endc"}
