# FPGA-Based Integer Square-Root Architectures

## Overview

This repository contains the VHDL implementations and testbenches of five different hardware architectures for computing the integer square root of an unsigned 64-bit input.

The project explores two square-root algorithms, Newton–Raphson and non-restoring digit recurrence, implemented using different hardware organisations. The architectures are evaluated through functional simulation and FPGA synthesis.

## Implemented Architectures

| Architecture | Algorithm | Hardware Organisation |
|---|---|---|
| Architecture 1 | Newton–Raphson | Sequential |
| Architecture 2 | Non-restoring | Sequential |
| Architecture 3 | Non-restoring | Combinational |
| Architecture 4 | Non-restoring | Pipelined |
| Architecture 5 | Non-restoring | Structural sequential with shared adder/subtractor and FSM |

## Repository Structure

```text
FPGA-Based-Integer-Square-Root-Architectures/
│
├── Architecture_1_Newton/
│   ├── sqrt1.vhd
│   ├── testbench.vhd
│   ├── RTL_netlist_sqrt_arch1.jpeg
│   ├── Simulation_sqrt_arch1.png
│   ├── ADE_project-Resource Usage Summary.rpt
│   └── simlog.txt
│
├── Architecture_2_Non_Restoring/
│   ├── sqrt2.vhd
│   ├── testbench.vhd
│   ├── RTL_netlist_sqrt_arch2.jpeg
│   ├── Simulation_sqrt_arch2.png
│   └── Arch2-Resource Usage Summary.rpt
│
├── Architecture_3_Combinational/
│   ├── sqrt3.vhd
│   ├── testbench.vhd
│   ├── RTL_netlist_sqrt_arch3.jpeg
│   ├── Simulation_sqrt_arch3.png
│   ├── ADE_project-Resource Usage Summary.rpt
│   └── simlog.txt
│
├── Architecture_4_Pipeline/
│   ├── sqrt4.vhd
│   ├── testbench.vhd
│   ├── RTL_netlist_sqrt_arch4.jpeg
│   ├── Simulation_sqrt_arch4.png
│   └── ADE_project-Resource Usage Summary.rpt
│
├── Architecture_5_Structural/
│   ├── sqrt_arch5.vhd
│   ├── adder_subtractor.vhd
│   ├── testbench5.vhd
│   ├── RTL_netlist_sqrt_arch5.jpeg
│   ├── Simulation_sqrt_arch5.png
│   └── ADE_project-Resource Usage Summary.rpt
│
├── ADE_Architecture_Resource_Comparison.xlsx
├── Timing_Comparison_All_Architectures.xlsx
├── constraint.sdc
└── README.md
```

**Note:** Simulation logs, waveform images, and synthesis reports are included where available. Each architecture folder contains its corresponding VHDL implementation and testbench.

## Design Specifications

- **Input:** 64-bit unsigned integer
- **Output:** 32-bit unsigned integer
- **Target FPGA:** Altera Cyclone II EP2C20F484C7
- **HDL:** VHDL

The expected output is the integer square root:

$$
Z = \lfloor \sqrt{A} \rfloor
$$

where:
- $A$ is the unsigned input value.
- $Z$ is the largest integer satisfying:

$$
Z^2 \leq A < (Z+1)^2
$$

## Functional Verification

Each architecture is accompanied by a VHDL testbench to verify its functionality.

The test vectors include:

| Input (Decimal) | Expected Square Root |
|---:|---:|
| 0 | 0 |
| 1 | 1 |
| 7 | 2 |
| 15 | 3 |
| 512 | 22 |
| 5,499,030 | 2,345 |
| 1,194,877,489 | 34,567 |

Simulation waveforms are included in the respective architecture folders.

## Tools Used

- **Vivado:** VHDL simulation and functional verification.
- **Quartus II 13.0 SP1:** FPGA synthesis and implementation analysis.
- **Target device:** Altera Cyclone II EP2C20F484C7.

## Evaluation

The five architectures are compared based on:

- Logic element utilisation.
- Combinational logic and register utilisation.
- Maximum operating frequency.
- Timing performance.

The comparison highlights the trade-offs between hardware resource sharing, parallelism, and timing performance. The resource and timing comparison spreadsheets are included in the repository.

## Authors

- **Hepziba Susan Kirubakaran** — CentraleSupélec, Université Paris-Saclay
- **Sibi Selvan Suresh Babu** — Télécom Paris, Institut Polytechnique de Paris

## Project Context

This repository accompanies an academic project on FPGA-based integer square-root computation, exploring the impact of algorithm selection and hardware architecture on implementation characteristics.
