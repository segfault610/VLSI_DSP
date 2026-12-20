# Module 02 - Analog & Mixed-Signal Front-End and Data Converters in sky130
#   make filters      run ideal vs. sky130 RC low-, high- and band-pass filters
#   make sampler      run CMOS Sample-and-Hold (NMOS vs. Transmission Gate)
#   make mixer        run 4-MOSFET passive CMOS switching mixer
#   make converters   run conceptual 4-bit R-2R DAC and 3-bit Flash ADC
#   make plot         generate all summary plots in simulations/*.png
#   make all          run every AMS circuit and generate all plots
SIM := simulations

SCH_lp      := rc_lowpass
SCH_hp      := rc_highpass
SCH_bp      := rc_bandpass
SCH_sampler := sample_hold
SCH_mixer   := cmos_mixer
SCH_dac     := r2r_dac_4bit
SCH_adc     := flash_adc_3bit

.PHONY: all filters converters lp hp bp sampler mixer dac adc plot clean

all: filters sampler mixer converters plot
filters: lp hp bp
converters: dac adc

lp hp bp sampler mixer dac adc:
	@mkdir -p $(SIM) && cp -f spiceinit $(SIM)/.spiceinit && rm -f $(SIM)/$(SCH_$@).spice
	@xschem -n -s -q -x -o $(SIM) $(SCH_$@).sch >/dev/null 2>&1; \
	  test -f $(SIM)/$(SCH_$@).spice || { echo "xschem netlisting failed for $(SCH_$@)"; exit 1; }
	@echo "=== $(SCH_$@) ==="; cd $(SIM) && ngspice -b $(SCH_$@).spice > $@.log 2>&1; \
	  grep -E '^ *(fc_|peak_|f_low|f_high|vmax_|vout_|v_code|vr4_|d_mid)[a-z0-9_]* *=' $@.log || true; \
	  if grep -qiE 'fatal|error|failed' $@.log; then \
	    grep -iE 'fatal|error|failed' $@.log; \
	    echo "ngspice FAILED for $(SCH_$@) - see $(SIM)/$@.log"; exit 1; \
	  fi

plot:
	@python3 plot_ams.py

clean:
	rm -rf $(SIM)
