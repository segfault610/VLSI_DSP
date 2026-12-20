# Module 06 - scalar Kalman filter on the same MAC
#   make sim     make noisy measurements, simulate the RTL, compare bit by bit
#   make plot    estimate + gain -> build/kalman.png
#   make wave    GTKWave (desktop tab)
#   add MAC=rtl to use YOUR mac.v from Module 03
MAC ?= solutions
M3  := ../03_mac_rtl

.PHONY: all sim plot wave clean
all: sim plot

sim:
	@python3 scripts/model.py gen
	@iverilog -g2005 -Wall -o build/tb.vvp tb/tb_kalman.v rtl/kalman1d.v $(M3)/$(MAC)/mac.v $(M3)/rtl/round_sat.v
	@vvp -n build/tb.vvp | grep -v VCD

plot:
	@python3 scripts/model.py plot

wave:
	@test -f build/kalman.vcd || $(MAKE) sim
	gtkwave build/kalman.vcd tb/kalman.gtkw >/dev/null 2>&1 &

clean:
	rm -rf build
