"""Plot all Module 02 Analog & Mixed-Signal (sky130) ngspice results.

Generates up to 4 clean summary figures inside simulations/:
  - filters.png         : RC Low-pass, High-pass, Band-pass (ideal vs. sky130 vs. NumPy)
  - sample_hold.png     : CMOS Sample-and-Hold (NMOS switch vs. CMOS Transmission Gate)
  - cmos_mixer.png      : Passive CMOS Switching Mixer (time waveform + FFT spectrum)
  - data_converters.png : 4-bit sky130 R-2R DAC staircase & 3-bit Flash ADC quantization
"""
import os
import sys
import numpy as np
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "common"))
from dsplab.spice import load_wrdata

SIM = os.path.join(os.path.dirname(os.path.abspath(__file__)), "simulations")


def plot_filters():
    """Compare ngspice AC sweeps (ideal + sky130) against analytic transfer functions."""
    paths = [os.path.join(SIM, f"{n}.txt") for n in ("rc_lowpass", "rc_highpass", "rc_bandpass")]
    if not all(os.path.exists(p) for p in paths):
        return
    # Analytic RC transfer functions for exact verification
    w_rc = lambda f, R, C: 1j * 2 * np.pi * f * R * C
    H_lp = lambda f: 1.0 / (1.0 + w_rc(f, 100e3, 1e-12))
    H_hp = lambda f: w_rc(f, 100e3, 1e-12) / (1.0 + w_rc(f, 100e3, 1e-12))
    # Cascaded band-pass with exact inter-stage loading
    def H_bp(f):
        s = 1j * 2 * np.pi * f
        Z1, R1, R2, C2 = 1 / (s * 10e-12), 50e3, 500e3, 0.1e-12
        Z2 = R2 + 1 / (s * C2)
        Zp = (R1 * Z2) / (R1 + Z2)
        return (Zp / (Z1 + Zp)) * ((1 / (s * C2)) / Z2)

    specs = [
        ("rc_lowpass", "Anti-Aliasing Low-Pass (1.59 MHz)", H_lp),
        ("rc_highpass", "AC-Coupling High-Pass (1.59 MHz)", H_hp),
        ("rc_bandpass", "Band-Pass (318 kHz - 3.18 MHz)", H_bp),
    ]
    fig, axes = plt.subplots(1, 3, figsize=(12, 3.6), sharey=True)
    for ax, (name, title, Hfn) in zip(axes, specs):
        d = load_wrdata(os.path.join(SIM, f"{name}.txt"), ["ideal", "sky130"])
        f, ideal_db, sky_db = d["t"], d["ideal"], d["sky130"]
        ref_db = 20 * np.log10(np.maximum(np.abs(Hfn(f)), 1e-12))
        ax.semilogx(f / 1e6, ref_db, "k--", lw=1.2, label="NumPy formula")
        ax.semilogx(f / 1e6, ideal_db, "C0", lw=1.6, alpha=0.85, label="ngspice ideal")
        ax.semilogx(f / 1e6, sky_db, "C3", lw=1.8, label="sky130 (poly R + MIM C)")
        ax.axhline(-3.01, color="0.6", ls=":", lw=1)
        ax.set_title(title, fontsize=10)
        ax.set_xlabel("Frequency (MHz)")
        ax.set_ylim(-50, 5)
        ax.grid(True, which="both", alpha=0.3)
    axes[0].set_ylabel("Magnitude (dB)")
    axes[0].legend(fontsize=8, loc="lower left")
    fig.suptitle("Module 02a: Analog RC Filters — Ideal vs. sky130 Silicon Devices", fontsize=11, y=1.02)
    fig.tight_layout()
    out = os.path.join(SIM, "filters.png")
    fig.savefig(out, dpi=150, bbox_inches="tight")
    plt.close(fig)
    print(f"wrote {out}")


