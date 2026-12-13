# Exercise 2.1 - echo: y[n] = x[n] + 0.5 x[n-50]
h = np.zeros(51); h[0] = 1.0; h[50] = 0.5
x = np.r_[np.ones(10), np.zeros(100)]
y = np.convolve(x, h)
plt.stem(y, basefmt=" "); plt.title("pulse + its echo 50 samples later");
