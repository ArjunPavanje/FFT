# Radix-2 8-Point FFT in Verilog

A fully pipelined **8-point Radix-2 Decimation-in-Frequency (DIF) Fast Fourier Transform (FFT)** implementation in Verilog.

The design implements a **streaming Single-Path Delay Feedback (SDF) architecture**, capable of accepting one complex input sample every clock cycle while sustaining a throughput of one complex output sample per clock after the pipeline is filled.

The project demonstrates the complete design flow of a hardware FFT implementation, starting from the mathematical derivation of the DFT and radix-2 decomposition, progressing through butterfly scheduling and twiddle-factor multiplication, and ending with simulation, verification, and comparison against Intel Quartus FFT IP.

---


## Pipeline Architecture

The FFT is implemented using a **Single-Path Delay Feedback (SDF)** pipeline.

### Stage Delays

| Stage   | Delay Length |
| ------- | ------------ |
| Stage 1 | 4            |
| Stage 2 | 2            |
| Stage 3 | 1            |

Each stage alternates between:

1. **Store/Pass Mode**

   * Samples are stored in delay elements.

2. **Butterfly Mode**

   * Sum branch:
   * 
   * Difference branch:

---

## Twiddle Factors

The implementation uses a look up table

---

## Throughput and Latency

* Input rate: **1 complex sample/clock**
* Output rate: **1 complex sample/clock**
* Frame size: **8 samples**
* Pipeline depth: **3 stages**

After the initial fill latency, the design continuously streams FFT outputs.

---



---

## Running the code

### Requirements

* Icarus Verilog (`iverilog`)
* GTKWave (optional)

### Build and Run

Make the script executable:

```bash
chmod +x run.sh
```

Run:

```bash
./run.sh
```

Simulation produces CSV files in an Outputs/ folder. These outputs were verified against a Python reference implementation. Five different input sequences were tested and compared against NumPy/Python FFT results (both phase and magnitude response). Obtained results, usage utilization, comparission with Intel Quartus FFT IP, illustration of pipeline can be found in the pdf.

---
