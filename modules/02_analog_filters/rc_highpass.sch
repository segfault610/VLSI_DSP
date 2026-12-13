v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {RC high-pass:   H = jwRC / (1 + jwRC),   same R, C and fc: only the places are swapped} -300 -330 0 0 0.6 0.6 {}
T {C in series, R to ground. C blocks DC, so this is also how stages are AC-coupled.} -300 -280 0 0 0.3 0.3 {}
T {ideal R and C} -90 -185 0 0 0.35 0.35 {}
C {capa.sym} -50 -100 1 0 {name=C1
m=1
value=1p
footprint=1206
device="ceramic capacitor"}
N -120 -100 -80 -100 {lab=in}
N -20 -100 120 -100 {lab=out_ideal}
C {res.sym} 70 -30 0 0 {name=R2
value=100k
footprint=1206
device=resistor
m=1}
N 70 -100 70 -60 {lab=out_ideal}
N 70 0 70 30 {lab=0}
C {gnd.sym} 70 30 0 0 {name=l9 lab=0}
C {lab_pin.sym} 120 -100 2 0 {name=p10 sig_type=std_logic lab=out_ideal}
T {sky130 devices} -90 75 0 0 0.35 0.35 {}
C {sky130_fd_pr/cap_mim_m3_1.sym} -50 160 1 0 {name=C3 model=cap_mim_m3_1 W=22 L=22 MF=1 spiceprefix=X}
N -120 160 -80 160 {lab=in}
N -20 160 120 160 {lab=out}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 70 230 0 0 {name=R4
L=17.5
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 50 230 30 230 {lab=0}
C {gnd.sym} 30 230 0 0 {name=l17 lab=0}
N 70 160 70 200 {lab=out}
N 70 260 70 290 {lab=0}
C {gnd.sym} 70 290 0 0 {name=l20 lab=0}
C {lab_pin.sym} 120 160 2 0 {name=p21 sig_type=std_logic lab=out}
N -120 -100 -120 160 {lab=in}
N -240 30 -120 30 {lab=in}
N -240 30 -240 50 {lab=in}
C {lab_pin.sym} -240 30 0 0 {name=p25 sig_type=std_logic lab=in}
C {vsource.sym} -240 80 0 0 {name=Vin value="dc 0 ac 1" savecurrent=false}
N -240 110 -240 130 {lab=0}
C {gnd.sym} -240 130 0 0 {name=l28 lab=0}
C {sky130_fd_pr/corner.sym} -300 240 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 250 -200 0 0 {name=CONTROL only_toplevel=false value=".control
  save all
  ac dec 100 1k 1g
  let ideal_dB = vdb(out_ideal)
  let sky130_dB = vdb(out)
  meas ac fc_ideal  when ideal_dB=-3.01 rise=1
  meas ac fc_sky130 when sky130_dB=-3.01 rise=1
  wrdata rc_highpass.txt ideal_dB sky130_dB
  plot ideal_dB sky130_dB xlog ylimit -60 5 title 'rc_highpass'
.endc"}
