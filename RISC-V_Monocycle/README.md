# RISC-V Monocycle Processor

A 32-bit single-cycle RISC-V processor implementation developed in **Verilog HDL**, based on the **RV32I Instruction Set Architecture (ISA)** and evolving toward an embedded-system base with ISA extensions and cache memory.

This project explores the design and implementation of a single-cycle processor—including its datapath, control unit, register file, arithmetic and logic operations, and memory interfaces—and serves as the foundation for adding standard RISC-V extensions and cache hierarchy support.

## Overview

The processor follows a **single-cycle microarchitecture**, executing each supported instruction within a single clock cycle.

Its design is organized around two main blocks:

* **Control Unit:** Decodes instructions and generates control signals (`PCSrc`, `ResultSrc`, `MemWrite`, `ALUSrcA`, `ALUSrcB`, `ImmSrc`, `RegWrite`, `ALUControl`, `LoadSize`, `LoadUnsigned`, `SaveSize`).
* **Datapath:** Executes arithmetic, logical, branch/jump, and load/store operations while updating the Program Counter (`PC`) across a 32-bit datapath and a 32 x 32-bit register file.

The current implementation covers the **RV32I base integer instruction set** (excluding `ECALL` and `EBREAK`, which transfer control to an execution/trap environment or debugger and require trap/debug handling) and has been exercised with a synthetic `.mem` instruction stream generated to validate instruction decoding and execution paths, alongside a multiple-of-9 test program.

## Architecture

The processor implements a conventional single-cycle datapath with five conceptual execution stages occurring within one clock cycle:

```text
Instruction Fetch
       |
       v
Instruction Decode
       |
       v
     Execute
       |
       v
 Memory Access
       |
       v
   Write Back

```

### Main Components

* **Program Counter (PC):** Holds the current instruction address and computes the next `PC` (`PC + 4` or branch/jump target).
* **Instruction Memory (`Memoria2`):** Stores program instructions and supplies the word addressed by `PC`.
* **Control Unit (`Control_Unit`, `MainDecoder`, `ALU_Decoder`):** Decodes `opcode`, `funct3`, and `funct7` fields to drive datapath multiplexers, ALU operations, and memory access widths.
* **Register File (`Register_File`):** 32 registers of 32 bits (`x0` hardwired to zero), two asynchronous read ports, and one synchronous write port.
* **Immediate Generator (`Extend`):** Extracts and sign-extends immediate fields across RV32I instruction formats.
* **Arithmetic Logic Unit (`ALU`):** Executes arithmetic, logical, shift, and comparison operations.
* **Data Memory (`Data_Memory`):** Handles byte, halfword, and word loads (signed/unsigned) and stores.
* **Multiplexers and Adders (`MUX32`, `MUX4_32`, `SUM4`, `SUMA`, `FFD32`):** Manage operand routing, address calculation, and state registers.

## Supported Instructions

| Category | Instructions |
| --- | --- |
| Arithmetic (R / I) | `ADD`, `SUB`, `ADDI` |
| Shifts (R / I) | `SLL`, `SRL`, `SRA`, `SLLI`, `SRLI`, `SRAI` |
| Logical (R / I) | `AND`, `OR`, `XOR`, `ANDI`, `ORI`, `XORI` |
| Comparisons | `SLT`, `SLTU`, `SLTI`, `SLTIU` |
| Upper Immediates | `LUI`, `AUIPC` |
| Branches | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` |
| Jumps | `JAL`, `JALR` |
| Memory Access | `LB`, `LH`, `LW`, `LBU`, `LHU`, `SB`, `SH`, `SW` |
| System / Environment (Planned) | `ECALL`, `EBREAK` (pending trap/debug mechanism) |

## Repository Structure

```text
RISC-V_Monocycle/
│
├── Memory_Info/
│   ├── Div9_LM.txt
│   ├── programa2.mem
│   ├── Test.txt
│   └── test.mem
│
├── src/
│   ├── ALU.v
│   ├── ALU_Decoder.v
│   ├── Control_Unit.v
│   ├── Data_Memory.v
│   ├── Datapath.v
│   ├── Extend.v
│   ├── FFD32.v
│   ├── MainDecoder.v
│   ├── Memoria2.v
│   ├── MUX32.v
│   ├── MUX4_32.v
│   ├── Register_File.v
│   ├── SUM4.v
│   └── SUMA.v
│
├── TB/
│   ├── ALU_tb.v
│   ├── Extend_tb.v
│   └── RISC_V_Single_tb.v
│
├── RISC_V_Single.v
├── RISC_V_Single_XDC.xdc
└── README.md

