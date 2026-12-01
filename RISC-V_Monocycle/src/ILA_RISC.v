`timescale 1ns / 1ps

module ILA_RISC (
    input  wire clk,
    input  wire reset
);

    wire [31:0] ALUResult;
    wire [6:0]  op;

    RISC_V_Mono_2 RISC (
        .clk(clk),
        .reset(reset),
        .ALUResult(ALUResult),
        .op(op)
    );

    ila_0 u_ila (
        .clk(clk),
        .probe0(ALUResult), // Ancho 32 bits en la configuración del IP
        .probe1(op)         // Ancho 7 bits en la configuración del IP
    );

endmodule