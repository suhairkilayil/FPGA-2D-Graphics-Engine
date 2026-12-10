# FPGA-2D-Graphics-Engine

### Design and Implementation of a BRAM-Based 2D Graphics Processing Unit Using Verilog HDL

A custom FPGA-based graphics engine that executes rectangle drawing commands through a dedicated command controller and renders graphics into a 320 × 240 RGB565 framebuffer.

## About the Project

This project focuses on designing and implementing a simple 2D Graphics Processing Unit (GPU) using Verilog HDL. The architecture uses a command-driven approach in which drawing instructions are stored in BRAM, fetched and decoded by an FSM-based command controller, and executed by a dedicated graphics engine.

The graphics engine generates pixel addresses and writes RGB565 data into framebuffer memory to construct the final image. The design is simulated and tested on a Xilinx Artix-7 FPGA.

## Key Features

- Hardware-based rectangle rendering.
- FSM-based GPU command controller.
- BRAM-based drawing command storage.
- Pixel-by-pixel graphics rendering.
- 320 × 240 RGB565 framebuffer.
- JTAG-to-AXI memory access and debugging.
- ILA and VIO-based hardware monitoring.

## Architecture

```text
       Command BRAM
            |
            v
   GPU Command Controller
            |
            v
      Graphics Engine
            |
            v
     Framebuffer BRAM
       (320 × 240)
            |
            v
      Rendered Image
```

## Hardware Specifications

| Parameter | Specification |
|---|---|
| HDL | Verilog |
| FPGA | Xilinx Artix-7 |
| Development Tool | Vivado |
| Simulation | Vivado XSim |
| Resolution | 320 × 240 |
| Color Format | RGB565 |
| Framebuffer | 76,800 pixels |
| Memory | Block RAM |
| Rendering Primitive | Rectangle |

## RTL Modules

| Module | Description |
|---|---|
| `gpu_top.v` | Top-level GPU integration |
| `gpu_command_controller.v` | Fetches, decodes and executes commands |
| `graphics_engine.v` | Performs pixel-by-pixel rectangle rendering |

## Repository Structure

```text
FPGA-2D-Graphics-Engine/
│
├── RTL/
│   ├── gpu_top.v
│   ├── gpu_command_controller.v
│   └── graphics_engine.v
│
├── IP/
│   ├── command_bram/
│   └── framebuffer_bram/
│
├── Simulation/
│   └── tb_gpu.v
│
├── Constraints/
│   └── gpu.xdc
│
├── TCL/
├── Results/
│   └── framebuffer_output.png
├── Documentation/
│
├── README.md
└── .gitignore
```

## Verification

- Verified using Vivado XSim.
- Tested rectangle rendering and framebuffer writes.
- Verified a 20 × 15 rectangle with 300 pixel writes.
- Zero invalid writes and zero pixel mismatches in the test case.
- Hardware debugging using ILA, VIO and JTAG-to-AXI.
- Framebuffer data extracted and converted into a 320 × 240 image using Python.

## Tools & Technologies

Verilog HDL · Vivado · XSim · Block Memory Generator · ILA · VIO · JTAG-to-AXI · Python

## Future Enhancements

- Additional graphics primitives.
- CPU interface and SoC integration.
- VGA/HDMI display output.
- Improved rendering performance.

## Author

**Suhair K**

Electronics and Communication Engineering

[GitHub](https://github.com/) | [LinkedIn](https://www.linkedin.com/)
