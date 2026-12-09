import numpy as np
import matplotlib.pyplot as plt
import glob

# Gather all ensemble CSV files in the directory
file_list = glob.glob('cluster_*.csv')
df_values = []

plt.figure(figsize=(8, 6))

for file in file_list:
    data = np.loadtxt(file, delimiter=',', skiprows=1)
    
    # Shift coordinates to the origin
    x = data[:, 0] - 401
    y = data[:, 1] - 401
    total_particles = len(x)
    
    N_values = []
    Rg_values = []
    
    # Step by 50 to optimize calculation speed
    for n in range(50, total_particles + 1, 50):
        x_current = x[:n]
        y_current = y[:n]
        
        # Calculate center of mass and Radius of Gyration
        x_cm = np.mean(x_current)
        y_cm = np.mean(y_current)
        rg = np.sqrt(np.mean((x_current - x_cm)**2 + (y_current - y_cm)**2))
        
        N_values.append(n)
        Rg_values.append(rg)
        
    ln_N = np.log(N_values)
    ln_Rg = np.log(Rg_values)
    
    # Calculate Df (slope) via linear regression for this specific run
    slope, intercept = np.polyfit(ln_Rg, ln_N, 1)
    df_values.append(slope)
    
    # Plot this run's scatter data faintly
    plt.plot(ln_Rg, ln_N, alpha=0.3, label='_nolegend_')

# Calculate ensemble statistics
mean_df = np.mean(df_values)
std_df = np.std(df_values)

print(f"Processed {len(file_list)} independent clusters.")
print(f"Mean Fractal Dimension (Df): {mean_df:.3f} +/- {std_df:.3f}")

# Plot best-fit line representing the mean
overall_ln_Rg = np.linspace(min(ln_Rg), max(ln_Rg), 100)
overall_ln_N = mean_df * overall_ln_Rg + intercept  # using intercept of the last run as an approx offset for the visual line
plt.plot(overall_ln_Rg, mean_df * overall_ln_Rg + (np.mean(ln_N) - mean_df * np.mean(ln_Rg)), 
         color='red', linestyle='--', linewidth=2, label=f'Mean Fit ($D_f$ = {mean_df:.2f})')

plt.title(f'Ensemble Log-Log Scaling Relation\nMean $D_f = {mean_df:.2f} \pm {std_df:.2f}$')
plt.xlabel('$\ln(R_g)$')
plt.ylabel('$\ln(N)$')
plt.legend()
plt.grid(True, linestyle='--', alpha=0.6)
plt.show()