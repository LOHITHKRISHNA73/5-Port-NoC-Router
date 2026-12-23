# 5-Port NoC Router with Threshold-Based Adaptive FIFO Management

## Project Overview

This project presents the RTL design and functional simulation of a five-port Network-on-Chip (NoC) router using Verilog HDL.

The router receives data packets through five input ports, buffers incoming packets using adaptive FIFO management, determines packet destinations using XY dimension-order routing, and forwards packets through the appropriate output ports.

Round-robin arbitration is used to manage competing requests, while grant-hold control maintains packet selection during output backpressure.

**Project Scope:** RTL design, simulation, and functional verification using Xilinx Vivado 2025.1. Physical FPGA implementation and hardware testing are not part of this project.

## Router Architecture

The following diagram illustrates the architecture of the proposed five-port NoC router, including adaptive FIFO management, XY routing, arbitration, grant-hold control, and the 5×5 crossbar switching network.

![Five-Port NoC Router Architecture](Simulation_Results/router_architecture.png)

## Router Ports

The router consists of five input ports and five corresponding output ports:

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

| Bit Positions | Description |
|---|---|
| [15:12] | Destination X coordinate |
| [11:8] | Destination Y coordinate |
| [7:0] | Payload |

## Main Functional Blocks

The proposed five-port NoC router consists of several interconnected RTL modules. Each module performs a specific operation, and together they provide packet buffering, destination routing, arbitration, and data forwarding.

### 1. FIFO (First-In First-Out Buffer)

The FIFO temporarily stores incoming data packets before they are processed and forwarded.

- Each input port has an associated FIFO buffer.
- Packets are stored in the order in which they arrive.
- Data is written when the input is valid and the FIFO is permitted to accept data.
- Data is read when the corresponding packet has been successfully accepted by its destination output.
- FIFO full and empty conditions are monitored to control data transfers.

**Configuration:**
- Number of FIFOs: 5
- FIFO depth: 16 entries per input
- Data width: 16 bits

The FIFO buffering mechanism allows incoming packets to wait when the required output is temporarily unavailable.

### 2. Threshold Controller

The threshold controller monitors FIFO occupancy and generates control signals based on predefined occupancy limits.

Two threshold levels are used:

- **High threshold = 12:** Indicates that FIFO occupancy has reached a high level.
- **Low threshold = 4:** Indicates that FIFO occupancy has decreased to a lower level.

The controller uses these occupancy conditions to manage threshold-based FIFO behavior and support congestion-related backpressure control.

This mechanism helps the router identify when input buffers are becoming heavily occupied and when buffer occupancy has reduced.

### 3. Adaptive FIFO Management

The adaptive FIFO management block combines FIFO buffering and threshold-based control.

- Monitors the occupancy of the five input FIFOs.
- Uses threshold-controller outputs to determine the buffer management state.
- Controls whether additional data can be accepted into the input buffers.
- Generates backpressure-related status signals when buffer conditions require it.
- Supports independent buffering for all five input ports.

By monitoring FIFO occupancy, the router can manage incoming packet traffic and avoid accepting data when the buffer cannot safely accommodate it.

### 4. XY Routing Unit

The routing unit determines the appropriate output port for each packet based on its destination coordinates.

The packet contains destination X and Y coordinates in its header.

The router follows XY dimension-order routing:

1. First, the destination X coordinate is compared with the current router X coordinate.
2. If the destination X coordinate is greater, the packet is routed East.
3. If it is smaller, the packet is routed West.
4. If the X coordinates match, the destination Y coordinate is compared.
5. A greater destination Y selects North, while a smaller destination Y selects South.
6. If both coordinates match, the packet is delivered to the Local port.

This routing method resolves the horizontal direction first and then the vertical direction.

### 5. Round-Robin Arbiter

Multiple input FIFOs may contain packets requesting the same output port. Since an output cannot accept multiple packets simultaneously, arbitration is required.

The round-robin arbiter manages these competing requests.

