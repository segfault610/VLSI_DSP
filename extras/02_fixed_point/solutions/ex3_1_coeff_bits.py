# Exercise 3.1 - integer coefficients for 6 and 12 bits
for CW in (6, 12):
    print(f"CW={CW:2d}:", to_fixed(h, CW, CW - 1))
# with 6 bits the outer taps h[0], h[7] (~0.0034) round to 0 -> two multipliers disappear
