v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {2d. Conceptual 4-bit R-2R Ladder DAC using sky130 Poly Resistors} -340 -220 0 0 0.55 0.55 {}
T {Only TWO resistor ratios (R and 2R) -> binary-weighted output Vout = VDD * (D / 16) for codes 0..15.} -340 -175 0 0 0.3 0.3 {}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} -160 0 1 0 {name=Rterm
L=3.5
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N -160 -20 -160 -40 {lab=0}
C {gnd.sym} -160 -40 2 0 {name=gnd2 lab=0}
N -220 0 -190 0 {lab=0}
C {gnd.sym} -220 0 0 0 {name=gnd3 lab=0}
N -130 0 -60 0 {lab=n0}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} -60 90 0 0 {name=R2_0
L=3.5
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N -80 90 -100 90 {lab=0}
C {gnd.sym} -100 90 0 0 {name=gnd5 lab=0}
N -60 0 -60 60 {lab=n0}
N -60 120 -60 190 {lab=b0}
C {lab_pin.sym} -60 155 2 0 {name=p13 sig_type=std_logic lab=b0}
C {vsource.sym} -60 220 0 0 {name=Vb0 value="pulse(0 1.8 1u 5n 5n 995n 2u)" savecurrent=false}
N -60 250 -60 270 {lab=0}
C {gnd.sym} -60 270 0 0 {name=gnd6 lab=0}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 30 0 1 0 {name=R1_0
L=1.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 30 -20 30 -40 {lab=0}
C {gnd.sym} 30 -40 2 0 {name=gnd8 lab=0}
N -60 0 0 0 {lab=n0}
N 60 0 120 0 {lab=n1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 120 90 0 0 {name=R2_1
L=3.5
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 100 90 80 90 {lab=0}
C {gnd.sym} 80 90 0 0 {name=gnd10 lab=0}
N 120 0 120 60 {lab=n1}
N 120 120 120 190 {lab=b1}
C {lab_pin.sym} 120 155 2 0 {name=p27 sig_type=std_logic lab=b1}
C {vsource.sym} 120 220 0 0 {name=Vb1 value="pulse(0 1.8 2u 5n 5n 1995n 4u)" savecurrent=false}
N 120 250 120 270 {lab=0}
C {gnd.sym} 120 270 0 0 {name=gnd11 lab=0}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 210 0 1 0 {name=R1_1
L=1.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 210 -20 210 -40 {lab=0}
C {gnd.sym} 210 -40 2 0 {name=gnd13 lab=0}
N 120 0 180 0 {lab=n1}
N 240 0 300 0 {lab=n2}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 300 90 0 0 {name=R2_2
L=3.5
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 280 90 260 90 {lab=0}
C {gnd.sym} 260 90 0 0 {name=gnd15 lab=0}
N 300 0 300 60 {lab=n2}
N 300 120 300 190 {lab=b2}
C {lab_pin.sym} 300 155 2 0 {name=p41 sig_type=std_logic lab=b2}
C {vsource.sym} 300 220 0 0 {name=Vb2 value="pulse(0 1.8 4u 5n 5n 3995n 8u)" savecurrent=false}
N 300 250 300 270 {lab=0}
C {gnd.sym} 300 270 0 0 {name=gnd16 lab=0}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 390 0 1 0 {name=R1_2
L=1.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 390 -20 390 -40 {lab=0}
C {gnd.sym} 390 -40 2 0 {name=gnd18 lab=0}
N 300 0 360 0 {lab=n2}
N 420 0 480 0 {lab=vout}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 480 90 0 0 {name=R2_3
L=3.5
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 460 90 440 90 {lab=0}
C {gnd.sym} 440 90 0 0 {name=gnd20 lab=0}
N 480 0 480 60 {lab=vout}
N 480 120 480 190 {lab=b3}
C {lab_pin.sym} 480 155 2 0 {name=p55 sig_type=std_logic lab=b3}
C {vsource.sym} 480 220 0 0 {name=Vb3 value="pulse(0 1.8 8u 5n 5n 7995n 16u)" savecurrent=false}
N 480 250 480 270 {lab=0}
C {gnd.sym} 480 270 0 0 {name=gnd21 lab=0}
N 480 0 560 0 {lab=vout}
C {lab_pin.sym} 560 0 2 0 {name=p60 sig_type=std_logic lab=vout}
C {sky130_fd_pr/corner.sym} -340 160 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 630 -140 0 0 {name=CONTROL only_toplevel=false value=".control
  save v(b0) v(b1) v(b2) v(b3) v(vout)
  tran 10n 16u
  meas tran v_code0  find v(vout) at=0.5u
  meas tran v_code8  find v(vout) at=8.5u
  meas tran v_code15 find v(vout) at=15.5u
  wrdata r2r_dac_4bit.txt v(vout) v(b3) v(b2) v(b1) v(b0)
  plot v(vout) title '4-bit sky130 R-2R DAC Staircase (codes 0..15)'
.endc"}
