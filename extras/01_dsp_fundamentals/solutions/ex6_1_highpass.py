# Exercise 6.1 - 31-tap high-pass at 10 kHz
h_hp = signal.firwin(31, 10_000, fs=FS, pass_zero=False)
y_hp = np.convolve(x, h_hp)[:len(x)]
plt.plot(x, alpha=0.4, label="x"); plt.plot(y_hp, label="high-passed")
plt.xlim(0, 120); plt.legend(); plt.title("only the 15 kHz tone survives");