def plot_sample_hold():
    """Plot CMOS Sample-and-Hold: NMOS switch clipping vs. rail-to-rail Transmission Gate."""
    path = os.path.join(SIM, "sample_hold.txt")
    if not os.path.exists(path):
        return
    d = load_wrdata(path, ["vin", "vnmos", "vtg", "clk"])
    t, vin, vnmos, vtg, clk = d["t"], d["vin"], d["vnmos"], d["vtg"], d["clk"]
    t_us = t * 1e6

    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(10, 5.2), sharex=True, gridspec_kw={"height_ratios": [3, 1]})
    ax1.plot(t_us, vin, "k--", lw=1.3, label="Input Vin (100 kHz sine)")
    ax1.plot(t_us, vnmos, "C3", lw=1.5, label="NMOS-only switch (clips near VDD - Vth)")
    ax1.plot(t_us, vtg, "C0", lw=1.8, label="CMOS Transmission Gate (rail-to-rail)")
    ax1.set_ylabel("Voltage (V)")
    ax1.set_title("Module 02b: sky130 CMOS Sample-and-Hold (fs = 1 MHz, CH = 1 pF MIM)")
    ax1.set_ylim(0.0, 1.9)
    ax1.legend(loc="upper right", fontsize=9)
    ax1.grid(True, alpha=0.3)

    ax2.plot(t_us, clk, "C2", lw=1.2, label="Sampling clock (clk)")
    ax2.set_ylabel("CLK (V)")
    ax2.set_xlabel("Time (us)")
    ax2.set_xlim(5, 20)
    ax2.set_ylim(-0.2, 2.1)
    ax2.grid(True, alpha=0.3)

    fig.tight_layout()
    out = os.path.join(SIM, "sample_hold.png")
    fig.savefig(out, dpi=150, bbox_inches="tight")
    plt.close(fig)
    print(f"wrote {out}")


def plot_mixer():
    """Plot Passive CMOS Switching Mixer time waveform and FFT spectrum (fLO +/- fin)."""
    path = os.path.join(SIM, "cmos_mixer.txt")
    if not os.path.exists(path):
        return
    d = load_wrdata(path, ["vin_d", "vout_d", "lo"])
    t, vin_d, vout_d, lo = d["t"], d["vin_d"], d["vout_d"], d["lo"]

    # Interpolate onto a uniform grid over [10 us, 50 us] for clean FFT spectrum
    fs_grid = 20e6  # 20 MHz uniform grid -> 10 MHz Nyquist
    t_u = np.arange(10e-6, 50e-6, 1.0 / fs_grid)
    vout_u = np.interp(t_u, t, vout_d)
    win = np.hanning(len(vout_u))
    spec = np.abs(np.fft.rfft(vout_u * win)) / (np.sum(win) / 2.0)
    freqs = np.fft.rfftfreq(len(vout_u), 1.0 / fs_grid) / 1e6  # MHz
    spec_db = 20 * np.log10(np.maximum(spec, 1e-6))

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(11.5, 3.8))
    mask = (t >= 10e-6) & (t <= 20e-6)
    ax1.plot(t[mask] * 1e6, vin_d[mask], "k--", lw=1.3, label="Diff input (fin = 200 kHz)")
    ax1.plot(t[mask] * 1e6, vout_d[mask], "C0", lw=1.4, label="Mixed output (fLO = 1 MHz)")
    ax1.set_title("Time Domain: Polarity Switching by LO")
    ax1.set_xlabel("Time (us)")
    ax1.set_ylabel("Differential Voltage (V)")
    ax1.legend(fontsize=8)
    ax1.grid(True, alpha=0.3)

    ax2.plot(freqs, spec_db, "C3", lw=1.5)
    ax2.axvline(0.8, color="C0", ls=":", lw=1.2, label="fLO - fin = 0.8 MHz")
    ax2.axvline(1.2, color="C2", ls=":", lw=1.2, label="fLO + fin = 1.2 MHz")
    ax2.set_title("Output Spectrum: Frequency Translation")
    ax2.set_xlabel("Frequency (MHz)")
    ax2.set_ylabel("Magnitude (dBV)")
    ax2.set_xlim(0, 4.0)
    ax2.set_ylim(-60, 0)
    ax2.legend(fontsize=8)
    ax2.grid(True, alpha=0.3)

    fig.suptitle("Module 02c: 4-MOSFET Passive CMOS Switching Mixer (sky130)", fontsize=11, y=1.02)
    fig.tight_layout()
    out = os.path.join(SIM, "cmos_mixer.png")
    fig.savefig(out, dpi=150, bbox_inches="tight")
    plt.close(fig)
    print(f"wrote {out}")


