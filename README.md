# FPGA Transformer Attention Prototype

This project implements a **minimal FPGA accelerator for transformer attention**, designed for demonstration.

## Features
- **Dot product engine** (Q × Kᵀ).
- **Toy softmax** (normalize vector by sum).
- **Multiply with V** to produce attention result.
- Fully in **Verilog RTL** with a **Cocotb testbench**.
 
It is intentionally tiny (N=4) but reflects real FPGA accelerator design patterns:
- Pipelined RTL modules
- Memory tiling concepts
- Integration with Python/Numpy for verification

## Run
```bash
cd sim
make SIM=icarus
