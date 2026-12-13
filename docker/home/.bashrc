[ -f /etc/bash.bashrc ] && . /etc/bash.bashrc
export PS1='\[\e[1;32m\]student\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]\$ '
export DISPLAY=:1
alias ll='ls -lh'
echo "NumPy to Silicon - tools: python3 iverilog verilator yosys gtkwave xschem ngspice librelane klayout magic   (smoke test: bash ~/work/numpy-to-silicon/scripts/smoke_test.sh)"
