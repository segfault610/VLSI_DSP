# Module 01 — DSP & Mixed-Signal Foundations in Python  ⏱ 25 min

Open **`01_numpy_and_dsp.ipynb`** in JupyterLab (`http://localhost:8888`) and execute each cell top to bottom with `Shift + Enter`.

This single, tightly paced notebook bridges your sophomore Signals & Systems course directly to the open-source sky130 silicon labs in Modules 02–05:

* **Part A — NumPy Essentials for Hardware DSP (7 min):** arrays, delay-line slicing (`x[n-1]`), dot product = Multiply-Accumulate (MAC), and signed integer overflow.
* **Part B — Sampling, Aliasing & Frequency Mixing (6 min):** Nyquist theorem, 60 kHz sampled at 100 kHz aliasing to 40 kHz, and passive switching mixer frequency translation ($f_{LO} \pm f_{in}$).
* **Part C — High-Level Data Conversion (4 min):** 3-bit ADC quantization staircase, sawtooth quantization error, and $\text{SQNR} \approx 6.02N + 1.76\text{ dB}$.
* **Part D — Convolution, FIR Filters & Fixed-Point Arithmetic (8 min):** 31-tap LPF/BPF/HPF convolution on `1 + 7 + 16 kHz`, Q1.11 quantization, accumulator guard bits, and rounding/saturation.

For optional deeper exploration at home, see the interactive slider notebooks in `extras/01_dsp_fundamentals/`.
