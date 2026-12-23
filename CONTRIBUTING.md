# Contributing Guidelines

Thank you for your interest in contributing to the 5-Port NoC Router with Threshold-Based Adaptive FIFO Management project.

Contributions, suggestions, bug reports, and improvements are welcome.

## Project Overview

This project implements a five-port Network-on-Chip router using Verilog HDL.

The design includes:

- Five input and output ports: North, South, East, West, and Local.
- Adaptive FIFO management with threshold-based control.
- XY dimension-order routing.
- Round-robin arbitration.
- Grant-hold control.
- 5×5 crossbar switching network.

## How to Contribute

### 1. Report a Bug

If you identify a problem:

- Check whether the issue has already been reported.
- Describe the problem clearly.
- Include the affected RTL module or testbench.
- Provide simulation logs or waveform screenshots when available.
- Explain the expected and actual behavior.

### 2. Suggest an Improvement

Suggestions related to the following areas are welcome:

- FIFO management and congestion control.
- Routing logic.
- Arbitration and fairness.
- Crossbar switching.
- Simulation and verification.
- RTL optimization and code readability.

### 3. Submit Code Changes

1. Fork this repository.
2. Create a separate branch for your changes.
3. Make the required RTL or testbench modifications.
4. Run the relevant simulation testbenches.
5. Check for RTL lint violations.
6. Commit your changes with a clear description.
7. Submit a pull request explaining the modifications.

## Coding Guidelines

- Use clear and meaningful Verilog signal and module names.
- Maintain consistent indentation and formatting.
- Keep RTL modules modular and readable.
- Avoid unnecessary changes to existing functionality.
- Include or update testbenches when modifying RTL behavior.
- Verify that changes do not introduce simulation errors.

## Verification Requirements

Before submitting changes:

- Run the affected module-level testbenches.
- Run the integrated router testbench when appropriate.
- Check packet forwarding and output backpressure behavior.
- Verify reset and arbitration behavior where relevant.
- Review RTL Linter results.

## Discussion and Feedback

For questions, suggestions, or project-related discussions, use the GitHub Issues section of this repository.

Thank you for helping improve this project!
