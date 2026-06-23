#!/bin/bash
set -e

echo "Generating config, LUTs, and CSV sequences..."
cd codes/helpers
python3 gen_params.py
python3 LUT_gen.py
python3 csv_gen.py

echo "Compiling and running Verilog simulation..."
cd ..
iverilog -o fft_sim tb_fft.v fft.v helpers/*.v
vvp fft_sim

echo "Plotting resulting comparisons..."
cd helpers
python3 plot.py

echo "Process complete!"
