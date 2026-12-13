"""dsplab - small helpers shared by the 'NumPy to Silicon' course notebooks and scripts."""
from .fixedpoint import to_fixed, from_fixed, qformat_str
from .hdl_io import write_hex, read_hex, export_fir_design
from .vcd import read_vcd, plot_vcd
from .spice import load_wrdata
from .filters import lowpass, highpass, bandpass