def plot_data_converters():
    """Plot 4-bit sky130 R-2R DAC staircase and 3-bit Flash ADC quantization + error."""
    p_dac = os.path.join(SIM, "r2r_dac_4bit.txt")
    p_adc = os.path.join(SIM, "flash_adc_3bit.txt")
    if not (os.path.exists(p_dac) and os.path.exists(p_adc)):
        return

    dd = load_wrdata(p_dac, ["vout", "b3", "b2", "b1", "b0"])
    td, vout_dac = dd["t"], dd["vout"]
    da = load_wrdata(p_adc, ["vin", "vq", "d_code", "q_err"])
    vin_adc, vq_adc, q_err = da["vin"], da["vq"], da["q_err"]

    fig, axes = plt.subplots(1, 3, figsize=(12.5, 3.6))

    # 1) 4-bit R-2R DAC staircase
    axes[0].plot(td * 1e6, vout_dac, "C0", lw=1.8, label="sky130 R-2R Vout")
    ideal_codes = np.floor(td * 1e6).clip(0, 15)
    axes[0].plot(td * 1e6, 1.8 * ideal_codes / 16.0, "k--", lw=1.0, alpha=0.7, label="Ideal VDD*(D/16)")
    axes[0].set_title("4-bit sky130 R-2R DAC")
    axes[0].set_xlabel("Digital Code D (0 .. 15, 1 us/code)")
    axes[0].set_ylabel("Analog Output Vout (V)")
    axes[0].legend(fontsize=8)
    axes[0].grid(True, alpha=0.3)

    # 2) 3-bit Flash ADC transfer staircase
    axes[1].plot(vin_adc, vin_adc, "k--", lw=1.0, label="Ideal analog Vin")
    axes[1].plot(vin_adc, vq_adc, "C3", lw=1.8, label="Quantized Vq (3-bit)")
    axes[1].set_title("3-bit Flash ADC Transfer Curve")
    axes[1].set_xlabel("Analog Input Vin (V)")
    axes[1].set_ylabel("Quantized Level Vq (V)")
    axes[1].legend(fontsize=8)
    axes[1].grid(True, alpha=0.3)

    # 3) Quantization error sawtooth (Vin - Vq)
    axes[2].plot(vin_adc, q_err * 1e3, "C2", lw=1.5)
    lsb_mv = (1.8 / 8.0) * 1e3
    axes[2].axhline(lsb_mv, color="0.5", ls=":", lw=1, label=f"1 LSB = {lsb_mv:.0f} mV")
    axes[2].set_title("Quantization Error (Vin - Vq)")
    axes[2].set_xlabel("Analog Input Vin (V)")
    axes[2].set_ylabel("Error (mV)")
    axes[2].legend(fontsize=8)
    axes[2].grid(True, alpha=0.3)

    fig.suptitle("Module 02d–e: High-Level Data Converter Concepts (sky130 Resistor Ladders)", fontsize=11, y=1.02)
    fig.tight_layout()
    out = os.path.join(SIM, "data_converters.png")
    fig.savefig(out, dpi=150, bbox_inches="tight")
    plt.close(fig)
    print(f"wrote {out}")


if __name__ == "__main__":
    plot_filters()
    plot_sample_hold()
    plot_mixer()
    plot_data_converters()
