# Diffusion-Limited Aggregation (DLA): Morphological Evolution & Fractal Analysis

A 2D on-lattice Diffusion-Limited Aggregation (DLA) simulation built in Fortran with statistical scaling analysis and visualization in Python.

## Key Results
* **Ensemble Fractal Dimension:** $D_f = 1.72 \pm 0.11$ (across 10 independent 5,000-particle runs), closely matching the theoretical 2D DLA value of $\approx 1.71$.
* **Screening Effect:** Captured the transition from isotropic growth to dendritic branching caused by outer tips intercepting incoming random walkers.

![Ensemble Log-Log Scaling Relation](DLA-Fractal-Simulatiion/plots/Figure_1.png)

## Tech Stack
* **Simulation:** Fortran (2D square lattice random walk with dynamic launch/kill boundaries)
* **Analysis & Visualization:** Python (NumPy, Matplotlib)

## How to Run
1. Compile and run the Fortran simulation:
   ```bash
   gfortran src/dla_sim.f90 -o dla_sim
   ./dla_sim
