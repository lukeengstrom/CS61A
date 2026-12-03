import numpy as np

# Example data arrays (ensure consistent units, e.g., L in dm, c in g/mL)
L = np.array([1.0, 1.0, 2.0, 2.0])      # path lengths
c = np.array([0.05, 0.10, 0.05, 0.10])  # concentrations
theta = np.array([3.3, 6.7, 6.6, 13.4]) # measured angles (degrees)

# Combined x-variable
Lc = L * c

# Linear fit with intercept (deg=1) and covariance matrix
params, cov = np.polyfit(Lc, theta, deg=1, cov=True)

alpha = params[0]
alpha_err = np.sqrt(cov[0, 0])

print(f"[alpha] = {alpha:.2f} ± {alpha_err:.2f}")