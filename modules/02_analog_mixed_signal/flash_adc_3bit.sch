v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {2e. Conceptual 3-bit Flash ADC: sky130 Reference Ladder + 7 Comparators} -460 -340 0 0 0.55 0.55 {}
T {8 equal sky130 poly resistors create 7 thresholds (vr1..vr7); 7 comparators quantize Vin in 1 step.} -460 -295 0 0 0.3 0.3 {}
C {vsource.sym} -320 -140 0 0 {name=VREF value=1.8 savecurrent=false}
N -320 -170 -320 -220 {lab=vref}
N -320 -220 -100 -220 {lab=vref}
C {lab_pin.sym} -210 -220 1 0 {name=p5 sig_type=std_logic lab=vref}
N -320 -110 -320 -90 {lab=0}
C {gnd.sym} -320 -90 0 0 {name=gnd1 lab=0}
C {vsource.sym} -320 60 0 0 {name=Vin value="pwl(0 0 10u 1.8)" savecurrent=false}
N -320 30 -320 10 {lab=vin}
C {lab_pin.sym} -320 10 1 0 {name=p10 sig_type=std_logic lab=vin}
N -320 90 -320 110 {lab=0}
C {gnd.sym} -320 110 0 0 {name=gnd2 lab=0}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} -100 -175 0 0 {name=Rref8
L=1.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N -120 -175 -140 -175 {lab=0}
C {gnd.sym} -140 -175 0 0 {name=gnd4 lab=0}
N -100 -220 -100 -205 {lab=vref}
N -100 -145 -100 -130 {lab=vr7}
N -100 -130 -40 -130 {lab=vr7}
C {lab_pin.sym} -40 -130 2 0 {name=p19 sig_type=std_logic lab=vr7}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} -100 -85 0 0 {name=Rref7
L=1.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N -120 -85 -140 -85 {lab=0}
C {gnd.sym} -140 -85 0 0 {name=gnd6 lab=0}
N -100 -130 -100 -115 {lab=vr7}
N -100 -55 -100 -40 {lab=vr6}
N -100 -40 -40 -40 {lab=vr6}
C {lab_pin.sym} -40 -40 2 0 {name=p26 sig_type=std_logic lab=vr6}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} -100 5 0 0 {name=Rref6
L=1.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N -120 5 -140 5 {lab=0}
C {gnd.sym} -140 5 0 0 {name=gnd8 lab=0}
N -100 -40 -100 -25 {lab=vr6}
N -100 35 -100 50 {lab=vr5}
N -100 50 -40 50 {lab=vr5}
C {lab_pin.sym} -40 50 2 0 {name=p33 sig_type=std_logic lab=vr5}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} -100 95 0 0 {name=Rref5
L=1.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N -120 95 -140 95 {lab=0}
C {gnd.sym} -140 95 0 0 {name=gnd10 lab=0}
N -100 50 -100 65 {lab=vr5}
N -100 125 -100 140 {lab=vr4}
N -100 140 -40 140 {lab=vr4}
C {lab_pin.sym} -40 140 2 0 {name=p40 sig_type=std_logic lab=vr4}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} -100 185 0 0 {name=Rref4
L=1.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N -120 185 -140 185 {lab=0}
C {gnd.sym} -140 185 0 0 {name=gnd12 lab=0}
N -100 140 -100 155 {lab=vr4}
N -100 215 -100 230 {lab=vr3}
N -100 230 -40 230 {lab=vr3}
C {lab_pin.sym} -40 230 2 0 {name=p47 sig_type=std_logic lab=vr3}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} -100 275 0 0 {name=Rref3
L=1.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N -120 275 -140 275 {lab=0}
C {gnd.sym} -140 275 0 0 {name=gnd14 lab=0}
N -100 230 -100 245 {lab=vr3}
N -100 305 -100 320 {lab=vr2}
N -100 320 -40 320 {lab=vr2}
C {lab_pin.sym} -40 320 2 0 {name=p54 sig_type=std_logic lab=vr2}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} -100 365 0 0 {name=Rref2
L=1.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N -120 365 -140 365 {lab=0}
C {gnd.sym} -140 365 0 0 {name=gnd16 lab=0}
N -100 320 -100 335 {lab=vr2}
N -100 395 -100 410 {lab=vr1}
N -100 410 -40 410 {lab=vr1}
C {lab_pin.sym} -40 410 2 0 {name=p61 sig_type=std_logic lab=vr1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} -100 455 0 0 {name=Rref1
L=1.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N -120 455 -140 455 {lab=0}
C {gnd.sym} -140 455 0 0 {name=gnd18 lab=0}
N -100 410 -100 425 {lab=vr1}
N -100 485 -100 500 {lab=0}
C {gnd.sym} -100 500 0 0 {name=gnd19 lab=0}
C {sky130_fd_pr/corner.sym} -420 240 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 120 -220 0 0 {name=COMPARATORS_AND_CONTROL only_toplevel=false value="* --- 7 conceptual comparators (smooth tanh step, 0 -> 1 V thermometer bits)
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
.endc"}
