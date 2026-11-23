`timescale 1ns / 1ps

//(* KEEP_HIERARCHY = "yes" *)
module Control_Unit(
    input Zero,
    input [6:0] op,
    input [2:0] funct3,
    input [6:0] funct7,
    output PCSrc,
    output [1:0] ResultSrc,
    output MemWrite,
    output ALUSrc,
    output [1:0] ImmSrc,
    output RegWrite,
    output [3:0] ALUControl,
    output [1:0] LoadSize,
    output LoadUnsigned,
    output [1:0] SaveSize
);
    
    // Señales internas para conectar la salida del MainDecoder
    wire Branch;
    wire [1:0] ALUOp;

    // Instanciación completa del MainDecoder
    MainDecoder Main (
        .op(op),
        .funct3(funct3),
        .funct7(funct7),
        .RegWrite(RegWrite),
        .ImmSrc(ImmSrc),
        .ALUSrc(ALUSrc),
        .MemWrite(MemWrite),
        .ResultSrc(ResultSrc),
        .ALUOp(ALUOp),
        .Branch(Branch),
        .Jump(Jump),
        .LoadSize(LoadSize),
        .LoadUnsigned(LoadUnsigned),
        .SaveSize(SaveSize)
    );

    // Lógica para el control del PCSrc
    assign PCSrc = (Branch & Zero) | Jump;

    ALU_Decoder ALU_Dec (
        .op5(op[5]),
        .ALUOp(ALUOp),
        .funct3(funct3),
        .funct7(funct7),
        .ALUControl(ALUControl)
    );

endmodule
