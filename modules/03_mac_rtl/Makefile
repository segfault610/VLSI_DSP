# Module 03 - the MAC unit
#   make mult              test rtl/mult_array.v   (every 8 x 8-bit product)
#   make mac               test rtl/mac.v          against NumPy
#   make pipe              test rtl/mac_pipe.v     against NumPy
#   make wave              waveform of the last mac/pipe run in GTKWave (desktop tab)
#   make synth             sky130 gates: area and speed of all versions
#   add SRC=solutions to use the finished mult_array.v and mac.v
SRC  ?= rtl
PDK_ROOT ?= /opt/pdk
PDK      ?= sky130A
X    := ../../extras/04_synthesis/scripts
LIB  := $(PDK_ROOT)/$(PDK)/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
FLIB := build/sky130_hd_tt_filtered.lib
SYN  := mult_star mult_array mac mac_pipe

.PHONY: all mult mac pipe wave synth clean
all: mult mac pipe

build:
	@mkdir -p $@

mult: | build
	@iverilog -g2005 -Wall -o build/mult.vvp tb/tb_mult.v $(SRC)/mult_array.v
	@vvp -n build/mult.vvp

mac:  DUT = mac
mac:  LAT = 1
mac:  FILE = $(SRC)/mac.v
pipe: DUT = mac_pipe
pipe: LAT = 2
pipe: FILE = rtl/mac_pipe.v
mac pipe: | build
	@python3 scripts/gen.py
	@iverilog -g2005 -Wall -DDUT=$(DUT) -DLAT=$(LAT) -o build/mac.vvp tb/tb_mac.v rtl/round_sat.v $(FILE)
	@vvp -n build/mac.vvp | grep -v VCD

wave:
	gtkwave build/mac.vcd tb/mac.gtkw >/dev/null 2>&1 &

synth: $(foreach d,$(SYN),build/$(d).log)
	@python3 $(X)/report.py --build build $(SYN)

$(FLIB): | build
	@python3 $(X)/filter_lib.py $(LIB) $@

# the solutions are synthesized, so the table does not depend on the TODOs
build/%.log: | $(FLIB)
	@echo ">> synthesizing $* ..."
	@yosys -q -l $@ -p "read_verilog scripts/mult_star.v solutions/mult_array.v solutions/mac.v rtl/mac_pipe.v; \
	  synth -flatten -top $*; dfflibmap -liberty $(FLIB); \
	  abc -liberty $(FLIB) -script $(X)/abc_delay.abc; opt_clean; stat -liberty $(FLIB); \
	  write_verilog -noattr build/$*_netlist.v" >/dev/null 2>build/$*.err || { cat build/$*.err; rm -f $@; exit 1; }

clean:
	rm -rf build