- Examines the active requests from input ports.
- Selects an eligible requester based on the round-robin priority.
- Updates the priority position after a successful grant.
- Allows competing input requests to receive service over successive arbitration opportunities.

This approach helps prevent a continuously requesting input from monopolizing an output port.

### 6. Five-Output Grant Controller

The five-output grant controller coordinates packet selection across all five output ports.

- Receives routing requests from the five input FIFOs.
- Organizes requests according to their destination output.
- Performs arbitration for each output.
- Generates the corresponding grant selections.
- Prevents an input from being allocated to conflicting output transfers during the same arbitration cycle.

The controller uses a 5×5 grant matrix, representing possible connections between five input FIFOs and five output ports.

### 7. Grant-Hold Controller

The grant-hold controller manages the selected packet when an output is temporarily unable to accept data.

It addresses the backpressure condition between the router and its receiving interface.

- Captures a valid arbitration grant.
- Maintains the selected grant while the output is not ready.
- Keeps the selected packet available during the waiting period.
- Releases the grant after the receiving output accepts the transfer.

This ensures that an ongoing packet transfer is not interrupted merely because the destination temporarily applies backpressure.

### 8. 5×5 Crossbar Switching Network

The crossbar is the data-switching component of the router.

It provides connections between the five input FIFO data paths and the five output ports.

- Receives packet data from the input FIFO heads.
- Uses the grant matrix to determine the selected input-to-output connections.
- Forwards the selected packet to the corresponding output.
- Supports multiple independent transfers when different outputs are requested by different inputs.
- Generates output-valid signals for selected output paths.

The 5×5 crossbar allows the router to perform packet switching without requiring every packet to pass through a single shared data path.

### 9. Integrated Five-Port Router

The top-level five-port router combines all the above functional blocks into one integrated design.

Its operation follows this sequence:

1. Receives packets through the five input interfaces.
2. Stores incoming packets in their respective FIFO buffers.
3. Monitors FIFO occupancy using threshold-based control.
4. Determines the required output direction using the XY routing units.
5. Sends routing requests to the five-output grant controller.
6. Uses arbitration to resolve competing requests.
7. Maintains grants when output backpressure occurs.
8. Transfers selected packets through the crossbar.
9. Removes packets from their input FIFOs after successful output acceptance.

The integrated architecture provides packet buffering, routing, arbitration, and switching within a single five-port NoC router.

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

### Testbench Verification Summary

A total of 15 Verilog testbenches were used for module-level and integrated functional verification.

| No. | Testbench | Verification Purpose |
|---:|---|---|
| 1 | `fifo_tb` | FIFO read and write operations |
| 2 | `threshold_controller_tb` | High and low threshold behavior |
| 3 | `adaptive_fifo_tb` | Adaptive FIFO management |
| 4 | `five_adaptive_fifos_tb` | Five independent adaptive FIFOs |
| 5 | `routing_unit_tb` | XY routing decisions |
| 6 | `round_robin_arbiter_tb` | Round-robin arbitration |
| 7 | `grant_hold_controller_tb` | Grant retention during backpressure |
| 8 | `five_output_grant_controller_tb` | Five-output grant allocation |
| 9 | `crossbar_tb` | Crossbar switching operation |
| 10 | `five_port_router_tb` | Integrated router packet forwarding |
| 11 | `five_port_router_stress_tb` | Router stress testing |
| 12 | `five_port_router_contention_tb` | Contention handling |
| 13 | `five_port_router_fairness_tb` | Arbitration fairness |
| 14 | `five_port_router_reset_tb` | Reset behavior |
| 15 | `fsm_controller_tb` | FSM controller operation |

All 15 testbenches were run, and successful simulation results were observed.

### Stress Test Result

The integrated router stress test successfully transferred 60 queued packets.

- All 60 packets transferred.
- FIFOs drained successfully.
- Backpressure was released.
- No testbench errors were reported.

### RTL Analysis

