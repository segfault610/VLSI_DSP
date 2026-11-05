v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {5c - Passive switched-capacitor IIR low-pass: y[n] = a*y[n-1] + (1-a)*x[n],  a = Ch/(Cs+Ch)} -1000 -420 0 0 0.6 0.6 {}
T {phi1: Cs samples x[n].   phi2: Cs shares charge with Ch.   fs = 1 MHz (non-overlapping clocks)} -1000 -370 0 0 0.3 0.3 {}
T {Analyse the result in ../05_cmos_analysis.ipynb (section 5c) and compare with scipy.signal.lfilter} -1000 -340 0 0 0.3 0.3 {}
C {sky130_fd_pr/nfet_01v8.sym} 0 0 0 0 {name=S1
W=1
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')" as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')" ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')" nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')" sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
N 20 -30 20 -60 {lab=in}
C {lab_pin.sym} 20 -60 1 0 {name=p5 sig_type=std_logic lab=in}
N -20 0 -50 0 {lab=phi1}
C {lab_pin.sym} -50 0 0 0 {name=p7 sig_type=std_logic lab=phi1}
N 20 30 20 60 {lab=a}
C {lab_pin.sym} 20 60 3 0 {name=p9 sig_type=std_logic lab=a}
N 20 0 50 0 {lab=0}
C {gnd.sym} 50 0 0 0 {name=l11 lab=0}
C {sky130_fd_pr/nfet_01v8.sym} 200 0 0 0 {name=S2
W=1
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')" as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')" ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')" nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')" sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
N 220 -30 220 -60 {lab=a}
C {lab_pin.sym} 220 -60 1 0 {name=p14 sig_type=std_logic lab=a}
N 180 0 150 0 {lab=phi2}
C {lab_pin.sym} 150 0 0 0 {name=p16 sig_type=std_logic lab=phi2}
N 220 30 220 60 {lab=out}
C {lab_pin.sym} 220 60 3 0 {name=p18 sig_type=std_logic lab=out}
N 220 0 250 0 {lab=0}
C {gnd.sym} 250 0 0 0 {name=l20 lab=0}
C {capa.sym} 80 160 0 0 {name=Cs
m=1
value=100f
footprint=1206
device="ceramic capacitor"}
N 80 130 80 100 {lab=a}
C {lab_pin.sym} 80 100 1 0 {name=p23 sig_type=std_logic lab=a}
N 80 190 80 220 {lab=0}
C {gnd.sym} 80 220 0 0 {name=l25 lab=0}
C {capa.sym} 300 160 0 0 {name=Ch
m=1
value=900f
footprint=1206
device="ceramic capacitor"}
N 300 130 300 100 {lab=out}
C {lab_pin.sym} 300 100 1 0 {name=p28 sig_type=std_logic lab=out}
N 300 190 300 220 {lab=0}
C {gnd.sym} 300 220 0 0 {name=l30 lab=0}
C {vsource.sym} -960 120 0 0 {name=Vin value="pwl(0 0.3 10u 0.3 10.05u 0.7)" savecurrent=false}
N -960 90 -960 60 {lab=in}
C {lab_pin.sym} -960 60 1 0 {name=p33 sig_type=std_logic lab=in}
N -960 150 -960 180 {lab=0}
C {gnd.sym} -960 180 0 0 {name=l35 lab=0}
C {vsource.sym} -660 120 0 0 {name=Vphi1 value="pulse(0 1.8 20n 5n 5n 430n 1u)" savecurrent=false}
N -660 90 -660 60 {lab=phi1}
C {lab_pin.sym} -660 60 1 0 {name=p38 sig_type=std_logic lab=phi1}
N -660 150 -660 180 {lab=0}
C {gnd.sym} -660 180 0 0 {name=l40 lab=0}
C {vsource.sym} -360 120 0 0 {name=Vphi2 value="pulse(0 1.8 520n 5n 5n 430n 1u)" savecurrent=false}
N -360 90 -360 60 {lab=phi2}
C {lab_pin.sym} -360 60 1 0 {name=p43 sig_type=std_logic lab=phi2}
N -360 150 -360 180 {lab=0}
C {gnd.sym} -360 180 0 0 {name=l45 lab=0}
C {sky130_fd_pr/corner.sym} -1000 -260 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 450 -260 0 0 {name=CONTROL only_toplevel=false value=".ic v(out)=0.3 v(a)=0.3
.control
  save all
  tran 2n 60u uic
  wrdata sc_iir.txt v(in) v(a) v(out) v(phi1) v(phi2)
  plot v(in) v(out) title 'SC IIR step response'
.endc"}
