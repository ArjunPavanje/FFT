#!/bin/bash

iverilog -o fft_sim tb_fft.v fft.v helpers/*.v
vvp fft_sim
