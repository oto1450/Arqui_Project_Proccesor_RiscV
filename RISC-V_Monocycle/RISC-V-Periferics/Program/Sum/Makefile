CROSS       := riscv64-linux-gnu
CXX         := $(CROSS)-g++
LD          := $(CROSS)-ld
OBJCOPY     := $(CROSS)-objcopy
OBJDUMP     := $(CROSS)-objdump
PYTHON      := python3

ARCH_FLAGS  := -march=rv32i -mabi=ilp32 -Os -ffreestanding -fno-exceptions -fno-rtti
AS_SRC      := src/startup.S
CPP_SRC     := Suma.cpp
LDSCRIPT    := src/linker.ld

AS_OBJ      := $(AS_SRC:.S=.o)
CPP_OBJ     := $(CPP_SRC:.cpp=.o)
OBJS        := $(AS_OBJ) $(CPP_OBJ)

TARGET      := suma
ELF         := $(TARGET).elf
ASM_OUT     := $(TARGET).S
BIN         := $(TARGET).bin
MEM         := $(TARGET).mem

SIZE        := $(CROSS)-size
NM          := $(CROSS)-nm
REPORT      := reporte_memoria.txt

.PHONY: all asm bin mem report clean help

all: asm mem

# Paso clave: genera suma.S con el desensamblado RV32I para inspeccionar instrucciones
asm: $(ASM_OUT)

$(ELF): $(OBJS) $(LDSCRIPT)
	$(LD) -m elf32lriscv -n -T $(LDSCRIPT) $(OBJS) -o $@

$(AS_OBJ): $(AS_SRC)
	$(CXX) $(ARCH_FLAGS) -c $< -o $@

$(CPP_OBJ): $(CPP_SRC)
	$(CXX) $(ARCH_FLAGS) -c $< -o $@

$(ASM_OUT): $(ELF)
	$(OBJDUMP) -d -m riscv:rv32 $< > $@

bin: $(BIN)

report: $(REPORT)

$(REPORT): $(ELF) $(LDSCRIPT)
	@$(PYTHON) -c ' \
import re, subprocess; \
ld = open("$(LDSCRIPT)").read(); \
imem_m = re.search(r"IMEM[^:]*:\s*ORIGIN\s*=\s*([^,\s]+)\s*,\s*LENGTH\s*=\s*([^\s\r\n]+)", ld); \
dmem_m = re.search(r"DMEM[^:]*:\s*ORIGIN\s*=\s*([^,\s]+)\s*,\s*LENGTH\s*=\s*([^\s\r\n]+)", ld); \
parse_sz = lambda s: int(s[:-1],0)*(1024 if s[-1].upper()=="K" else (1024*1024 if s[-1].upper()=="M" else 1)) if s[-1].upper() in ("K","M") else int(s,0); \
imem_orig = int(imem_m.group(1),0) if imem_m else 0; \
imem_len  = parse_sz(imem_m.group(2)) if imem_m else 0; \
dmem_orig = int(dmem_m.group(1),0) if dmem_m else 0; \
dmem_len  = parse_sz(dmem_m.group(2)) if dmem_m else 0; \
hdr = subprocess.check_output(["$(OBJDUMP)", "-h", "$(ELF)"], text=True); \
secs = {}; \
for line in hdr.splitlines(): \
    m = re.match(r"^\s*\d+\s+(\S+)\s+([0-9a-fA-F]+)\s+([0-9a-fA-F]+)\s+([0-9a-fA-F]+)", line); \
    if m: secs[m.group(1)] = (int(m.group(2),16), int(m.group(3),16)); \
syms = subprocess.check_output(["$(NM)", "-n", "$(ELF)"], text=True); \
stack_top = None; \
for line in syms.splitlines(): \
    p = line.strip().split(); \
    if len(p) >= 3 and p[-1] == "_stack_top": stack_top = int(p[0], 16); \
text_sz, text_vma = secs.get(".text", (0, imem_orig)); \
data_sz, data_vma = secs.get(".data", (0, dmem_orig)); \
bss_sz,  bss_vma  = secs.get(".bss",  (0, dmem_orig)); \
dmem_used = data_sz + bss_sz; \
imem_end = text_vma + text_sz - 1 if text_sz > 0 else text_vma; \
dmem_end = (max(data_vma+data_sz, bss_vma+bss_sz) - 1) if dmem_used > 0 else dmem_orig; \
lines = [ \
  "=== REPORTE DE MEMORIA RV32I ===", \
  f"Archivo ELF : $(ELF)", \
  "", \
  "[1. MEMORIA DECLARADA EN LINKER.LD]", \
  f"  IMEM: origen=0x{imem_orig:08X} | tamano={imem_len} bytes ({imem_len/1024:.2f} KB) | rango=0x{imem_orig:08X}..0x{imem_orig+imem_len-1:08X}", \
  f"  DMEM: origen=0x{dmem_orig:08X} | tamano={dmem_len} bytes ({dmem_len/1024:.2f} KB) | rango=0x{dmem_orig:08X}..0x{dmem_orig+dmem_len-1:08X}", \
  (f"  _stack_top: 0x{stack_top:08X}" if stack_top is not None else "  _stack_top: no definido"), \
  "", \
  "[2. USO REAL Y DIRECCIONES]", \
  f"  .text (IMEM): {text_sz} bytes | libre={imem_len - text_sz} bytes | dir=0x{text_vma:08X}..0x{imem_end:08X}", \
  f"  .data (DMEM): {data_sz} bytes | dir=0x{data_vma:08X}..0x{(data_vma+data_sz-1 if data_sz else data_vma):08X}", \
  f"  .bss  (DMEM): {bss_sz} bytes | dir=0x{bss_vma:08X}..0x{(bss_vma+bss_sz-1 if bss_sz else bss_vma):08X}", \
  f"  Total estatico DMEM (.data+.bss): {dmem_used} bytes | libre estatico={dmem_len - dmem_used} bytes | dir=0x{dmem_orig:08X}..0x{dmem_end:08X}", \
  "  Nota: el stack crece hacia abajo desde _stack_top; revisa en suma.S el mayor ajuste de sp (addi sp,sp,-N).", \
  "", \
  "[3. VERIFICACION DE CAPACIDAD]", \
  ("  [OK] .text cabe en IMEM." if text_sz <= imem_len else f"  [ERROR] .text excede IMEM por {text_sz - imem_len} bytes!"), \
  ("  [OK] Datos estaticos (.data+.bss) caben en DMEM." if dmem_used <= dmem_len else f"  [ERROR] Datos estaticos exceden DMEM por {dmem_used - dmem_len} bytes!") \
]; \
open("$(REPORT)", "w").write("\n".join(lines) + "\n") \
'
	@echo "Reporte generado en $(REPORT)"

$(BIN): $(ELF)
	$(OBJCOPY) -O binary -j .text $< $@

mem: $(MEM)

# 1 byte (little-endian) por linea para $readmemh en Vivado
$(MEM): $(BIN)
	$(PYTHON) -c 'data = open("$<", "rb").read(); print("\n".join(f"{b:02X}" for b in data))' > $@

clean:
	rm -f $(OBJS) $(ELF) $(ASM_OUT) $(BIN) $(MEM) $(REPORT)

help:
	@echo "Objetivos disponibles:"
	@echo "  make        -> genera suma.S y test.mem"
	@echo "  make asm    -> genera y actualiza solo suma.S para revisar instrucciones"
	@echo "  make mem    -> genera suma.bin y test.mem"
	@echo "  make clean  -> borra archivos generados"