"""Static version of 01b_interactive_explainers.ipynb: runs each cell at its default slider values and opens the plots.

    sps_env/bin/python modules/01_dsp_fundamentals/explainers_plots.py

shortcut: no sliders, defaults only; for interaction use the notebook in JupyterLab.
"""
import json
import sys
import types
from pathlib import Path

import matplotlib.pyplot as plt


class _Widget:  # stands in for an ipywidgets slider/dropdown/checkbox: only its default value is used
    def __init__(self, value=None, options=None, **_):
        self.value = options[0] if value is None else value


def _interact(**widgets):
    def run(f):
        f(**{k: w.value for k, w in widgets.items()})
        plt.gcf().canvas.manager.set_window_title(f.__name__)
        return f
    return run


shim = types.ModuleType("ipywidgets")
shim.interact, shim.IntSlider = _interact, _Widget
shim.FloatSlider = shim.Dropdown = shim.Checkbox = _Widget
sys.modules["ipywidgets"] = shim

show, plt.show = plt.show, lambda *a, **k: None  # cells call plt.show(); open every window once at the end

nb = json.loads(Path(__file__).with_name("01b_interactive_explainers.ipynb").read_text(encoding="utf-8"))
ns = {}  # one namespace shared by all cells, like a kernel
for cell in nb["cells"]:
    if cell["cell_type"] == "code":
        exec("".join(cell["source"]), ns)
print(f"{len(plt.get_fignums())} figures")
show()
