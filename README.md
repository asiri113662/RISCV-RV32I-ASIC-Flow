# 32-bit Single-Cycle RISC-V (RV32I) Processor - RTL to GDSII

A 32-bit Single-Cycle RISC-V (`RV32I`) processor designed from scratch in Verilog HDL, functionally verified using Icarus Verilog & GTKWave, and hardened into a physical ASIC layout (GDSII) using **OpenLane 2** and the **SkyWater 130nm PDK** (`sky130_fd_sc_hd`).

---

## Architecture & Supported Instructions

The processor (`top` module) implements a single-cycle datapath and control architecture consisting of:
* **Program Counter (`program_counter` & `pcplus4`):** Synchronous 32-bit PC with asynchronous active-high reset.
* **Instruction Memory (`instruction_mem`):** 64 × 32-bit word-aligned instruction storage.
* **Register File (`register_file`):** 32 × 32-bit general-purpose registers (`x0` hardwired to zero).
* **Immediate Generator (`imm_gen`):** Sign-extension unit for I-type, S-type, and B-type instructions.
* **Control & ALU Control (`control_unit` & `alu_control_unit`):** Main opcode decoder and secondary function decoder.
* **ALU (`alu_unit`):** 32-bit arithmetic and logic unit with `Zero` flag generation.
* **Data Memory (`data_memory`):** 64 × 32-bit data storage supporting word-level read/write operations.

### Supported Instruction Set (RV32I Subset)
| Type | Instructions | Opcode (`[6:0]`) | Description |
| :--- | :--- | :--- | :--- |
| **R-Type** | `ADD`, `SUB`, `AND`, `OR` | `0110011` | Register-to-register arithmetic & logic |
| **I-Type** | `ADDI` | `0010011` | Immediate addition |
| **Load** | `LW` | `0000011` | Load 32-bit word from Data Memory |
| **Store** | `SW` | `0100011` | Store 32-bit word to Data Memory |
| **Branch** | `BEQ` | `1100011` | Conditional branch if equal |

---

## Repository Structure

```text
RISC-V-RV32I-ASIC-Flow/
├── rtl/
│   └── risc1.v                # Synthesizable Verilog RTL for the RV32I processor
├── tb/
│   └── test_bench.v           # Self-checking Verilog testbench (ADDI, ADD, SUB, SW, LW)
├── openlane/
│   └── config.json            # OpenLane 2 ASIC hardening configuration
├── results/
│   ├── top.gds                # Final signoff GDSII layout
│   └── metrics.json           # Post-PnR PPA and signoff metrics
└── README.md
