v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {2a. RC Band-Pass: High-Pass (318 kHz) -> Low-Pass (3.18 MHz)} -300 -330 0 0 0.55 0.55 {}
T {Stage 2 has 10x higher impedance to avoid loading Stage 1.} -300 -280 0 0 0.3 0.3 {}
T {Ideal R and C} -90 -185 0 0 0.35 0.35 {}
C {capa.sym} -50 -100 1 0 {name=C1
m=1
value=10p
footprint=1206
device="ceramic capacitor"}
N -120 -100 -80 -100 {lab=in}
N -20 -100 120 -100 {lab=mid_ideal}
C {res.sym} 70 -30 0 0 {name=R2
value=50k
footprint=1206
device=resistor
m=1}
N 70 -100 70 -60 {lab=mid_ideal}
N 70 0 70 30 {lab=0}
C {gnd.sym} 70 30 0 0 {name=gnd3 lab=0}
C {res.sym} 190 -100 1 0 {name=R4
value=500k
footprint=1206
device=resistor
m=1}
N 120 -100 160 -100 {lab=mid_ideal}
N 220 -100 360 -100 {lab=out_ideal}
C {capa.sym} 310 -30 0 0 {name=C5
m=1
value=0.1p
footprint=1206
device="ceramic capacitor"}
N 310 -100 310 -60 {lab=out_ideal}
N 310 0 310 30 {lab=0}
C {gnd.sym} 310 30 0 0 {name=gnd6 lab=0}
C {lab_pin.sym} 360 -100 2 0 {name=p17 sig_type=std_logic lab=out_ideal}
T {sky130 poly resistor + MIM capacitor} -90 75 0 0 0.35 0.35 {}
C {sky130_fd_pr/cap_mim_m3_1.sym} -50 160 1 0 {name=C7 model=cap_mim_m3_1 W=70 L=70 MF=1 spiceprefix=X}
N -120 160 -80 160 {lab=in}
N -20 160 120 160 {lab=mid}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 70 230 0 0 {name=R8
L=8.75
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 50 230 30 230 {lab=0}
C {gnd.sym} 30 230 0 0 {name=gnd9 lab=0}
N 70 160 70 200 {lab=mid}
N 70 260 70 290 {lab=0}
C {gnd.sym} 70 290 0 0 {name=gnd10 lab=0}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 190 160 1 0 {name=R11
L=87.5
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 190 140 190 120 {lab=0}
C {gnd.sym} 190 120 2 0 {name=gnd12 lab=0}
N 120 160 160 160 {lab=mid}
N 220 160 360 160 {lab=out}
C {sky130_fd_pr/cap_mim_m3_1.sym} 310 230 0 0 {name=C13 model=cap_mim_m3_1 W=6.8 L=6.8 MF=1 spiceprefix=X}
N 310 160 310 200 {lab=out}
N 310 260 310 290 {lab=0}
C {gnd.sym} 310 290 0 0 {name=gnd14 lab=0}
C {lab_pin.sym} 360 160 2 0 {name=p37 sig_type=std_logic lab=out}
N -120 -100 -120 160 {lab=in}
N -240 30 -120 30 {lab=in}
N -240 30 -240 50 {lab=in}
C {lab_pin.sym} -240 30 0 0 {name=p41 sig_type=std_logic lab=in}
C {vsource.sym} -240 80 0 0 {name=Vin value="dc 0 ac 1" savecurrent=false}
N -240 110 -240 130 {lab=0}
C {gnd.sym} -240 130 0 0 {name=gnd15 lab=0}
C {sky130_fd_pr/corner.sym} -300 240 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 490 -200 0 0 {name=CONTROL only_toplevel=false value=".control
  save all
  ac dec 100 1k 1g
  let ideal_dB = vdb(out_ideal)
  let sky130_dB = vdb(out)
  meas ac peak_ideal  max ideal_dB
  meas ac peak_sky130 max sky130_dB
  let lvl = peak_sky130 - 3.01
  meas ac f_low  when sky130_dB=lvl rise=1
  meas ac f_high when sky130_dB=lvl fall=1
  wrdata rc_bandpass.txt ideal_dB sky130_dB
  plot ideal_dB sky130_dB xlog ylimit -60 5 title 'rc_bandpass'
.endc"}
