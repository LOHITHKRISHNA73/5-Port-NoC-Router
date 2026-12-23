# 5-Port NoC Router with Threshold-Based Adaptive FIFO Management

## Project Overview

This project presents the RTL design and functional simulation of a five-port Network-on-Chip (NoC) router using Verilog HDL.

The router receives data packets through five input ports, buffers incoming packets using adaptive FIFO management, determines packet destinations using XY dimension-order routing, and forwards packets through the appropriate output ports.

Round-robin arbitration is used to manage competing requests, while grant-hold control maintains packet selection during output backpressure.

**Project scope:** RTL design, simulation and functional verification using Xilinx Vivado 2025.1. Physical FPGA implementation and hardware testing are not part of this project.

## Router Architecture

The router consists of five ports:

- North
- South
- East
- West
- Local

It is designed as a building block that can be interconnected with other routers to form a larger NoC.

## Design Specifications

| Parameter | Configuration |
|---|---|
| Number of ports | 5 |
| Packet width | 16 bits |
| FIFO depth | 16 entries per input |
| High threshold | 12 |
| Low threshold | 4 |
| Routing algorithm | XY dimension-order routing |
| Arbitration | Round-robin |
| Switching fabric | 5×5 crossbar |
| Design language | Verilog HDL |
| Development tool | Xilinx Vivado 2025.1 |

## Packet Format

Each packet is 16 bits wide.

| Bit positions | Description |
|---|---|
| [15:12] | Destination X coordinate |
| [11:8] | Destination Y coordinate |
| [7:0] | Payload |

## Main Functional Blocks

### 1. Adaptive FIFO Management
Five input FIFOs buffer incoming packets. FIFO occupancy is monitored using high and low thresholds to support threshold-based buffer management and backpressure control.

### 2. XY Routing Unit
Determines the required output direction based on destination coordinates. X direction is resolved first, followed by Y direction.

### 3. Round-Robin Arbitration
Manages competing requests for the same output port using a round-robin selection policy.

### 4. Grant-Hold Controller
Maintains the selected grant when the destination output is not ready and releases it after the transfer is accepted.

### 5. Five-Output Grant Controller
Coordinates arbitration and grant selection across the five output ports.

### 6. 5×5 Crossbar
Connects selected input FIFO data to the appropriate output port.

## Verification and Simulation

Multiple Verilog testbenches were developed to verify individual modules and the integrated router.

Verification includes:

- FIFO read and write operations.
- Threshold controller behavior.
- Adaptive FIFO management.
- XY routing for all five directions.
- Round-robin arbitration.
- Grant holding during backpressure.
- Crossbar switching.
- Integrated five-port packet forwarding.
- Simultaneous independent transfers.
- Contention and fairness scenarios.
- Reset behavior.
- Router stress testing.

### Stress Test Result

The integrated router stress test successfully transferred 60 queued packets.

- All 60 packets transferred.
- FIFOs drained successfully.
- Backpressure was released.
- No testbench errors were reported.

### RTL Analysis

The final RTL Linter reported zero violations.

## Tools Used

- Verilog HDL
- Xilinx Vivado 2025.1
- RTL Behavioral Simulation
- Vivado RTL Linter

## Repository Structure

```text
5-Port-NoC-Router/
│
├── RTL/
│   └── Verilog design source files
│
├── Testbenches/
│   └── Module-level and integrated testbenches
│
├── Simulation_Results/
│   └── Simulation waveforms and verification screenshots
│
└── README.md
```

## Future Scope

- Interconnect multiple router instances to develop a mesh-based NoC.
- Implement and test the design on a physical FPGA board.
- Evaluate packet latency and throughput.
- Explore additional congestion-management techniques.

## Project Status

Five-port NoC router RTL design and functional simulation completed.

**Note:** This repository contains a single five-port router design, not a complete interconnected multi-router NoC.

## Author

Lohith Krishna

GitHub: [LOHITHKRISHNA73](https://github.com/LOHITHKRISHNA73)
