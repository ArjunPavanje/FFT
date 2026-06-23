import numpy as np

A, B = 32, 32
try:
    with open("../../inputs/params.toml", "r") as f:
        config = dict(line.strip().replace(" ", "").split("=") for line in f if "=" in line)
        A, B = int(config.get("A", A)), int(config.get("B", B))
except Exception:
    pass
N = 8

def fixed_point(n, a, b):
    q = np.round(n * (2 ** b))
    q = np.clip(q, -(2**(a+b-1)), (2**(a+b-1)) - 1)
    return int(q)

def gen_lut_val(i, N, A, B):
    exponent_re = np.real(np.exp(-1j*2*np.pi*i/N))
    exponent_im = np.imag(np.exp(-1j*2*np.pi*i/N))
    return fixed_point(exponent_re, A, B), fixed_point(exponent_im, A, B)

def format_v_num(val, width):
    if val < 0:
        val = (1 << width) + val  # E.g., for width 8: 256 + (-23) = 233
    
    # Calculate the number of hex digits needed (4 bits per digit) for neat padding
    hex_digits = (width + 3) // 4 
    
    # Format as {width}'h{hex_value}
    return f"{width}'h{val:0{hex_digits}x}"

with open("LUT.v", "w") as f:
    f.write("module LUT #(\n")
    f.write(f"    parameter A = {A},\n")
    f.write(f"    parameter B = {B}\n")
    f.write(")(\n")
    f.write("    input [5:0] index,\n")
    f.write("    output reg [A+B-1:0] out_re,\n")
    f.write("    output reg [A+B-1:0] out_im\n")
    f.write(");\n")
    f.write("\n")
    f.write("always @(*) begin\n")
    f.write("    case(index)\n")
    for i in range(N):
        out_re, out_im = gen_lut_val(i, N, A, B)
        f.write(f"        6'd{i}: begin\n")
        f.write(f"            out_re = {format_v_num(out_re, A+B)};\n")
        f.write(f"            out_im = {format_v_num(out_im, A+B)};\n")
        f.write("        end\n")
    f.write("    endcase\n")
    f.write("end\n")
    f.write("endmodule\n")
    print("LUT generated successfully")