`timescale 1ns / 1ps

module Extend(
    input [24:0] A,
    input [1:0] sel,
    output reg [31:0] Imm
);

initial begin
Imm = 32'b0;
end
    
    always @(*) begin
        case (sel)
            2'b00:   Imm = {{20{A[24]}}, A[24:13]};                          // Tipo I (addi, lw, lb, etc.)
            2'b01:   Imm = {{20{A[24]}}, A[24:18], A[4:0]};                    // Tipo S (sw, sb, sh)
            2'b10:   Imm = {{20{A[24]}}, A[0], A[23:18], A[4:1], 1'b0};        // Tipo B (beq, bne, bge)
            2'b11:   Imm = {{12{A[24]}}, A[12:5], A[13], A[23:14], 1'b0};      // Tipo J (jal)
            default: Imm = 32'b0;                                            // Seguridad
        endcase
    end

endmodule