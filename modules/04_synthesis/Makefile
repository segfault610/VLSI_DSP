# Module 04 - synthesize FIR architectures to sky130 standard cells and compare them.
#   make synth DESIGN=fir_direct    one design  -> build/<design>.log + gate netlist
#   make compare                    all designs -> area / delay / fmax table
#   make verify                     re-run the Module 03 testbench on every design
#   make PIPE=solutions compare     use the reference fir_pipelined (if yours isn't done)
PDK_ROOT ?= /opt/pdk
PDK      ?= sky130A
LIB      := $(PDK_ROOT)/$(PDK)/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
VEC      := ../03_fir_rtl/vectors
PIPE     ?= rtl
DESIGN   ?= fir_direct
DESIGNS  := fir_direct fir_transposed fir_pipelined
BUILD    := build
# library copy without cells a real flow never uses for logic (power-gating, isolation, clock, delay cells)
FLIB     := $(BUILD)/sky130_hd_tt_filtered.lib

SRC_fir_direct     := ../03_fir_rtl/solutions/fir_direct.v
SRC_fir_transposed := rtl/fir_transposed.v
SRC_fir_pipelined  := $(PIPE)/fir_pipelined.v

.PHONY: synth compare verify clean
synth: $(BUILD)/$(DESIGN).log
	@python3 scripts/report.py $(DESIGN)

compare: $(foreach d,$(DESIGNS),$(BUILD)/$(d).log)
	@python3 scripts/report.py $(DESIGNS)

$(FLIB):
	@mkdir -p $(BUILD)
	@python3 scripts/filter_lib.py $(LIB) $@

$(BUILD)/%.log: $(SRC_%) scripts/abc_delay.abc | $(FLIB)
	@echo ">> synthesizing $* ..."
	@yosys -q -l $@ -p "read_verilog -I$(VEC) $(SRC_$*); \
	  synth -flatten -top $*; \
	  dfflibmap -liberty $(FLIB); \
	  abc -liberty $(FLIB) -script scripts/abc_delay.abc; \
	  opt_clean; \
	  stat -liberty $(FLIB); \
	  write_verilog -noattr $(BUILD)/$*_netlist.v" >/dev/null

verify:
	@for d in $(DESIGNS); do \
	  case $$d in fir_direct) src=solutions;; fir_transposed) src=../04_synthesis/rtl;; *) src=../04_synthesis/$(PIPE);; esac; \
	  printf "%-15s " $$d; $(MAKE) -s -C ../03_fir_rtl sim check DESIGN=$$d SRC=$$src 2>&1 | grep -E "PASS|FAIL"; \
	done

clean:
	rm -rf $(BUILD)
