v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {5a - CMOS inverter (sky130, 1.8 V)} -560 -380 0 0 0.6 0.6 {}
T {Try: double-click a transistor and change W, then re-run (Netlist + Simulate).} -560 -330 0 0 0.3 0.3 {}
C {sky130_fd_pr/pfet_01v8.sym} 0 -90 0 0 {name=M2
W=2
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')" as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')" ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')" nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')" sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
N 20 -120 20 -150 {lab=VDD}
C {lab_pin.sym} 20 -150 1 0 {name=p4 sig_type=std_logic lab=VDD}
N 20 -90 50 -90 {lab=VDD}
C {lab_pin.sym} 50 -90 2 0 {name=p6 sig_type=std_logic lab=VDD}
C {sky130_fd_pr/nfet_01v8.sym} 0 90 0 0 {name=M1
W=1
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')" as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')" ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')" nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')" sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
N 20 120 20 150 {lab=0}
C {gnd.sym} 20 150 0 0 {name=l9 lab=0}
N 20 90 50 90 {lab=0}
C {gnd.sym} 50 90 0 0 {name=l11 lab=0}
N 20 -60 20 60 {lab=out}
N 20 0 160 0 {lab=out}
N -20 -90 -60 -90 {lab=in}
N -60 -90 -60 90 {lab=in}
N -60 90 -20 90 {lab=in}
N -120 0 -60 0 {lab=in}
C {lab_pin.sym} -120 0 0 0 {name=p18 sig_type=std_logic lab=in}
C {lab_pin.sym} 160 0 2 0 {name=p19 sig_type=std_logic lab=out}
C {capa.sym} 240 60 0 0 {name=CL
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
N 240 30 240 0 {lab=out}
C {lab_pin.sym} 240 0 1 0 {name=p22 sig_type=std_logic lab=out}
N 240 90 240 120 {lab=0}
C {gnd.sym} 240 120 0 0 {name=l24 lab=0}
C {vsource.sym} -540 60 0 0 {name=VDD value=1.8 savecurrent=false}
N -540 30 -540 0 {lab=VDD}
C {lab_pin.sym} -540 0 1 0 {name=p27 sig_type=std_logic lab=VDD}
N -540 90 -540 120 {lab=0}
C {gnd.sym} -540 120 0 0 {name=l29 lab=0}
C {vsource.sym} -400 60 0 0 {name=Vin value="dc 0 pulse(0 1.8 0.5n 50p 50p 1n 2n)" savecurrent=false}
N -400 30 -400 0 {lab=in}
C {lab_pin.sym} -400 0 1 0 {name=p32 sig_type=std_logic lab=in}
N -400 90 -400 120 {lab=0}
C {gnd.sym} -400 120 0 0 {name=l34 lab=0}
C {sky130_fd_pr/corner.sym} -560 -250 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 380 -260 0 0 {name=CONTROL only_toplevel=false value=".option savecurrents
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
.endc"}
