v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {2c. Passive Double-Balanced CMOS Switching Mixer in sky130} -460 -340 0 0 0.55 0.55 {}
T {Switching quad flips differential input (fin = 200 kHz) at fLO = 1 MHz -> sidebands at 0.8 & 1.2 MHz.} -460 -295 0 0 0.3 0.3 {}
C {sky130_fd_pr/nfet_01v8.sym} 0 -210 1 0 {name=M1
W=4.0
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')" as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')" ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')" nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')" sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
N 0 -190 0 -170 {lab=0}
C {gnd.sym} 0 -170 0 0 {name=gnd1 lab=0}
N 0 -230 0 -250 {lab=lo}
C {lab_pin.sym} 0 -250 1 0 {name=p6 sig_type=std_logic lab=lo}
C {sky130_fd_pr/nfet_01v8.sym} 0 -70 1 0 {name=M3
W=4.0
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')" as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')" ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')" nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')" sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
N 0 -50 0 -30 {lab=0}
C {gnd.sym} 0 -30 0 0 {name=gnd2 lab=0}
N 0 -90 0 -110 {lab=lob}
C {lab_pin.sym} 0 -110 1 0 {name=p11 sig_type=std_logic lab=lob}
C {sky130_fd_pr/nfet_01v8.sym} 0 70 1 0 {name=M4
W=4.0
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')" as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')" ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')" nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')" sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
N 0 90 0 110 {lab=0}
C {gnd.sym} 0 110 0 0 {name=gnd3 lab=0}
N 0 50 0 30 {lab=lob}
C {lab_pin.sym} 0 30 1 0 {name=p16 sig_type=std_logic lab=lob}
C {sky130_fd_pr/nfet_01v8.sym} 0 210 1 0 {name=M2
W=4.0
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')" as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')" ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')" nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')" sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
N 0 230 0 250 {lab=0}
C {gnd.sym} 0 250 0 0 {name=gnd4 lab=0}
N 0 190 0 170 {lab=lo}
C {lab_pin.sym} 0 170 1 0 {name=p21 sig_type=std_logic lab=lo}
N -100 -190 -30 -190 {lab=vinp}
N -100 -50 -30 -50 {lab=vinp}
N -100 -190 -100 -50 {lab=vinp}
N -220 -120 -100 -120 {lab=vinp}
C {lab_pin.sym} -220 -120 0 0 {name=p26 sig_type=std_logic lab=vinp}
N -100 90 -30 90 {lab=vinm}
N -100 230 -30 230 {lab=vinm}
N -100 90 -100 230 {lab=vinm}
N -220 160 -100 160 {lab=vinm}
C {lab_pin.sym} -220 160 0 0 {name=p31 sig_type=std_logic lab=vinm}
N 30 -190 100 -190 {lab=voutp}
N 30 90 100 90 {lab=voutp}
N 100 -190 100 90 {lab=voutp}
N 100 -190 320 -190 {lab=voutp}
C {lab_pin.sym} 320 -190 2 0 {name=p36 sig_type=std_logic lab=voutp}
N 30 -50 140 -50 {lab=voutm}
N 30 230 140 230 {lab=voutm}
N 140 -50 140 230 {lab=voutm}
N 140 230 320 230 {lab=voutm}
C {lab_pin.sym} 320 230 2 0 {name=p41 sig_type=std_logic lab=voutm}
C {res.sym} 200 -80 0 0 {name=RLp
value=10k
footprint=1206
device=resistor
m=1}
N 200 -190 200 -110 {lab=voutp}
N 200 -50 200 20 {lab=vcm}
C {res.sym} 200 120 0 0 {name=RLm
value=10k
footprint=1206
device=resistor
m=1}
N 200 230 200 150 {lab=voutm}
N 200 90 200 20 {lab=vcm}
N 200 20 240 20 {lab=vcm}
C {lab_pin.sym} 240 20 2 0 {name=p49 sig_type=std_logic lab=vcm}
C {capa.sym} 280 -80 0 0 {name=CLp
m=1
value=0.5p
footprint=1206
device="ceramic capacitor"}
N 280 -190 280 -110 {lab=voutp}
N 280 -50 280 -30 {lab=0}
C {gnd.sym} 280 -30 0 0 {name=gnd8 lab=0}
C {capa.sym} 280 120 0 0 {name=CLm
m=1
value=0.5p
footprint=1206
device="ceramic capacitor"}
N 280 230 280 150 {lab=voutm}
N 280 90 280 70 {lab=0}
C {gnd.sym} 280 70 2 0 {name=gnd10 lab=0}
C {vsource.sym} -220 -90 0 0 {name=Vinp value="sin(0.6 0.25 200k)" savecurrent=false}
N -220 -60 -220 -40 {lab=0}
C {gnd.sym} -220 -40 0 0 {name=gnd11 lab=0}
C {vsource.sym} -220 190 0 0 {name=Vinm value="sin(0.6 -0.25 200k)" savecurrent=false}
N -220 220 -220 240 {lab=0}
C {gnd.sym} -220 240 0 0 {name=gnd12 lab=0}
C {vsource.sym} -380 -140 0 0 {name=Vcm value=0.6 savecurrent=false}
N -380 -170 -380 -190 {lab=vcm}
C {lab_pin.sym} -380 -190 1 0 {name=p66 sig_type=std_logic lab=vcm}
N -380 -110 -380 -90 {lab=0}
C {gnd.sym} -380 -90 0 0 {name=gnd13 lab=0}
C {vsource.sym} -380 0 0 0 {name=Vlo value="pulse(0 1.8 0 2n 2n 498n 1u)" savecurrent=false}
N -380 -30 -380 -50 {lab=lo}
C {lab_pin.sym} -380 -50 1 0 {name=p71 sig_type=std_logic lab=lo}
N -380 30 -380 50 {lab=0}
C {gnd.sym} -380 50 0 0 {name=gnd14 lab=0}
C {vsource.sym} -380 150 0 0 {name=Vlob value="pulse(1.8 0 0 2n 2n 498n 1u)" savecurrent=false}
N -380 120 -380 100 {lab=lob}
C {lab_pin.sym} -380 100 1 0 {name=p76 sig_type=std_logic lab=lob}
N -380 180 -380 200 {lab=0}
C {gnd.sym} -380 200 0 0 {name=gnd15 lab=0}
C {sky130_fd_pr/corner.sym} -460 260 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 410 -220 0 0 {name=CONTROL only_toplevel=false value=".control
  save v(vinp) v(vinm) v(voutp) v(voutm) v(lo)
  tran 10n 50u uic
  let vin_diff  = v(vinp) - v(vinm)
  let vout_diff = v(voutp) - v(voutm)
  meas tran vout_pp pp vout_diff from=10u to=30u
  wrdata cmos_mixer.txt vin_diff vout_diff v(lo)
  plot vin_diff vout_diff title 'Passive CMOS Mixer (fin=200kHz, fLO=1MHz)'
.endc"}
