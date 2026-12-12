# RISC-V Base

A 32-bit single-cycle **RV32I** processor written in **Verilog HDL**. It is the first core of the *RISC-V Monocycle* family: a clean baseline (datapath, control unit, register file, load/store units) on top of which later variants add peripherals, ISA extensions and cache memory.

---

## Features

- Single-cycle microarchitecture: every instruction completes in one clock cycle
- RV32I base integer ISA, except `ECALL` and `EBREAK` (they need a trap/debug mechanism)
- 32 x 32-bit register file (`x0` hardwired to zero), two asynchronous read ports, one synchronous write port
- Byte, halfword and word accesses (`lb`, `lbu`, `lh`, `lhu`, `lw`, `sb`, `sh`, `sw`) through dedicated `LoadUnit` and `SaveUnit` modules
- Unit testbenches (ALU, immediate generator) and a top-level testbench
- Test programs in assembly and machine code, including a multiple-of-9 program

---

## Processor Family

| Core | Description | Status |
|------|-------------|--------|
| **RISC-V-Base** (this folder) | RV32I single-cycle core | Stable |
| **RISC-V-Periferics** | Base core + memory-mapped I/O (switches and LEDs) on Basys 3 | See its own README |
| Extensions / cache | `M`, `C`, `Zicsr`, cache hierarchy | Planned |

---

## Architecture

Control and datapath are separated. The control unit decodes each instruction and drives the datapath, which executes all five conceptual stages within one clock cycle.

```text
Instruction Fetch -> Decode -> Execute -> Memory Access -> Write Back
```

### Components

| Module | File | Role |
|--------|------|------|
| Top level | `RISC_V.v` | Connects `Control_Unit` and `Datapath` |
| Control unit | `Control_Unit.v`, `MainDecoder.v`, `ALU_Decoder.v` | Decodes `opcode`, `funct3`, `funct7` |
| Datapath | `Datapath.v` | PC logic, operand routing, write-back |
| Register file | `Register_File.v` | 32 x 32-bit registers |
| Immediate generator | `Extend.v` | Extracts and sign-extends immediates for all formats |
| ALU | `ALU.v` | Arithmetic, logic, shifts, comparisons |
| Instruction memory | `InstMem.v` | Supplies the instruction addressed by `PC` |
| Data memory | `Data_Memory.v` | Data storage |
| Load / store units | `LoadUnit.v`, `SaveUnit.v` | Size selection, sign/zero extension, byte lanes |
| Cache | `Cache_Memory.v` | Work in progress (see Roadmap) |
| Support blocks | `MUX32.v`, `MUX4_32.v`, `SUM4.v`, `SUMA.v`, `FFD32.v` | Muxes, adders, PC register |

### Control signals

`PCSrc`, `ResultSrc`, `MemWrite`, `ALUSrcA`, `ALUSrcB`, `ImmSrc`, `RegWrite`, `ALUControl`, `LoadSize`, `LoadUnsigned`, `SaveSize`

---

## Supported Instructions

