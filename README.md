# 8×8 Systolic MAC Accelerator – RTL to GDSII Implementation

## Overview
This project demonstrates the complete **RTL-to-GDSII implementation** of an **8×8 systolic array-based neural network accelerator** using pipelined Multiply-Accumulate (MAC) units.

The design covers the full VLSI flow including:
- RTL design
- Functional verification
- Logic synthesis
- Timing optimization
- Physical design (floorplan → CTS → routing)
- Power and timing analysis

---

## Key Features
- 8×8 systolic array architecture for parallel computation  
- Pipelined MAC units for high throughput  
- Timing-optimized design with positive slack  
- DRC-clean physical layout  
- Power-aware implementation with detailed analysis  

---

## Tools & Technologies
- **RTL Design & Simulation:** ModelSim  
- **Synthesis & Timing Analysis:** Synopsys Design Compiler  
- **Physical Design:** Cadence Innovus  
- **Technology Library:** Nangate 45nm (Academic PDK)  

---

## Design Flow
1. RTL design of MAC unit and systolic array  
2. Testbench-based functional verification  
3. Synthesis using Synopsys Design Compiler  
4. Timing optimization and constraint tuning  
5. Floorplanning and placement  
6. Clock Tree Synthesis (CTS)  
7. Routing and post-route optimization  
8. DRC verification and final layout generation  

---

## Results Summary

| Metric | Value |
|------|------|
| Total Power | ~40.55 mW |
| Internal Power | ~23.36 mW |
| Switching Power | ~16.86 mW |
| Leakage Power | ~0.34 mW |
| Timing (WNS) | Positive |
| DRC Violations | 0 |

---

## Repository Structure
rtl/
├── pe_mac.v
├── systolic_array_8.v
└── tiny_nn_layer.v

testbench/
└── tb_tiny_nn_layer.v

simulation/
├── simulation_log.jpg
├── simulation_waveform_1.jpg
└── simulation_waveform_2.jpg

synthesis/
├── netlist/
│   └── tiny_nn_layer.vg
├── reports/
│   ├── tiny_nn_layer.area
│   ├── tiny_nn_layer.pow
│   └── tiny_nn_layer.tim
└── scripts/
    ├── dc-tiny_nn_layer.tcl
    └── tiny_nn_layer.sdc

physical_design/
├── clock_tree_routing_structure.jpg
├── cts_clock_tree_skew_profile.jpg
├── drc_clean_verification.jpg
├── post_route_physical_layout.jpg
├── streamOut.map
├── Tiny_NN_Layer.gds (compressed)
└── reports/
    ├── preCTS_timing.summary
    ├── postCTS_timing.summary
    └── postroute_power_report.rpt

## Key Outputs

### 🔹 Final Physical Layout
![Final Layout](physical_design/post_route_physical_layout.jpg)

### 🔹 Clock Tree Structure (CTS)
![CTS](physical_design/clock_tree_routing_structure.jpg)

### 🔹 DRC Clean Verification
![DRC](physical_design/drc_clean_verification.jpg)

---

## Notes
- The **GDSII file is included in compressed format** due to GitHub size limitations  
- Design successfully achieves:
  - **Zero DRC violations**
  - **Positive timing closure**
  - **Optimized power consumption**

---

## Learning Outcomes
- Complete RTL-to-GDSII design flow  
- Timing closure and STA debugging  
- Clock Tree Synthesis (CTS) understanding  
- Power analysis and optimization  
- Hands-on experience with Synopsys & Cadence tools  

---

## Author
**Govardhana Kondapaturi**  
MS Electrical & Computer Engineering  
California State University, Fresno  

---

## ⭐ Support
If you found this project useful, consider giving it a ⭐
