# Module 05 - run the xschem testbenches headless (no GUI): netlist with xschem, simulate with ngspice.
# GUI way:  xschem a_inverter/tb_inverter.sch   ->  "Netlist" then "Simulate" buttons.
SIM := simulations
TB_inverter := a_inverter/tb_inverter.sch
TB_adder    := b_ripple_adder/tb_ripple_adder.sch
TB_sc       := c_sc_filter/tb_sc_filter.sch

.PHONY: all inverter adder sc clean
all: inverter adder sc

inverter adder sc:
	@mkdir -p $(SIM) && cp -f spiceinit $(SIM)/.spiceinit
	@rm -f $(SIM)/$(notdir $(basename $(TB_$@))).spice; \
	  xschem -n -s -q -x -o $(SIM) $(TB_$@) >/dev/null 2>&1; \
	  test -f $(SIM)/$(notdir $(basename $(TB_$@))).spice || { echo "xschem netlisting failed"; exit 1; }
	@cd $(SIM) && ngspice -b $(notdir $(basename $(TB_$@))).spice > $@.log 2>&1; \
	  grep -iE '^ *(vm|gain_max|tphl|tplh|tpd|t_carry|t_sum3) *=' $@.log; \
	  if grep -qiE 'fatal|error' $@.log; then grep -iE 'fatal|error' $@.log; echo "ngspice FAILED - see $(SIM)/$@.log"; exit 1; fi
	@echo "-> data files in $(SIM)/"

clean:
	rm -rf $(SIM)
