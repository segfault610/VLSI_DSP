# Exercise 4.1 - find the hidden tones
w = np.hanning(len(hidden))
H = np.abs(np.fft.rfft(hidden * w))
f = np.fft.rfftfreq(len(hidden), 1 / fs_h)
plt.plot(f, 20 * np.log10(H)); plt.xlabel("Hz"); plt.ylabel("dB")
peaks, _ = signal.find_peaks(H, height=8 * np.median(H))
print("peaks at (Hz):", np.round(f[peaks]))      # ~1234, 3210, 4321
