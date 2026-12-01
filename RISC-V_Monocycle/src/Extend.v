`timescale 1ns / 1ps

module Extend(
    input  wire [24:0] A,      // inst[31:7]
    input  wire [2:0]  sel,    // 000:I, 001:S, 010:B, 011:J, 100:U
    output reg  [31:0] Imm
);

initial begin
    Imm = 32'b0;
end

always @(*) begin
    Imm = 32'b0; // Valor por defecto seguro
    case (sel)
        3'b000:  Imm = {{20{A[24]}}, A[24:13]};                     // Tipo I (addi, lw, lb, etc.)
        3'b001:  Imm = {{20{A[24]}}, A[24:18], A[4:0]};               // Tipo S (sw, sb, sh)
        3'b010:  Imm = {{20{A[24]}}, A[0], A[23:18], A[4:1], 1'b0};   // Tipo B (beq, bne, bge)
        3'b011:  Imm = {{12{A[24]}}, A[12:5], A[13], A[23:14], 1'b0}; // Tipo J (jal)
        3'b100:  Imm = {A[24:5], 12'b0};                              // Tipo U (lui): inst[31:12] << 12
        default: Imm = 32'b0;
    endcase
end

endmodule