`timescale 1ns / 1ps

module Datapath(
    input clk,
    input reset,
    input PCSrc,
    input [1:0] ResultSrc,
    input MemWrite,
    input [3:0] ALUControl,
    input ALUSrcA,
    input ALUSrcB,
    input [2:0] ImmSrc,
    input RegWrite,
    input [1:0] LoadSize,
    input LoadUnsigned,
    input [1:0] SaveSize,
    input sw0,
    input sw1,
    
    output [31:0] Inst,
    output Zero,
    output [31:0] ALUResult,
    output Led0,
    output Led1
);

// Declaracion de cables internos
wire [31:0] ImmExt;
wire [31:0] SrcB;
wire [31:0] Result;
wire [31:0] ReadData;
wire [31:0] LoadData;
wire [31:0] PCPlus4;
wire [31:0] PCTarget;
wire [31:0] PCNext;
wire [31:0] RD1;
wire [31:0] RD2;
wire [31:0] PC;
wire [31:0] WD;
wire [31:0] SrcA;

wire [3:0]  ByteMask;

// Memoria de instrucciones
Inst_Memory #(.N(8)) InsMem (
    .dir(PC),
    .data_out(Inst)
);

// Banco de registros
Register_File RegFile (
    .clk(clk),
    .WD3(Result),
    .A1(Inst[19:15]),
    .A2(Inst[24:20]),
    .A3(Inst[11:7]),
    .WE3(RegWrite),
    .RD1(RD1),
    .RD2(RD2)
);

// Generador de inmediatos
Extend Extend (
    .A(Inst[31:7]),
    .sel(ImmSrc),
    .Imm(ImmExt)
);

// Multiplexor de entrada A o RD1 ALU
MUX32 MUXALUA (
    .A(RD1),
    .B(PC),
    .sel(ALUSrcA),
    .C(SrcA)
);

// Multiplexor de entrada B o RD2 ALU
MUX32 MUXALUB (
    .A(RD2),
    .B(ImmExt),
    .sel(ALUSrcB),
    .C(SrcB)
);

// ALU
ALU ALU (
    .A(SrcA),
    .B(SrcB),
    .ALUcontrol(ALUControl),
    .C(ALUResult),
    .Zero(Zero)
);

SaveUnit SU (
    .DataIn   (RD2),
    .Address  (ALUResult[1:0]),
    .SaveSize (SaveSize),
    .DataOut  (WD),
    .ByteMask (ByteMask)
);

Data_Memory Data (
    .clk      (clk),
    .reset    (reset),
    .A        (ALUResult),
    .WD       (WD),
    .ByteMask (ByteMask),
    .WE       (MemWrite),
    .sw0      (sw0),
    .sw1      (sw1),
    .Led0     (Led0),
    .Led1     (Led1),
    .RD       (ReadData)
);

// Unidad de carga
LoadUnit LU (
    .RD(ReadData),
    .Address(ALUResult[1:0]),
    .LoadSize(LoadSize),
    .LoadUnsigned(LoadUnsigned),
    .LoadData(LoadData)
);

// Multiplexor de Write Back
MUX4_32 MUXResul (
    .A(ALUResult),
    .B(LoadData),
    .C(PCPlus4),
    .D(32'b0),
    .sel(ResultSrc),
    .Y(Result)
);

// Seleccion de siguiente PC
MUX32 MUXPC (
    .A(PCPlus4),
    .B(PCTarget),
    .sel(PCSrc),
    .C(PCNext)
);

// Registro PC
FFD32 PCP (
    .clk(clk),
    .reset(reset),
    .D(PCNext),
    .Q(PC)
);

// Sumadores
SUM4 PC4 (
    .A(PC),
    .B(PCPlus4)
);

SUMA Salto (
    .A(PC),
    .B(ImmExt),
    .C(PCTarget)
);

endmodule