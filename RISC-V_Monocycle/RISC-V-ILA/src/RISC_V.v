`timescale 1ns / 1ps

module RISC_V(
    input clk,
    input reset,
    
    output [31:0] ALUResult,
    output [31:0] Inst,
    output [31:0] PC
);

    wire PCSrc;
    wire [1:0] ResultSrc;
    wire MemWrite;
    wire ALUSrcA;
    wire ALUSrcB;
    wire [2:0] ImmSrc;
    wire RegWrite;
    wire [3:0] ALUControl;
    wire [1:0] LoadSize;
    wire LoadUnsigned;
    wire [1:0] SaveSize;
    // wire [31:0] Inst;
    wire [6:0] op;

    wire Zero;             // Bandera Zero de la ALU

    // Conectamos los cables internos a las salidas del top
    assign op       = Inst[6:0];
    
    wire [2:0] funct3 = Inst[14:12];
    wire [6:0] funct7 = Inst[31:25];

    Control_Unit control_unit_inst (
        .Zero(Zero),
        .op(op),
        .funct3(funct3),
        .funct7(funct7),
        
        .PCSrc(PCSrc),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .ALUSrcA(ALUSrcA),
        .ALUSrcB(ALUSrcB),
        .ImmSrc(ImmSrc),
        .RegWrite(RegWrite),
        .ALUControl(ALUControl),
        .LoadSize(LoadSize),
        .LoadUnsigned(LoadUnsigned),
        .SaveSize(SaveSize)
    );

    Datapath datapath_inst (
        .clk(clk),
        .reset(reset),
        .PCSrc(PCSrc),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .ALUControl(ALUControl),
        .ALUSrcA(ALUSrcA),
        .ALUSrcB(ALUSrcB),
        .ImmSrc(ImmSrc),
        .RegWrite(RegWrite),
        .LoadSize(LoadSize),
        .LoadUnsigned(LoadUnsigned),
        .SaveSize(SaveSize),
        
        .Inst(Inst),
        .Zero(Zero),
        .ALUResult(ALUResult),
        .PC(PC)
    );

endmodule
