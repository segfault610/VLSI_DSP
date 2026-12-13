"""Windowed-sinc FIR design: the same three functions as in notebook 01, NumPy only."""
import numpy as np


def lowpass(fc, fs, N):
    n = np.arange(N) - (N - 1) / 2
    h = 2 * fc / fs * np.sinc(2 * fc / fs * n) * np.hamming(N)
    return h / h.sum()                          # gain 1 at 0 Hz


def highpass(fc, fs, N):                        # everything minus the low-pass (N odd)
    h = -lowpass(fc, fs, N)
    h[(N - 1) // 2] += 1
    return h


def bandpass(f1, f2, fs, N):                    # wide low-pass minus narrow low-pass
    return lowpass(f2, fs, N) - lowpass(f1, fs, N)
