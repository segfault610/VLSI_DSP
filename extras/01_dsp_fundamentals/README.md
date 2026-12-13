# Module 01 — DSP fundamentals  ⏱ 50 min
Open **`01_dsp_fundamentals.ipynb`** in JupyterLab and run it top to bottom (`Shift+Enter`).

Sections: sampling & aliasing → convolution (by hand, loop, NumPy, flip-and-slide) → impulse response → DFT from scratch, DFT matrix, FFT speed → resolution, leakage, windows → convolution theorem → frequency response & FIR design (the 8-tap filter we build in hardware).

Exercises are marked **✍**. Solutions: `%load solutions/ex1_1_alias.py`, `ex2_1_echo.py`, `ex4_1_hidden_tones.py`, `ex6_1_highpass.py`.

**Playground:** `01b_interactive_explainers.ipynb` has one slider cell per idea: Nyquist (under/critical/oversampling, sinc reconstruction, folding), bandpass undersampling, oversampling & quantization SNR, flip-and-slide convolution, Fourier series/Gibbs, DFT as correlation, windows & leakage, convolution theorem, z-plane poles/zeros, decimation aliasing.
