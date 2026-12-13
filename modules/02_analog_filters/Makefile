# Module 02 - RC filters in sky130 (headless way; the GUI way is in README.md)
#   make lp | hp | bp      netlist with xschem, simulate with ngspice, print the corner frequencies
#   make plot              all three against the NumPy formula -> simulations/filters.png
SIM := simulations
SCH_lp := rc_lowpass
SCH_hp := rc_highpass
SCH_bp := rc_bandpass

.PHONY: all lp hp bp plot clean
all: lp hp bp plot

lp hp bp:
	@mkdir -p $(SIM) && cp -f spiceinit $(SIM)/.spiceinit && rm -f $(SIM)/$(SCH_$@).spice
	@xschem -n -s -q -x -o $(SIM) $(SCH_$@).sch >/dev/null 2>&1; \
	  test -f $(SIM)/$(SCH_$@).spice || { echo "xschem netlisting failed"; exit 1; }
	@echo "$(SCH_$@):"; cd $(SIM) && ngspice -b $(SCH_$@).spice > $@.log 2>&1; \
	  grep -E '^ *(fc_|peak_|f_low|f_high)[a-z0-9]* *=' $@.log; \
	  if grep -qiE 'fatal|error|failed' $@.log; then grep -iE 'fatal|error|failed' $@.log; echo "ngspice FAILED - see $(SIM)/$@.log"; exit 1; fi

plot:
	@python3 plot_filters.py

clean:
	rm -rf $(SIM)
