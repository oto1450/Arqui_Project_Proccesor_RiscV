# RISC-V Processor Architectures — Monocycle, Pipeline and Pipeline PDC

## Project Overview

This repository contains the development and implementation of **RISC-V processors using Verilog HDL**, based on the **RV32I base integer instruction set architecture**.

The project explores multiple processor microarchitectures—starting with a single-cycle (monocycle) implementation and progressing toward pipelined architectures—to compare RTL design, instruction execution, timing constraints, and FPGA resource utilization.

Currently, the repository includes three processor implementations:

- **RISC-V Monocycle:** A single-cycle processor where each instruction executes within one clock cycle. It has expanded to cover the RV32I base instruction set (omitting `ECALL` and `EBREAK` pending trap/debug support) and is the **active focus** for adding ISA extensions and cache memory as an embedded-system base.
- **RISC-V Pipeline:** A pipelined processor derived from the monocycle architecture, introducing inter-stage pipeline registers to divide execution into multiple stages.
- **RISC-V Pipeline PDC (Proof of Concept):** An experimental pipelined implementation without a hazard detection and handling unit, created to study instruction execution and pipeline behavior without hazard management logic.

All three architectures remain part of the repository roadmap, with **current development concentrated on the Monocycle core**.

---

## Project Status

| Architecture | Description | Current Focus / Status |
|---|---|---|
| RISC-V Monocycle | Single-cycle RV32I processor (excluding `ECALL` / `EBREAK`) | **Active focus:** RV32I complete (except system traps); next steps target ISA extensions, cache memory, and embedded base |
| RISC-V Pipeline | Pipelined processor with pipeline registers | Planned continuation after monocycle milestone |
| RISC-V Pipeline PDC | Pipelined proof of concept without hazard handling | Experimental baseline for hazard study |

---

## Processor Architectures

### 1. RISC-V Monocycle (Current Active Focus)

The monocycle implementation executes each instruction within a single clock cycle and provides the core control unit, datapath, register file, ALU, and memory interfaces for the project.

- **ISA progress:** Expanded across the RV32I base integer instruction set, leaving `ECALL` and `EBREAK` for future trap/environment and debug handling.
- **Current direction:** Evolving into a base for an **embedded system** by integrating ISA extensions (`M`, `C`, `Zicsr`/trap support) and **cache memory** alongside memory-mapped peripherals.

### 2. RISC-V Pipeline

The pipeline implementation extends the monocycle datapath by inserting pipeline registers between five conceptual stages:

```text
IF → ID → EX → MEM → WB

```

Where:

* **IF:** Instruction Fetch
* **ID:** Instruction Decode
* **EX:** Execute
* **MEM:** Memory Access
* **WB:** Write Back

This architecture targets instruction-level parallelism, forwarding, hazard detection, and stall/flush control.

### 3. RISC-V Pipeline PDC (Proof of Concept)

The Pipeline PDC implementation omits hazard detection and forwarding logic to serve as a controlled proof of concept for observing data and control hazards directly during execution.

Comparing Pipeline PDC against the full pipeline implementation highlights why hazard handling is essential for architectural correctness.

---

## Functional Validation

Verification combines targeted functional programs and synthetic instruction streams:

* **Synthetic `.mem` instruction stream:** Generated from the implemented RV32I instruction encodings to exercise decoding, control paths, and datapath execution across instructions.
* **Multiple-of-9 program:** Repeatedly subtracts `9` from an input integer until reaching zero or a negative value, storing the result in **`a0` (`x10`)**:

| Condition | `a0` (`x10`) |
| --- | --- |
| Input is a multiple of 9 | `1` |
| Input is not a multiple of 9 | `0` |

---

## Supported Instructions

The **RISC-V Monocycle** implementation covers the **RV32I base integer instruction set** (`ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`, `ADDI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `LUI`, `AUIPC`, `JAL`, `JALR`, `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`, `LB`, `LH`, `LW`, `LBU`, `LHU`, `SB`, `SH`, `SW`, plus `FENCE` where applicable), excluding `ECALL` and `EBREAK` pending trap/debug support.

The **Pipeline** and **Pipeline PDC** implementations currently track an earlier subset and will be updated as development returns to those cores:

| Category | Monocycle (RV32I Base) | Pipeline / Pipeline PDC (Baseline Subset) |
| --- | --- | --- |
| Arithmetic & Shifts | `ADD`, `SUB`, `ADDI`, `SLL`, `SRL`, `SRA`, `SLLI`, `SRLI`, `SRAI` | `ADD`, `SUB` |
| Logical & Compare | `AND`, `OR`, `XOR`, `ANDI`, `ORI`, `XORI`, `SLT`, `SLTU`, `SLTI`, `SLTIU` | `AND`, `OR` |
| Upper Immediates & Jumps | `LUI`, `AUIPC`, `JAL`, `JALR` | `J` |
| Branches | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` | `BEQ`, `BGE` |
| Memory Access | `LB`, `LH`, `LW`, `LBU`, `LHU`, `SB`, `SH`, `SW` | `LW`, `SW` |
| Environment / Traps | Planned (`ECALL`, `EBREAK` with trap/`Zicsr` support) | Planned |

---

## Repository Structure

```text
Arqui_Project_Proccesor_RiscV/
│
├── RISC-V_Monocycle/
│   ├── Memory_Info/
│   ├── src/
│   ├── TB/
│   ├── RISC_V_Single_XDC.xdc
│   └── README.md
│
├── RISC-V_Pipeline/
│   ├── Memory_Info/
│   ├── src/
│   ├── TB/
│   ├── RISC_V_Pipeline.v
│   ├── RISC_PIPE.xdc
│   └── README.md
│
├── RISC-V_PIPELINE_PDC/
│   ├── Memory_Info/
│   ├── src/
│   ├── TB/
│   ├── RISC_V_Pipeline_PDC.v
│   └── README.md
│
└── README.md

```

* **`src/`**: Verilog RTL modules for each architecture.
* **`TB/`**: Functional testbenches for unit and processor verification.
* **`Memory_Info/`**: `.mem` initialization files and test program documentation.
* **Top-level and `.xdc` files**: Top modules and Vivado FPGA constraints.
* **`README.md`**: Architecture-specific and repository-level documentation.

---

## Tools and Technologies

* **Verilog HDL:** RTL hardware design.
* **AMD/Xilinx Vivado:** Simulation, synthesis, implementation, timing analysis, and FPGA deployment.
* **FPGA Development Boards:** Hardware validation targets.

---

## Development Roadmap

Development remains centered on the **Monocycle** core first, while preserving the multi-architecture roadmap:

1. **Monocycle ISA Extensions & Trap Support:** Add `M` (integer multiply/divide), `C` (16-bit compressed instructions), and `Zicsr` / `ECALL` / `EBREAK` trap/debug handling.
2. **Monocycle Cache & Embedded Base:** Implement instruction/data cache structures (`Tag`/`Index`/`Offset`, valid/dirty bits, refill/write policies, stall/ready handshake) and memory-mapped peripherals for embedded system use.
3. **Pipeline Completion:** Expand RV32I coverage and finish hazard detection, forwarding, stalling, and control hazard handling in the pipelined cores.
4. **Cross-Architecture Comparison & FPGA Validation:** Compare `Fmax`, latency, LUT/BRAM usage, and timing across all architectures on FPGA hardware.

---

## Project Goals

* Design, verify, and compare RISC-V processor microarchitectures in Verilog HDL.
* Build a capable RV32I monocycle base with extensions and cache memory for embedded applications.
* Study instruction-level parallelism, pipeline hazards, and hardware/timing trade-offs on FPGA.

```