import math
import os
import numpy as np

os.makedirs("../../inputs", exist_ok=True)
os.makedirs("../../outputs", exist_ok=True)

def fixed_point(n, a, b):
    q = np.round(n * (2 ** b))
    q = np.clip(q, -(2**(a+b-1)), (2**(a+b-1)) - 1)
    return int(q)

N = 8
t = [i for i in range(N)]
A, B = 32, 32
try:
    with open("../../inputs/params.toml", "r") as f:
        config = dict(line.strip().replace(" ", "").split("=") for line in f if "=" in line)
        A, B = int(config.get("A", A)), int(config.get("B", B))
except Exception:
    pass
WIDTH = A + B
sig1 = [0.35 * np.sin(2 * np.pi * i / N) for i in t]
sig2 = [i / N for i in t]
sig3 = [np.exp(-i) for i in t]
sig4 = [0.25 for i in t]
sig5 = [0.25, 0.5, 0.25, 0.5, 0.5, 0.25, 0.5, 0.25]

signals = [sig1, sig2, sig3, sig4, sig5]

for idx, sig in enumerate(signals, 1):
    filename_in = f"../../inputs/input_{idx}.csv" 
    with open(filename_in, "w") as f:
        for val in sig:
            fp_int = fixed_point(val, A, B)
            # Convert to 8-bit 2's complement hex
            hex_str = f"{fp_int & ((1 << WIDTH) - 1):0{WIDTH//4}x}"
            f.write(f"{hex_str}\n")
    # print(f"Generated {filename_in}")

    np_fft = np.fft.fft(sig)
    filename_out = f"../../outputs/npfft_{idx}.csv"
    with open(filename_out, "w") as f:
        for val in np_fft:
            # Write out as "real,imaginary"
            f.write(f"{val.real},{val.imag}\n")
    # print(f"Generated {filename_out}")