| Category | Instructions |
|----------|--------------|
| Arithmetic (R / I) | `ADD`, `SUB`, `ADDI` |
| Shifts (R / I) | `SLL`, `SRL`, `SRA`, `SLLI`, `SRLI`, `SRAI` |
| Logical (R / I) | `AND`, `OR`, `XOR`, `ANDI`, `ORI`, `XORI` |
| Comparisons | `SLT`, `SLTU`, `SLTI`, `SLTIU` |
| Upper immediates | `LUI`, `AUIPC` |
| Branches | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` |
| Jumps | `JAL`, `JALR` |
| Memory access | `LB`, `LH`, `LW`, `LBU`, `LHU`, `SB`, `SH`, `SW` |
| System (planned) | `ECALL`, `EBREAK` (pending trap/debug mechanism) |

---

## Repository Structure

```text
RISC-V-Base/
│
├── Program/
│   ├── Div9_LM.txt       # Multiple-of-9 program (assembly)
│   ├── Div9_LM.mem       # Multiple-of-9 program (memory image)
│   ├── Test.txt          # ISA test (assembly + expected results)
│   └── test.mem          # ISA test (memory image)
│
├── src/
│   ├── RISC_V.v          # Top level
│   ├── Control_Unit.v
│   ├── MainDecoder.v
│   ├── ALU_Decoder.v
│   ├── Datapath.v
│   ├── ALU.v
│   ├── Register_File.v
│   ├── Extend.v
│   ├── InstMem.v
│   ├── Data_Memory.v
│   ├── LoadUnit.v
│   ├── SaveUnit.v
│   ├── MUX32.v
│   ├── MUX4_32.v
│   ├── FFD32.v
│   ├── SUM4.v
│   └── SUMA.v
│
├── TB/
│   ├── ALU_tb.v          # ALU unit test
│   ├── Extend_tb.v       # Immediate generator unit test
│   └── RISC_V_tb.v       # Top-level test
├── XDC
│   ├── RISC_V_ArtyZ7.xdc    # Constraints for Arty Z7-20
│   └── RISC_V_KC705.xdc
└── README.md
```

---

## Programs

| Program | Files | Purpose |
|---------|-------|---------|
| ISA test | `Program/Test.txt`, `Program/test.mem` | Exercises RV32I instructions. Each line lists the expected result, so you can compare against the register file and memory in simulation. |
| Multiple of 9 | `Program/Div9_LM.txt`, `Program/Div9_LM.mem` | Repeatedly subtracts `9` from an input integer until it reaches zero or a negative value, and writes the result to `a0` (`x10`). |

| Condition | `a0` (`x10`) |
|-----------|--------------|
| Input is a multiple of 9 | `1` |
| Input is not a multiple of 9 | `0` |

### `.mem` format

One byte per line, **little-endian** (least significant byte first), with `//` comments:

```
// 0x00: lui s1, 0x20000    (0x200004B7)
B7
04
00
20
```

---

## Simulation

1. Create or open a Vivado RTL project.
2. Select the target device or board.
3. Add every file in `src/` as design sources and `TB/` as simulation sources.
4. Set `RISC_V.v` as the top module (or the testbench you want to run as the simulation top).
5. Make the `.mem` file visible to the simulator (`$readmemh`), either by adding it to the project or by using a path relative to the simulation working directory.
6. Run behavioral simulation with `RISC_V_tb.v`, `ALU_tb.v` or `Extend_tb.v`.

Convention for this project: write every test **in assembly**, simulate it, and check the results against the expected values before going to hardware.

---

## FPGA Implementation

The folder XDC contains the pin and clock constraints for the **Arty Z7-20** and **KC705 Evaluation Kit**.

1. RTL elaboration
2. Synthesis
3. Implementation (place and route)
4. Static timing analysis

> The clock constraint must match the real period of the clock that reaches the core. If you change the board or divide the clock (MMCM or divider), update the XDC. Otherwise the timing report is not reliable.

---

## Roadmap

### 1. ISA extensions
- [ ] **`M`**: hardware multiplication and division (`MUL`, `MULH`, `MULHSU`, `MULHU`, `DIV`, `DIVU`, `REM`, `REMU`)
- [ ] **`C`**: 16-bit compressed instructions, with alignment/expansion before decode
- [ ] **`Zicsr` + `ECALL`/`EBREAK`**: CSR access and trap entry/return (`mepc`, `mcause`, `mtvec`)

### 2. Cache hierarchy
- [ ] Instruction/data cache with explicit `Tag`, `Index` and `Offset` slicing, valid and dirty bits
- [ ] Write-through or write-back, with write-allocate / no-write-allocate and line refill
- [ ] `stall` / `ready` handshake to pause the core on cache misses or multi-cycle operations

### 3. Embedded system integration
- [x] Memory-mapped peripherals: first step in `RISC-V-Periferics` (switches and LEDs)
- [ ] UART, timers, interrupt/status registers
- [ ] Study LUT, BRAM and `Fmax` trade-offs as features are added

---

## Technologies

- Verilog HDL
- AMD/Xilinx Vivado
- RISC-V ISA (`RV32I`; roadmap for `M`, `C`, `Zicsr`)
- FPGA development boards (Arty Z7-20)

See the top-level repository `README.md` for an overview across all architectures.