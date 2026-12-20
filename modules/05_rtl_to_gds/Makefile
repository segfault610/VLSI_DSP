# Module 05 - from RTL to a chip layout with LibreLane + sky130
#   make report                 table: size, speed and checks of the finished layouts (gds/)
#   make view   DESIGN=mac      open the finished layout in KLayout (desktop tab)
#   make gls                    simulate the GATES of the layouts with the module 03/04/06 tests
#   make wave   DESIGN=mac      open post-layout gate-level waveform in GTKWave (desktop tab)
#   make gds    DESIGN=mac      build the layout yourself: 2 min (mac) to 5 min (dsp_unit, kalman1d)
#   make report RES=build       the same table for the layouts you built
#   DESIGN = mac | dsp_unit | kalman1d      (your result goes to build/<DESIGN>)
DESIGN ?= mac
RES    ?= gds
PDK_ROOT ?= /opt/pdk
PDK      ?= sky130A
CELLS  := $(PDK_ROOT)/$(PDK)/libs.ref/sky130_fd_sc_hd/verilog
GLS    := iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY='\#1' -DDUMP_DEPTH=1 -gno-specify -o build/gls.vvp \
          $(CELLS)/primitives.v $(CELLS)/sky130_fd_sc_hd.v
N      := ../05_rtl_to_gds/gds

.PHONY: report view gds gls gls-mac gls-dsp_unit gls-kalman1d wave save clean
report:
	@python3 report.py $(RES)

view:
	klayout -e -nn $(PDK_ROOT)/$(PDK)/libs.tech/klayout/tech/$(PDK).lyt \
	  -l $(PDK_ROOT)/$(PDK)/libs.tech/klayout/tech/$(PDK).lyp gds/$(DESIGN).gds.gz >/dev/null 2>&1 &

gds:
	librelane --manual-pdk --pdk-root $(PDK_ROOT) --pdk $(PDK) --run-tag $(DESIGN) --overwrite \
	  --save-views-to $(CURDIR)/build/$(DESIGN) designs/$(DESIGN).json
	@python3 report.py build

gls-mac:
	@mkdir -p $(CURDIR)/build
	@cd ../03_mac_rtl && mkdir -p build && python3 scripts/gen.py && \
	  $(GLS) -DDUT=mac -DLAT=1 -DVCD=\"$(CURDIR)/build/mac_gls.vcd\" tb/tb_mac.v rtl/round_sat.v $(N)/mac.nl.v 2>/dev/null && vvp -n build/gls.vvp | grep -E "PASS|FAIL"

gls-dsp_unit:
	@mkdir -p $(CURDIR)/build
	@cd ../04_dsp_unit && python3 scripts/model.py gen && \
	  $(GLS) -DVCD=\"$(CURDIR)/build/dsp_unit_gls.vcd\" tb/tb_dsp_unit.v $(N)/dsp_unit.nl.v 2>/dev/null && vvp -n build/gls.vvp | grep -E "PASS|FAIL"

gls-kalman1d:
	@mkdir -p $(CURDIR)/build
	@cd ../06_kalman && python3 scripts/model.py gen >/dev/null && \
	  $(GLS) -DVCD=\"$(CURDIR)/build/kalman1d_gls.vcd\" tb/tb_kalman.v $(N)/kalman1d.nl.v 2>/dev/null && vvp -n build/gls.vvp | grep -E "PASS|FAIL"

gls: gls-mac gls-dsp_unit gls-kalman1d

wave:
	@test -f build/$(DESIGN)_gls.vcd || $(MAKE) gls-$(DESIGN)
	gtkwave build/$(DESIGN)_gls.vcd gtkw/$(DESIGN)_gls.gtkw >/dev/null 2>&1 &

save:    # instructors: build/ -> gds/ (the files shipped with the course)
	@for d in mac dsp_unit kalman1d; do gzip -9nc build/$$d/gds/$$d.gds > gds/$$d.gds.gz; \
	  cp build/$$d/nl/$$d.nl.v gds/; cp build/$$d/metrics.json gds/$$d.json; done; klayout -z -r ../../instructor/tools/render_gds.py

clean:
	rm -rf build designs/runs
