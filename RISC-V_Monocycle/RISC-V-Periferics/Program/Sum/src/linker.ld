/* ============================================================================
 * linker.ld - Mapa de memoria para RV32I en FPGA / Vivado
 *
 * Configuracion actual:
 * - IMEM: 2^8 palabras de 32 bits = 1024 bytes (1K), desde 0x00000000.
 * - DMEM: 2^13 bytes = 8192 bytes (8K), desde 0x10000000 (0x10000000..0x10001FFF).
 *
 * Escalado futuro:
 * - Si cambias N en Inst_Memory (2^N palabras de 32 bits): ajusta LENGTH de IMEM
 *   a (2^N * 4) bytes (ej. N=10 -> 4K, N=11 -> 8K).
 * - Si cambias DIR en Memory (2^DIR bytes): ajusta LENGTH de DMEM a (2^DIR)
 *   bytes (ej. DIR=14 -> 16K, DIR=15 -> 32K). En una FPGA grande con mas BRAM/URAM,
 *   sube LENGTH aqui y actualiza el parametro correspondiente en RTL.
 * ============================================================================ */

ENTRY(_start)

MEMORY
{
    /* Memoria de instrucciones (IMEM): 1 KB desde 0x00000000 */
    IMEM (rx)  : ORIGIN = 0x00000000, LENGTH = 1K

    /* Memoria de datos (DMEM): 8 KB desde 0x10000000 */
    DMEM (rw)  : ORIGIN = 0x10000000, LENGTH = 8K
}

/* Tope de pila al final de DMEM, alineado a 16 bytes (0x10002000).
 * El stack crece hacia direcciones menores (0x10001FF0, 0x10001FE0, ...). */
_stack_top = ORIGIN(DMEM) + LENGTH(DMEM);
_stack_top = _stack_top - (_stack_top % 16);

SECTIONS
{
    .text : {
        . = ALIGN(4);
        *(.text.init)
        *(.text*)
        *(.rodata*)
        . = ALIGN(4);
    } > IMEM

    /* Reservado en DMEM para datos inicializados */
    .data : {
        . = ALIGN(4);
        *(.data*)
        . = ALIGN(4);
    } > DMEM

    /* Reservado en DMEM para datos sin inicializar / cero */
    .bss (NOLOAD) : {
        . = ALIGN(4);
        *(.bss*)
        *(COMMON)
        . = ALIGN(4);
    } > DMEM

    /DISCARD/ : {
        *(.comment*)
        *(.riscv.attributes*)
        *(.note*)
        *(.eh_frame*)
    }
}