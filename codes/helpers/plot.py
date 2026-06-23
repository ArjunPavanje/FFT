import numpy as np
import matplotlib.pyplot as plt
import os

A, B = 32, 32
try:
    with open("../../inputs/params.toml", "r") as f:
        config = dict(line.strip().replace(" ", "").split("=") for line in f if "=" in line)
        A, B = int(config.get("A", A)), int(config.get("B", B))
except Exception:
    pass
WIDTH = A + B
FRAC_SCALE = 2 ** B

def hex_to_float(hex_str, width):
    """Converts a two's complement hex string to a float based on fixed-point width."""
    val = int(hex_str.strip(), 16)
    if val >= (1 << (width - 1)):
        val -= (1 << width)
    return val / FRAC_SCALE

def process_and_plot():
    # Loop through all 5 test cases
    for f_idx in range(1, 6):
        verilog_file = f"../../outputs/output_{f_idx}.csv"
        python_file = f"../../outputs/npfft_{f_idx}.csv"
        
        if not os.path.exists(verilog_file) or not os.path.exists(python_file):
            print(f"Skipping set {f_idx}: Missing Verilog or Python output file.")
            continue
            
        # 1. Read Verilog FFT output data (Hex converted to Complex Float)
        verilog_fft = []
        with open(verilog_file, 'r') as f:
            for line in f:
                if line.strip():
                    parts = line.split(',')
                    re_val = hex_to_float(parts[0], WIDTH)
                    im_val = hex_to_float(parts[1], WIDTH)
                    verilog_fft.append(re_val + 1j * im_val)
        verilog_fft = np.array(verilog_fft)

        # 2. Read Python FFT reference data (Raw Complex Float)
        python_fft = []
        with open(python_file, 'r') as f:
            for line in f:
                if line.strip():
                    parts = line.split(',')
                    re_val = float(parts[0])
                    im_val = float(parts[1])
                    python_fft.append(re_val + 1j * im_val)
        python_fft = np.array(python_fft)
        
        # Calculate Magnitude and Phase
        mag_verilog   = np.abs(verilog_fft)
        mag_python    = np.abs(python_fft)
        
        phase_verilog = np.angle(verilog_fft)
        phase_python  = np.angle(python_fft)

        THRESHOLD = 1e-6
        phase_verilog[mag_verilog < THRESHOLD] = 0.0
        phase_python[mag_python < THRESHOLD] = 0.0

        # 3. Plotting
        samples_to_plot = min(len(verilog_fft), len(python_fft))
        x_axis = np.arange(samples_to_plot)
        
        fig, axs = plt.subplots(2, 1, figsize=(10, 6))
        fig.suptitle(f"FFT Comparison: File Set {f_idx} (First {samples_to_plot} bins)", fontsize=14, fontweight='bold')
        
        # Magnitude Stem Plot
        axs[0].stem(x_axis, mag_python[:samples_to_plot], linefmt='C0-', markerfmt='C0o', basefmt='k-', label='Python Unquantized Reference')
        axs[0].stem(x_axis, mag_verilog[:samples_to_plot], linefmt='r--', markerfmt='rx', basefmt='k-', label='Verilog Quantized Output')
        axs[0].set_title('Magnitude |X(k)|')
        axs[0].set_ylabel('Magnitude')
        axs[0].grid(True, linestyle=':', alpha=0.6)
        axs[0].legend()

        # Phase Stem Plot
        axs[1].stem(x_axis, phase_python[:samples_to_plot], linefmt='C0-', markerfmt='C0o', basefmt='k-', label='Python Unquantized Phase')
        axs[1].stem(x_axis, phase_verilog[:samples_to_plot], linefmt='r--', markerfmt='rx', basefmt='k-', label='Verilog Quantized Phase')
        axs[1].set_title('Phase ∠X(k) (with 1e-6 noise threshold)')
        axs[1].set_xlabel('Frequency Bin (k)')
        axs[1].set_ylabel('Phase (radians)')
        axs[1].grid(True, linestyle=':', alpha=0.6)
        axs[1].legend()

        plt.tight_layout()
        plot_path = f"../../plots/comparison_plot_{f_idx}.png"
        
        # Ensure the plots directory exists before saving
        os.makedirs("../../plots", exist_ok=True)
        plt.savefig(plot_path, dpi=150)
        print(f"Generated clean magnitude/phase stem plot for set {f_idx} at {plot_path}")
        
        # plt.show() # Uncomment if you want them to display during runtime

if __name__ == "__main__":
    process_and_plot()