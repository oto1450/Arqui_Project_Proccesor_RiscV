# RISC-V Periferics

A single-cycle (monocycle) **RV32I** processor with a basic memory-mapped I/O system, targeting the **Digilent Basys 3** (Artix-7). The project connects the core to the outside world through switches and LEDs mapped into the address space, and serves as a base for future memory and peripheral expansion.
---

## Features

- Single-cycle core written in Verilog implementing the **full RV32I base integer instruction set**
- Memory-mapped peripherals with a dedicated address decoder
- Physical I/O on the Basys 3: 2 slide switches (input) and 2 LEDs (output)
- ISA test program covering every RV32I instruction (`Program/test.txt` / `test.mem`)
- Peripheral demo program (`Program/test2.txt` / `test2.mem`)
- Testbench included
- Automated `.mem` generation flow from a C++ program (work in progress)

---

## Memory Map

| Address range             | Region             | Status                                                                                  |
|---------------------------|--------------------|-----------------------------------------------------------------------------------------|
| `0x0000_0000 – 0x0FFF_FFFF` | Instruction memory | Reserved. Not yet mapped on the bus; will be unified with data memory in the future.    |
| `0x1000_0000 – 0x1FFF_FFFF` | Data memory        | Partially implemented: 2^10 locations, built from LUTs (Basys 3 resource limit).        |
| `0x2000_0000 – 0x2FFF_FFFF` | Peripherals        | Reserved. Switches and LEDs implemented (see below).                                    |

### Peripheral registers

| Address       | Access     | Peripheral | Bits   | Basys 3 pins                        |
|---------------|------------|------------|--------|-------------------------------------|
| `0x2000_0000` | Read-only  | Switches   | `[1:0]`| SW0 = `V17`, SW1 = `V16`            |
| `0x2000_0004` | Write-only | LEDs       | `[1:0]`| LD0 = `U16`, LD1 = `E19`            |

> **Note:** peripheral registers are **word-aligned**. Access them with `lw` / `sw` only. Unaligned accesses (for example `0x2000_0001`) go through the byte-lane alignment logic of `SaveUnit` and can produce wrong data on real hardware.

---

## Repository Structure

```
RISC-V-Periferics/
├── Periferics.xdc      # Basys 3 constraints (clock, switches, LEDs, reset)
│
├── Program/            # Example programs (assembly + .mem)
│   ├── Sum/            # C++ -> .mem automation flow
│   ├── test.mem        # Processor demo
│   ├── Test.txt        # Description of the processor demo
│   ├── test2.mem       # Switches -> LEDs demo (memory image)
│   └── test2.txt       # Switches -> LEDs demo (assembly)
│
├── src/                # Verilog sources
│   ├── RISC_V.v        # Top-level core
│   ├── Datapath.v
│   ├── Control_Unit.v
│   ├── MainDecoder.v
│   ├── ALU_Decoder.v
│   ├── ALU.v
│   ├── Register_File.v
│   ├── Extend.v
│   ├── Inst_Memory.v
│   ├── Data_Memory.v   # Data memory + peripheral bus interface
│   ├── Memory.v
│   ├── Address_Decoder.v
│   ├── LoadUnit.v
│   ├── SaveUnit.v
│   ├── Switches.v
│   ├── Led.v
│   ├── MUX32.v
│   ├── MUX4_32.v
│   ├── FFD32.v
│   ├── SUM4.v
│   └── SUMA.v
└── TB/
    └── RISC_V_tb.v     # Testbench
```

---

## Getting Started

### Requirements

- Xilinx Vivado
- Digilent Basys 3 board

### Build and run on the Basys 3

1. Create a new Vivado project for the Basys 3 (`xc7a35tcpg236-1`).
2. Add every file in `src/` as design sources.
3. Add `Periferics.xdc` as the constraints file.
4. Copy the contents of `Program/test2.mem` into the instruction memory source (`Inst_Memory.v` initialization).
5. Run synthesis, implementation and generate the bitstream.
6. Program the board.

### Hardware I/O

| Signal         | Pin   | Description                         |
|----------------|-------|-------------------------------------|
| `clk`          | `W5`  | 100 MHz on-board oscillator         |
| `reset`        | `U18` | BTNC, active-high                   |
| `sw0`, `sw1`   | `V17`, `V16` | Slide switches (input)       |
| `Led0`, `Led1` | `U16`, `E19` | LEDs (output)                |

> The clock constraint in `Periferics.xdc` must match the real period of the clock that reaches the core. The Basys 3 oscillator is 100 MHz (10 ns). If you divide the clock (MMCM or divider), constrain the resulting clock accordingly. Otherwise the timing report is not reliable.

---

## Example Program: Switches to LEDs

`Program/test2.txt` (assembly) and `Program/test2.mem` (memory image) read the switches and mirror their value onto the LEDs in an infinite loop.

```asm
0x00  lui  s1, 0x20000     # s1 = 0x2000_0000 (peripheral base)
loop:
0x04  lw   t3, 0(s1)       # t3 = {30'b0, sw1, sw0}
0x08  nop
0x0C  nop
0x10  nop
0x14  sw   t3, 4(s1)       # LEDs = t3[1:0]
0x18  jal  zero, loop      # repeat forever
```

Moving the switches should update the LEDs in real time.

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

The testbench is in `TB/RISC_V_tb.v`. Convention for this project: every test is written **in assembly** and simulated first, then checked against the expected results before going to hardware.

Recommended checks:
- Start with the switches at `00`, then change them to `01`, `10` and `11` after a few cycles and verify that `Led0`/`Led1` follow.
- Verify `A`, `WE_LED`, `WD` and `RdSel` on the peripheral bus.

---

## Automated Program Generation (WIP)

`Program/Sum/` contains an automation flow: describe a program in **C++** (under some restrictions), and the **Makefile** generates the `.mem` file automatically. The example implements a sum. Copy the resulting `.mem` into the instruction memory source in Vivado.

---

## Roadmap

- [ ] Unify instruction and data memory into a single memory
- [ ] Fully implement the data memory region (`0x1000_0000 – 0x1FFF_FFFF`)
- [ ] Port to Nexys 4 and KC705 (data memory in DDR)
- [ ] Add more peripherals in the `0x2000_0000` region
- [ ] Integrate an ILA for on-hardware debugging and verification
- [ ] Document the C++ to `.mem` toolchain

---

## Target Hardware

Currently supported: **Digilent Basys 3** only. The XDC file is specific to this board.