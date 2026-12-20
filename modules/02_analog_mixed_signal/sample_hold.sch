v {xschem version=3.4.4 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {2b. CMOS Sample-and-Hold (Track-and-Hold) in sky130 (VDD = 1.8 V)} -420 -340 0 0 0.55 0.55 {}
T {Top: NMOS-only switch (clips near VDD - Vthn). Bottom: CMOS Transmission Gate (rail-to-rail).} -420 -295 0 0 0.3 0.3 {}
T {NMOS-only Sampler} -60 -225 0 0 0.35 0.35 {}
C {sky130_fd_pr/nfet_01v8.sym} 0 -140 1 0 {name=MN_only
W=2.0
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')" as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')" ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')" nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')" sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
N 0 -120 0 -90 {lab=0}
C {gnd.sym} 0 -90 0 0 {name=gnd1 lab=0}
N 30 -120 260 -120 {lab=v_nmos}
C {lab_pin.sym} 260 -120 2 0 {name=p7 sig_type=std_logic lab=v_nmos}
C {sky130_fd_pr/cap_mim_m3_1.sym} 180 -40 0 0 {name=CH_nmos model=cap_mim_m3_1 W=22 L=22 MF=1 spiceprefix=X}
N 180 -120 180 -70 {lab=v_nmos}
N 180 -10 180 10 {lab=0}
C {gnd.sym} 180 10 0 0 {name=gnd3 lab=0}
T {CMOS Transmission Gate Sampler} -90 20 0 0 0.35 0.35 {}
C {sky130_fd_pr/nfet_01v8.sym} 0 80 1 0 {name=MN_tg
W=2.0
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')" as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')" ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')" nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')" sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 0 260 3 0 {name=MP_tg
W=4.0
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')" pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')" as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')" ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')" nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')" sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
N 0 100 0 130 {lab=0}
C {gnd.sym} 0 130 0 0 {name=gnd4 lab=0}
N 0 240 0 205 {lab=vdd}
C {lab_pin.sym} 0 205 1 0 {name=p18 sig_type=std_logic lab=vdd}
N -60 100 -30 100 {lab=vin}
N -60 240 -30 240 {lab=vin}
N -60 100 -60 240 {lab=vin}
N 30 100 80 100 {lab=v_tg}
N 30 240 80 240 {lab=v_tg}
N 80 100 80 240 {lab=v_tg}
N 80 170 260 170 {lab=v_tg}
C {lab_pin.sym} 260 170 2 0 {name=p26 sig_type=std_logic lab=v_tg}
C {sky130_fd_pr/cap_mim_m3_1.sym} 180 250 0 0 {name=CH_tg model=cap_mim_m3_1 W=22 L=22 MF=1 spiceprefix=X}
N 180 170 180 220 {lab=v_tg}
N 180 280 180 300 {lab=0}
C {gnd.sym} 180 300 0 0 {name=gnd6 lab=0}
N -140 -120 -30 -120 {lab=vin}
N -140 -120 -140 170 {lab=vin}
N -140 170 -60 170 {lab=vin}
N -220 20 -140 20 {lab=vin}
C {lab_pin.sym} -220 20 0 0 {name=p35 sig_type=std_logic lab=vin}
C {vsource.sym} -220 50 0 0 {name=Vin value="sin(0.9 0.75 100k)" savecurrent=false}
N -220 80 -220 100 {lab=0}
C {gnd.sym} -220 100 0 0 {name=gnd7 lab=0}
N -340 -190 0 -190 {lab=clk}
N 0 -190 0 -160 {lab=clk}
N -100 -190 -100 60 {lab=clk}
N -100 60 0 60 {lab=clk}
N -340 -190 -340 -130 {lab=clk}
C {lab_pin.sym} -340 -190 0 0 {name=p44 sig_type=std_logic lab=clk}
C {vsource.sym} -340 -100 0 0 {name=Vclk value="pulse(0 1.8 0 2n 2n 480n 1u)" savecurrent=false}
N -340 -70 -340 -50 {lab=0}
C {gnd.sym} -340 -50 0 0 {name=gnd8 lab=0}
N -340 280 0 280 {lab=clkb}
N -340 280 -340 310 {lab=clkb}
C {lab_pin.sym} -340 280 0 0 {name=p50 sig_type=std_logic lab=clkb}
C {vsource.sym} -340 340 0 0 {name=Vclkb value="pulse(1.8 0 0 2n 2n 480n 1u)" savecurrent=false}
N -340 370 -340 390 {lab=0}
C {gnd.sym} -340 390 0 0 {name=gnd9 lab=0}
C {vsource.sym} -460 340 0 0 {name=VDD value=1.8 savecurrent=false}
N -460 310 -460 290 {lab=vdd}
C {lab_pin.sym} -460 290 1 0 {name=p56 sig_type=std_logic lab=vdd}
N -460 370 -460 390 {lab=0}
C {gnd.sym} -460 390 0 0 {name=gnd10 lab=0}
C {sky130_fd_pr/corner.sym} -460 120 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 350 -220 0 0 {name=CONTROL only_toplevel=false value=".ic v(v_nmos)=0.9 v(v_tg)=0.9
.control
  save v(vin) v(v_nmos) v(v_tg) v(clk)
  tran 5n 20u uic
  meas tran vmax_in   max v(vin)    from=5u to=20u
  meas tran vmax_nmos max v(v_nmos) from=5u to=20u
  meas tran vmax_tg   max v(v_tg)   from=5u to=20u
  wrdata sample_hold.txt v(vin) v(v_nmos) v(v_tg) v(clk)
  plot v(vin) v(v_nmos) v(v_tg) title 'Sample-and-Hold: NMOS vs CMOS Transmission Gate'
.endc"}
