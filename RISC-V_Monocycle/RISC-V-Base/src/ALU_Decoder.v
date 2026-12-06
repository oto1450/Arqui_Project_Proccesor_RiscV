`timescale 1ns / 1ps

module ALU_Decoder (
    input  wire       op5,        // Opcode bit 5 (1 for R-type/branch, 0 for I-type)
    input  wire [1:0] ALUOp,      // High-level operation class from MainDecoder
    input  wire [2:0] funct3,     // RV32I funct3 field
    input  wire [6:0] funct7,     // RV32I funct7 field
    output reg  [3:0] ALUControl  // 4-bit operation select for ALU
);

initial begin
ALUControl = 4'b0000;
end

// Combinational ALU control decoder (no latches; default covers all cases)
    always @(*) begin
        ALUControl = 4'b0000;

        casez ({ALUOp, funct3, op5, funct7})
            // Conditional branches (ALUOp = 2'b01)
            13'b01_000_1_???????: ALUControl = 4'b0000; // BEQ
            13'b01_101_1_???????: ALUControl = 4'b0001; // BGE
            13'b01_001_1_???????: ALUControl = 4'b0010; // BNE
            13'b01_100_1_???????: ALUControl = 4'b0011; // BLT
            13'b01_110_1_???????: ALUControl = 4'b0100; // BLTU
            13'b01_111_1_???????: ALUControl = 4'b0101; // BGEU 

            // I-type immediate ALU, shifts, and comparisons (ALUOp = 2'b10, op5 = 0)
            13'b10_000_0_???????: ALUControl = 4'b0000; // ADDI
            13'b10_010_0_???????: ALUControl = 4'b0101; // SLTI
            13'b10_011_0_???????: ALUControl = 4'b0110; // SLTIU
            13'b10_100_0_???????: ALUControl = 4'b0100; // XORI
            13'b10_110_0_???????: ALUControl = 4'b0011; // ORI
            13'b10_111_0_???????: ALUControl = 4'b0010; // ANDI
            13'b10_001_0_0000000: ALUControl = 4'b0111; // SLLI
            13'b10_101_0_0000000: ALUControl = 4'b1000; // SRLI
            13'b10_101_0_0100000: ALUControl = 4'b1001; // SRAI

            // R-type ALU, shifts, and comparisons (ALUOp = 2'b10, op5 = 1)
            13'b10_000_1_0000000: ALUControl = 4'b0000; // ADD
            13'b10_000_1_0100000: ALUControl = 4'b0001; // SUB
            13'b10_001_1_0000000: ALUControl = 4'b0111; // SLL
            13'b10_010_1_0000000: ALUControl = 4'b0101; // SLT
            13'b10_011_1_0000000: ALUControl = 4'b0110; // SLTU
            13'b10_100_1_0000000: ALUControl = 4'b0100; // XOR
            13'b10_101_1_0000000: ALUControl = 4'b1000; // SRL
            13'b10_101_1_0100000: ALUControl = 4'b1001; // SRA
            13'b10_110_1_0000000: ALUControl = 4'b0011; // OR
            13'b10_111_1_0000000: ALUControl = 4'b0010; // AND
            
            //U-type ALU, LUI and AUIPC
            13'b11_???_?_???????: ALUControl = 4'b1010; // LUI

            default:              ALUControl = 4'b0000; // Default to ADD/safe state
        endcase
    end

endmodule