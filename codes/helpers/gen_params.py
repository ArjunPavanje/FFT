import os

A, B = 32, 32
try:
    with open("../../inputs/params.toml", "r") as f:
        config = dict(line.strip().replace(" ", "").split("=") for line in f if "=" in line)
        A, B = int(config.get("A", A)), int(config.get("B", B))
except Exception:
    pass

with open("../params.vh", "w") as f:
    f.write(f"`define A {A}\n")
    f.write(f"`define B {B}\n")
