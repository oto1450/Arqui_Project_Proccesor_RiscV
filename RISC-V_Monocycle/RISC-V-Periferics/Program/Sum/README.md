# C++ to `.mem` Flow

An automated flow that turns a **C++** program into the `.mem` memory image loaded by the RISC-V Periferics processor. You write C++, run `make`, and copy the generated `.mem` into the instruction memory source in Vivado.

> **Status:** work in progress. The flow is proven with one example (`Suma.cpp`) and has known limitations, listed below. Read them before writing a new program.

---

## How it works

```text
src/startup.S + Suma.cpp
        |  g++ -march=rv32i -mabi=ilp32 -Os -ffreestanding   (compile only, -c)
        v
   startup.o + Suma.o
        |  ld -m elf32lriscv -n -T src/linker.ld
        v
     suma.elf ---------------------> suma.S   (objdump -d, for inspection)
        |  objcopy -O binary -j .text
        v
     suma.bin
        |  python3 one-liner: 1 byte per line, hex
        v
     suma.mem   ->  copy into Vivado (instruction memory)
```

1. **`startup.S`** runs first. The PC starts at `0x0000_0000`, so `_start` is placed there. It sets the stack pointer and jumps to `main()`.
2. **`Suma.cpp`** is the user program.
3. **`linker.ld`** places code in instruction memory and data/stack in data memory, matching the processor memory map.
4. **`objcopy`** extracts only the `.text` section (which also contains `.rodata`, see the linker script) into a raw binary.
5. A Python one-liner prints every byte as two hex digits, one per line. Since the binary is little-endian, the `.mem` is little-endian too.

Linking is done with `ld` directly (no `g++` driver), so no libc, no libgcc and no C++ runtime are pulled in.

---

## Directory contents

```text
Program/Sum/
├── Makefile        # Build automation
├── README.md       # This file
├── Suma.cpp        # Example program: a + b, stored in memory
└── src/
    ├── linker.ld   # Memory layout (IMEM / DMEM) and stack top
    └── startup.S   # Bare-metal entry point
```

Generated files (removed by `make clean`): `startup.o`, `Suma.o`, `suma.elf`, `suma.S`, `suma.bin`, `suma.mem`, `reporte_memoria.txt`.

### `Suma.cpp`

```cpp
#include <stdint.h>

extern "C" int main() {
    volatile uint32_t a = 5;
    volatile uint32_t b = 7;
    volatile uint32_t suma = a + b;
    volatile uint32_t resultado = suma + 0;

    while (1) {
    }
}
```

- `extern "C"` prevents C++ name mangling, so `startup.S` can call `main` by name.
- `volatile` forces real loads and stores, so the values reach data memory and can be observed in simulation. Without it, the optimizer (`-Os`) removes the whole computation.
- The final `while (1)` halts the program in a loop.
- Expected result: `suma` and `resultado` hold `12` (`0x0000_000C`) in the stack region of data memory.

### `src/startup.S`

1. `lui` + `addi` load `_stack_top` into `sp` (`x2`). This pair avoids a `lw` on data memory before the stack exists.
2. `jal ra, main` calls `main()`.
3. If `main()` returns, it spins in an infinite loop.

It does **not** clear `.bss` or copy `.data` (see limitations).

### `src/linker.ld`

| Region | Origin | Size | Used for |
|--------|--------|------|----------|
| `IMEM` | `0x0000_0000` | 1 KB (2^8 words) | `.text`, `.rodata` |
| `DMEM` | `0x1000_0000` | 8 KB (2^13 bytes) | `.data`, `.bss`, stack |

The stack top is `0x1000_2000`, aligned to 16 bytes, and grows downward. Sections `.comment`, `.riscv.attributes`, `.note*` and `.eh_frame*` are discarded.

**Scaling:** if you change the instruction memory size (`2^N` words), set `IMEM` `LENGTH` to `2^N * 4` bytes. If you change the data memory size (`2^DIR` bytes), set `DMEM` `LENGTH` to `2^DIR` bytes. Always keep the linker script and the RTL parameters in sync. `make report` helps you check it.

---

## Requirements

- A RISC-V GNU cross toolchain. The Makefile defaults to `riscv64-linux-gnu-` (Ubuntu packages `g++-riscv64-linux-gnu` and `binutils-riscv64-linux-gnu`). It also works with `riscv64-unknown-elf-`:
  ```bash
  make CROSS=riscv64-unknown-elf
  ```
- `make`
- `python3` (used for the `.bin` to `.mem` step and for the memory report)

The tools used are `g++`, `ld`, `objcopy`, `objdump` and `nm`, all with the `CROSS` prefix. Tested with GCC 13.2.0.

> Because the sources are only compiled (`-c`) with `-march=rv32i -mabi=ilp32` and linked with `ld`, you do **not** need an rv32 multilib. You only need the compiler to accept those flags.

---

## Usage

```bash
cd Program/Sum
make            # = make asm mem: builds suma.S (disassembly) and suma.mem
```

