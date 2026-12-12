`timescale 1ns / 1ps

module Wrapper_ILA(
    input  wire SYSCLK_P,     // 200 MHz diferencial (KC705, AD12)
    input  wire SYSCLK_N,     // 200 MHz diferencial (KC705, AD11)
    input  wire CPU_RESET     // Botón central SW5 (GPIO_SW_C), activo alto
);

    wire clk_core;
    wire locked;

    clk_wiz_0 clkwiz (
        .clk_in1_p (SYSCLK_P),
        .clk_in1_n (SYSCLK_N),
        .reset     (CPU_RESET),
        .clk_out1  (clk_core),
        .locked    (locked)
    );

    // ---------------------------------------------------------
    // Señales de depuración con nombre propio
    // keep evita que Vivado las renombre o elimine
    // ---------------------------------------------------------
    (* mark_debug = "true", keep = "true" *) wire        reset_dbg  = CPU_RESET;

    wire rst_core = CPU_RESET | ~locked;

    (* mark_debug = "true", keep = "true" *) wire [31:0] ALUResult;
    (* mark_debug = "true", keep = "true" *) wire [31:0] Inst;
    (* mark_debug = "true", keep = "true" *) wire [31:0] PC;

    RISC_V_KC705_ILA RISC (
        .clk       (clk_core),
        .reset     (rst_core),
        .ALUResult (ALUResult),
        .Inst      (Inst),
        .PC        (PC)
    );

    // La ILA usa el mismo reloj que el núcleo
    ila_0 ILA (
        .clk    (clk_core),
        .probe0 (ALUResult),
        .probe1 (Inst),
        .probe2 (PC),
        .probe3 (reset_dbg)   // en lugar de CPU_RESET, usa el wire con nombre propio
    );

endmodule