```

### Directory Description

* **`src/`**: Verilog RTL modules implementing the datapath, control unit, register file, and memories.
* **`TB/`**: Simulation testbenches for individual units and top-level processor verification.
* **`Memory_Info/`**: Memory initialization `.mem` files and reference notes for test programs.
* **`RISC_V_Single.v`**: Top-level processor module connecting `Control_Unit` and `Datapath`.
* **`RISC_V_Single_XDC.xdc`**: Pin and timing constraints for FPGA implementation in Vivado.
* **`README.md`**: Project documentation and roadmap.

## Functional Verification

Verification covers both targeted functional tests and synthetic instruction sequences:

* **Synthetic `.mem` instruction stream:** Generated to exercise the implemented RV32I instruction encodings, control decode paths, and datapath routing.
* **Multiple-of-9 program (`Div9_LM.txt` / `programa2.mem`):** Repeatedly subtracts `9` from an input integer until reaching zero or a negative value, writing the result to `a0` (`x10`):

| Condition | `a0` (`x10`) |
| --- | --- |
| Input is a multiple of 9 | `1` |
| Input is not a multiple of 9 | `0` |

## Simulation and Verification

The design can be simulated in **AMD/Xilinx Vivado**:

1. Open Vivado and create or open the RTL project.
2. Select the target FPGA device or board.
3. Set `RISC_V_Single.v` as the top-level module.
4. Add all Verilog files from `src/` and testbenches from `TB/`.
5. Ensure `.mem` files from `Memory_Info/` are accessible to the simulation working directory (`$readmemh` / `$readmemb`).
6. Run behavioral simulation using `RISC_V_Single_tb.v`, `ALU_tb.v`, or `Extend_tb.v`.

## FPGA Implementation

The project includes `RISC_V_Single_XDC.xdc` for synthesis and implementation in Vivado:

1. RTL elaboration.
2. Synthesis.
3. Implementation (place and route).
4. Static timing analysis.

Review clock period definitions and pin assignments in `RISC_V_Single_XDC.xdc` whenever targeting a different FPGA board or clock frequency.

## Roadmap: Extensions, Cache, and Embedded Base

The next phase turns this RV32I monocycle core into a reusable base for an **embedded system**:

### 1. RISC-V ISA Extensions

* **`M` extension:** Hardware integer multiplication and division (`MUL`, `MULH`, `MULHSU`, `MULHU`, `DIV`, `DIVU`, `REM`, `REMU`).
* **`C` extension (RVC):** 16-bit compressed instructions to reduce code footprint in embedded memories, with instruction alignment/expansion before decode.
* **Control/Status & Trap support (`Zicsr` + `ECALL`/`EBREAK`):** CSR access and synchronous trap entry/return (`mepc`, `mcause`, `mtvec`) needed for firmware services and debugging.

### 2. Cache Memory Hierarchy

* **Instruction / Data cache design:** Direct-mapped or set-associative cache with explicit `Tag`, `Index`, and `Offset` bit slicing, valid bits, and dirty bits (for write-back policies).
* **Write & refill policies:** Write-through or write-back with write-allocate/no-write-allocate and line refill logic backed by main memory or bus interfaces.
* **Stall / ready signaling:** Handshake signals (`stall` / `ready`) so the processor can pause cleanly during cache misses or multi-cycle extension operations.

### 3. Embedded System Integration

* **Memory-mapped peripherals:** UART, GPIO, timers, and interrupt/status registers addressed in a unified memory map.
* **Resource & timing trade-offs:** Comparing LUT, BRAM, and `Fmax` impact on FPGA as extensions and cache structures are added.

## Technologies

* **Verilog HDL**
* **AMD/Xilinx Vivado**
* **RISC-V ISA (`RV32I`, roadmap for `M`, `C`, `Zicsr`)**
* **FPGA Development Boards**

## Related Projects

This module belongs to a multi-architecture RISC-V repository:

* **RISC-V Pipeline:** Pipelined implementation with pipeline registers and hazard handling.
* **RISC-V Pipeline PDC:** Experimental pipelined implementation without hazard handling.

See the top-level repository `README.md` for an overview across all architectures.