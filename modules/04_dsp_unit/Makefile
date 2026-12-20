# Module 04 - DSP unit: FIR filters on one MAC
#   make sim     design the filters in NumPy, simulate the RTL, compare bit by bit
#   make plot    spectrum of the RTL output -> build/spectrum.png
#   make wave    GTKWave (desktop tab)
#   add MAC=rtl to use YOUR mac.v from Module 03
MAC ?= solutions
M3  := ../03_mac_rtl

.PHONY: all sim plot wave clean
all: sim plot

sim:
	@python3 scripts/model.py gen
	@iverilog -g2005 -Wall -I rtl -o build/tb.vvp tb/tb_dsp_unit.v rtl/dsp_unit.v $(M3)/$(MAC)/mac.v $(M3)/rtl/round_sat.v
	@vvp -n build/tb.vvp | grep -v VCD

plot:
	@python3 scripts/model.py plot

wave:
	@test -f build/dsp_unit.vcd || $(MAKE) sim
	gtkwave build/dsp_unit.vcd tb/dsp_unit.gtkw >/dev/null 2>&1 &

clean:
	rm -rf build
