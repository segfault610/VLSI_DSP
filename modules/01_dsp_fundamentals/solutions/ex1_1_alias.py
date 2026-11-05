# Exercise 1.1 - 13 kHz sampled at 8 kHz
f, fs = 13_000, 8_000
fa = abs(f - fs * round(f / fs))      # 13000 - 2*8000 = -3000 -> 3000 Hz
print("you will see", fa, "Hz")
