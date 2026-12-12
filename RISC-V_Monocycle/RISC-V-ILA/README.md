# RISC-V Single-Cycle Processor — On-Chip Verification with Vivado ILA (KC705)

This directory contains the hardware implementation and on-chip verification setup for a complete **32-bit RISC-V (RV32I) Single-Cycle Processor**, validated in real time on an **AMD/Xilinx Kintex-7 KC705 Evaluation Kit** using Vivado's **Integrated Logic Analyzer (ILA)**.

> **Documentation:** Check [`ILA.pdf`](./ILA.pdf) in this folder for a step-by-step tutorial on configuring, synthesizing, and debugging basic signals with Vivado ILA.

---

## Directory Structure

```text
RISC-V-ILA/
├── program/
│   ├── test.mem              # Machine code (hex) loaded into Instruction Memory
│   └── Test.txt   
│           # Assembly / instruction reference for the test program
├── src/
│   ├── Wrapper_ILA_KC705.v   # Top-level module (Clocking Wizard + RISC-V + ILA IP)
│   ├── RISC_V.v              # Top-level RV32I processor core
│   ├── Control_Unit.v        # Main Decoder + ALU Decoder wrapper
│   ├── MainDecoder.v         # Opcode decoding and control signal generation
│   ├── ALU_Decoder.v         # Funct3 / Funct7 ALU operation decoding
│   ├── Datapath.v            # Core datapath interconnections
│   ├── ALU.v                 # 32-bit Arithmetic Logic Unit
│   ├── Register_File.v       # 32x32-bit general-purpose register bank (x0 hardwired to 0)
│   ├── InstMem.v             # Instruction Memory (initialized from program/test.mem)
│   ├── Data_Memory.v         # Data Memory (RAM)
│   ├── LoadUnit.v            # Byte/Halfword/Word sign/zero extension for loads (LB, LH, LW, LBU, LHU)
│   ├── SaveUnit.v            # Byte/Halfword/Word alignment for stores (SB, SH, SW)
│   ├── Extend.v              # Immediate generator (I, S, B, U, J types)
│   ├── FFD32.v               # 32-bit Program Counter (PC) register
│   ├── MUX32.v               # 2-to-1 32-bit multiplexer
│   ├── MUX4_32.v             # 4-to-1 32-bit multiplexer
│   ├── SUMA.v                # Branch/Jump target adder
│   └── SUM4.v                # PC + 4 incrementer
│
├── TB/
│   └── ILA_TB.v              # Testbench for pre-synthesis behavioral simulation
│
├── xdc/
│   └── ILA_KC705.xdc         # Physical pinout and timing constraints for the KC705 board
│
├── ILA.pdf                   # Tutorial: Basic Vivado ILA setup and waveform capture
│
└── README.md
```

---

## Hardware & Clocking Architecture

The **KC705** board provides an onboard **200 MHz LVDS differential system clock** (`SYSCLK_P` / `SYSCLK_N`). Because the single-cycle datapath requires sufficient slack for memory and ALU propagation within a single clock period, the design down-converts the input clock using Xilinx's **Clocking Wizard IP**:

| Parameter | Specification |
| --- | --- |
| **Target FPGA** | Xilinx Kintex-7 `xc7k325tffg900-2` (KC705) |
| **Input Clock** | 200 MHz Differential (`LVDS`) |
| **Core Operating Clock** | 80 MHz Single-Ended (`clk_out1` from Clocking Wizard) |
| **Debug Core** | Vivado Integrated Logic Analyzer (`ila_0`) |

### Porting to Other Boards (Single-Ended Clock)

If you are targeting an FPGA board with a **single-ended clock** (e.g., Basys 3, Arty A7, Arty Z7):

1. Recreate the **Clocking Wizard IP** to accept a single-ended input clock matching your board's oscillator (e.g., 100 MHz or 125 MHz) and output **80 MHz**.
2. Update `src/Wrapper_ILA_KC705.v` to replace the differential `clk_p` / `clk_n` ports with a single `clk` input.
3. Replace `xdc/ILA_KC705.xdc` with the master constraints file for your target board.

---

## Vivado Setup & Reproduction Steps

1. **Create a New RTL Project** in Vivado targeting the **KC705 Evaluation Platform** (or part `xc7k325tffg900-2`).
2. **Add Sources:**
* Add all `.v` files from `src/` as Design Sources.
* Add `program/test.mem` as a Design Source (ensure `InstMem.v` points to the correct relative or absolute path for `$readmemh`).
* Add `TB/ILA_TB.v` as a Simulation Source.
* Add `xdc/ILA_KC705.xdc` as a Constraints file.

3. **Generate Required Xilinx IPs** (matching the instance names in `Wrapper_ILA_KC705.v`):
* **Clocking Wizard (`clk_wiz_0`):** Set primary input to `200.000 MHz` Differential Clock Capable Pin, and configure `clk_out1` to `80.000 MHz`.
* **ILA (`ila_0`):** Configure the probe widths and number of probes to match the signals wired in `Wrapper_ILA_KC705.v` (e.g., PC, current instruction, ALU result, register write data/address) and set an appropriate sample data depth (e.g., `1024` or `4096`).

4. **Simulate (Optional):** Run behavioral simulation using `TB/ILA_TB.v` to verify instruction execution before synthesis.
5. **Synthesize, Implement & Generate Bitstream:** Run the full implementation flow and ensure timing constraints pass at 80 MHz.
6. **Hardware Debug:**
* Open **Hardware Manager**, connect to the KC705 via JTAG, and program the device (`.bit` and `.ltx` probe files).
* In the ILA dashboard, set a trigger condition (such as `PC == 32'h00000000` or reset de-assertion) and capture real-time execution waveforms.

---

## Next Steps in This Repository

* **SoC & Peripheral Integration:** Extending this verified RV32I core with memory-mapped I/O (GPIO for LEDs/switches, UART controller, timers) in dedicated folders.
* **Multi-Board Support:** Adapting the wrapper and constraints for additional Xilinx FPGA platforms (Artix-7 / Zynq-7000).