The final RTL Linter reported **zero violations**.

## Simulation Results and Waveforms

The following screenshots provide visual evidence of the RTL simulation and design analysis performed in Xilinx Vivado 2025.1.

### 1. Five-Port Router Simulation

The integrated router simulation verifies packet forwarding through the five input and output ports.

![Five-Port Router Simulation](Simulation_Results/five_port_router_waveform.png)

### 2. Router Stress Test

The stress test verifies the router under multiple packet transfers. A total of 60 queued packets were successfully transferred, and all FIFOs were drained.

![Router Stress Test](Simulation_Results/stress_test_waveform.png)

### 3. Crossbar Simulation

The crossbar simulation verifies packet switching between input FIFO paths and the corresponding output ports.

![Crossbar Simulation](Simulation_Results/crossbar_simulation.png)

### 4. RTL Linter Analysis

The final RTL Linter analysis reported zero violations.

![RTL Linter Results](Simulation_Results/rtl_linter_zero_violations.png)

### 5. Elaborated Router Design

The elaborated design provides a structural view of the integrated five-port router in Vivado.

![Elaborated Router Design](Simulation_Results/elaborated_router_design.png)

## Tools Used

- Verilog HDL
- Xilinx Vivado 2025.1
- RTL Behavioral Simulation
- Vivado RTL Linter

## How to Run the Simulation

The project can be simulated using Xilinx Vivado 2025.1.

### Prerequisites

- Xilinx Vivado 2025.1 installed.
- Basic knowledge of Verilog HDL and RTL simulation.

### Simulation Steps

1. Clone or download this repository from GitHub.

   ```bash
   git clone https://github.com/LOHITHKRISHNA73/5-Port-NoC-Router.git
   ```

2. Open Xilinx Vivado 2025.1.

3. Create a new RTL project using the Vivado New Project Wizard.

4. Add the Verilog design files from the `RTL/` directory under Design Sources.

5. Add the Verilog testbench files from the `Testbenches/` directory under Simulation Sources.

6. Select the required testbench as the simulation top module.

7. Open **Flow Navigator → Simulation → Run Simulation → Run Behavioral Simulation**.

8. Observe the simulation waveform and console output to verify the functionality of the selected module.

9. Repeat the process with the other testbenches to verify the individual modules and the integrated five-port router.

### Expected Simulation Results

The testbenches are designed to verify:

- FIFO read and write functionality.
- Threshold-based FIFO management.
- XY routing decisions.
- Round-robin arbitration.
- Grant retention during output backpressure.
- Crossbar switching.
- Integrated five-port packet forwarding.
- Contention, fairness, and reset behavior.
- Router stress testing with 60 queued packets.

Successful testbench execution should produce the corresponding PASS messages in the Vivado simulation console.

**Note:** Select the appropriate testbench as the simulation top for each verification run. The `five_port_router` module is the integrated router design, not a testbench.

5-Port-NoC-Router/
│
├── RTL/
│   └── Verilog design source files
│
├── Testbenches/
│   └── Module-level and integrated testbenches
│
├── Simulation_Results/
│   ├── router_architecture.png
│   ├── crossbar_simulation.png
│   ├── elaborated_router_design.png
│   ├── five_port_router_waveform.png
│   ├── rtl_linter_zero_violations.png
│   └── stress_test_waveform.png
│
├── CITATION.cff
├── CONTRIBUTING.md
├── LICENSE
└── README.md

## Future Scope

- Interconnect multiple router instances to develop a mesh-based NoC.
- Implement and test the design on a physical FPGA board.
- Evaluate packet latency and throughput.
- Explore additional congestion-management techniques.

## Project Status

Five-port NoC router RTL design and functional simulation completed.

**Note:** This repository contains a single five-port router design, not a complete interconnected multi-router NoC.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## Author

**Lohith Krishna**

GitHub: [LOHITHKRISHNA73](https://github.com/LOHITHKRISHNA73)
