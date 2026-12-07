/* ============================================================================
 * startup.S - Arranque minimo bare-metal para RV32I
 * Se ejecuta en cuanto el PC arranca en 0x00000000 (reset / inicio de simulacion).
 * ============================================================================ */

.section .text.init
.globl _start

_start:
    /* 1. Inicializar Stack Pointer (sp = x2) con la direccion constante de
     *    _stack_top definida en linker.ld (0x10002000 con DMEM de 8K).
     *    Usar lui + addi evita que el ensamblador emita un 'lw' sobre DMEM. */
    lui  sp, %hi(_stack_top)
    addi sp, sp, %lo(_stack_top)

    /* 2. Saltar a main() guardando direccion de retorno en ra (x1). */
    jal  ra, main

    /* 3. Bucle seguro si main() llega a retornar. */
1:
    j    1b