| Target | Output | Purpose |
|--------|--------|---------|
| `make` / `make all` | `suma.S`, `suma.mem` | Full flow |
| `make asm` | `suma.S` | Disassembly to inspect the instructions |
| `make bin` | `suma.bin` | Raw `.text` binary |
| `make mem` | `suma.bin`, `suma.mem` | Memory image for Vivado |
| `make report` | `reporte_memoria.txt` | Memory usage report (see below) |
| `make clean` | | Removes every generated file |
| `make help` | | Lists targets |

Then, in Vivado, copy the contents of `suma.mem` into the instruction memory source (`Inst_Memory.v`) and run simulation or synthesis.

### Compiler flags

| Flag | Reason |
|------|--------|
| `-march=rv32i -mabi=ilp32` | 32-bit base ISA only (no `M`, no `C`) |
| `-Os` | Optimize for size: the instruction memory is only 1 KB |
| `-ffreestanding` | No hosted environment |
| `-fno-exceptions -fno-rtti` | Keeps the C++ runtime out of the image |

Linker: `ld -m elf32lriscv -n -T src/linker.ld` (`-n` disables page alignment).

### `.mem` format

One byte per line, **little-endian** (least significant byte first), hexadecimal, **no comments**:

```
37
21
00
10
```

The first four bytes above are `lui sp, 0x10002` (`0x10002137`), which is what `startup.S` produces for a stack top of `0x1000_2000`. Always compare your `.mem` against `suma.S`.

### Memory report (`make report`)

Generates `reporte_memoria.txt` by reading the regions declared in `linker.ld` and the section sizes of the ELF. It has three blocks:

1. **Declared memory:** origin, size and range of `IMEM` and `DMEM`, plus `_stack_top`.
2. **Real usage:** size, free space and address range of `.text`, `.data` and `.bss`.
3. **Capacity check:** `[OK]` or `[ERROR]` if `.text` exceeds `IMEM` or if `.data + .bss` exceeds `DMEM`.

It does **not** measure stack usage. For that, look in `suma.S` for the largest `addi sp, sp, -N`.

---

## Writing a new program

1. Copy the `Sum/` folder.
2. In the Makefile, change `CPP_SRC` and `TARGET` (they define the `.o`, `.elf`, `.S`, `.bin` and `.mem` names).
3. Keep `extern "C" int main()`.
4. Use `volatile` for anything you want to observe in memory.
5. For peripherals, use pointers to the memory-mapped registers (always word-aligned):
   ```cpp
   volatile uint32_t* const SWITCHES = (volatile uint32_t*)0x20000000;
   volatile uint32_t* const LEDS     = (volatile uint32_t*)0x20000004;

   extern "C" int main() {
       while (1) {
           *LEDS = *SWITCHES;
       }
   }
   ```
6. Run `make` and **inspect `suma.S` before loading the image.** Every instruction must be RV32I. A quick check:
   ```bash
   grep -E '\b(mul|div|rem|ecall|ebreak|csr|c\.)' suma.S
   ```
   It should print nothing.
7. Run `make report` and check that everything fits.
8. Simulate first, then go to the board.

---

## Known limitations

Contributors: these are the main places to improve the flow.

| Limitation | Consequence | Possible fix |
|------------|-------------|--------------|
| Only `.text` is exported (`objcopy -j .text`) | `.data` values are **not initialized** in hardware. Globals with initial values read as zero or garbage | Export `.data` as a second image, or copy it from IMEM to DMEM in `startup.S` (needs `AT>` in the linker script and `_sdata`/`_edata` symbols) |
| `.bss` is not cleared | Uninitialized globals are not guaranteed to be zero | Zero `[_sbss, _ebss)` in `startup.S` with linker symbols |
| `.rodata` is placed in IMEM, but the address decoder returns zero for data reads in `0x0000_0000 – 0x0FFF_FFFF` | String literals, `const` tables and jump tables read **zeros** | Move `.rodata` to DMEM (requires the data image above), or unify instruction and data memory (already on the roadmap) |
| No `M` extension, no libgcc | `*`, `/`, `%` (and 64-bit integer operations) fail at link time with `undefined reference to __mulsi3` or similar | Avoid them, use shifts and adds, or implement `M` in the core |
| No `ECALL` / `EBREAK`, no interrupts | No traps, no `exit()` | Wait for `Zicsr` support |
| No libc, no C++ runtime | No `printf`, `new`, `std::` containers. Global constructors are not run | Keep programs freestanding |
| Memory sizes are declared in two places (linker and RTL) | If they differ, the stack or data can fall outside the real memory | Single source of truth, or have `make report` read the RTL parameters |
| The report is a long Python one-liner inside the Makefile | Hard to read and extend | Move it to `scripts/report.py` |

---

## Roadmap

- [ ] Generate the data memory image (`.data`) alongside the instruction image
- [ ] Zero `.bss` at startup
- [ ] Support multiple `.cpp` files and headers (wildcards in the Makefile)
- [ ] A small peripheral header (`periferics.h`) with named register addresses
- [ ] Automatic check that the image only contains RV32I instructions (turn the `grep` into a `make check` target)
- [ ] Optional simulation target that runs the testbench with the generated `.mem`
- [ ] Move the inline Python to `scripts/`
- [ ] Port the flow to the other cores in the repository