# Adaptive Multi-Junction Traffic Grid Controller (AMTGC)

## Project Overview
AMTGC is a Verilog-based intelligent traffic control system designed to coordinate multiple traffic junctions using adaptive signal timing, pedestrian arbitration, emergency vehicle priority, and green-wave synchronization.

## Key Features
- Adaptive traffic signal timing based on traffic density.
- Green-wave coordination between two junctions.
- Shared pedestrian request arbitration.
- Emergency override with immediate ALL-RED signal control.
- Safe junction recovery after emergency conditions.
- Modular RTL architecture.

## Design Parameters

| Parameter | Value |
|---|---:|
| Base green time | 8 cycles |
| Minimum green time | 6 cycles |
| Maximum green time | 12 cycles |
| Yellow time | 3 cycles |
| Red clearance time | 2 cycles |
| Pedestrian time | 6 cycles |
| Green-wave delay | 4 cycles |

## RTL Modules
- `amtgc_top.v`
- `junction_controller.v`
- `generic_timer.v`
- `ped_arbiter.v`
- `green_wave_coordinator.v`
- `emergency_controller.v`
- `adaptive_timing_controller.v`

## Verification
The design was simulated using ModelSim Intel FPGA Edition 2020.1.

Verification includes:
- Timer and junction controller testing.
- Pedestrian arbitration testing.
- Green-wave timing verification.
- Adaptive timing verification.
- Emergency override and recovery testing.
- Top-level integration and randomized safety testing.

## Tools Used
- Verilog HDL
- ModelSim Intel FPGA Edition 2020.1
- Git and GitHub

## Repository Structure
```text
AMTGC/
├── rtl/
├── tb/
├── sim/
└── docs/
```

## Author
Dhanraj Y

## Project Status
RTL design and simulation verification completed. 
