# Module 03 - simulate the FIR with Icarus Verilog and check it against Python.
#   make sim            compile + run rtl/fir_direct.v
#   make check          compare build/y_rtl.hex with vectors/y_golden.hex
#   make wave           open the waveform in GTKWave (noVNC desktop)
#   make SRC=solutions  ...use the reference solution instead (catch-up!)
#   make vectors        regenerate default vectors (normally done in notebook 02)
DESIGN ?= fir_direct
SRC    ?= rtl
BUILD  := build

.PHONY: all sim check wave lint vectors clean
all: sim check

$(BUILD):
	mkdir -p $@

sim: | $(BUILD)
	iverilog -g2005 -Wall -I vectors -DDUT=$(DESIGN) -o $(BUILD)/tb.vvp tb/tb_fir.v $(SRC)/$(DESIGN).v
	vvp -n $(BUILD)/tb.vvp

check:
	python3 scripts/check.py

wave:
	@test -f $(BUILD)/fir.vcd || $(MAKE) sim
	gtkwave $(BUILD)/fir.vcd tb/fir.gtkw >/dev/null 2>&1 &

lint:
	verilator --lint-only -Wall -Ivectors $(SRC)/$(DESIGN).v

vectors:
	python3 scripts/gen_vectors.py

clean:
	rm -rf $(BUILD)
