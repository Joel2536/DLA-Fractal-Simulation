import numpy as np
import matplotlib.pyplot as plt

# Load the coordinates from a single Fortran run
data = np.loadtxt('cluster_10k.csv', delimiter=',', skiprows=1)

# Shift coordinates so the seed (originally at 401, 401) is centered at (0, 0)
x = data[:, 0] - 1001
y = data[:, 1] - 1001

plt.figure(figsize=(8, 8))

# Plot particles with reduced marker size (s=5) to reveal fine branching details
plt.scatter(x, y, c=range(len(x)), cmap='plasma', marker='s', s=5)

plt.title('DLA Cluster Morphology (N=10000)')
plt.xlabel('X Coordinate')
plt.ylabel('Y Coordinate')
plt.axis('equal')
plt.grid(True, linestyle='--', alpha=0.4)

plt.tight_layout()
plt.show()    