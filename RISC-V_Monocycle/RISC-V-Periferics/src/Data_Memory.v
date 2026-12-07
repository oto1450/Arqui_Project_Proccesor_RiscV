`timescale 1ns / 1ps

module Data_Memory (
    input         clk,
    input         reset,
    input  [31:0] A,        // Dirección de byte (viene de la ALU)
    input  [31:0] WD,       // Dato ya alineado (viene de SaveUnit.DataOut)
    input  [3:0]  ByteMask, // Máscara de bytes (viene de SaveUnit.ByteMask)
    input         WE,       // Write Enable general (MemWrite)
    input         sw0,      // Entrada física switch 0
    input         sw1,      // Entrada física switch 1

    output        Led0,     // Salida física LED 0
    output        Led1,     // Salida física LED 1
    output        stall,    // Señal de pausa hacia el pipeline/control
    output [31:0] RD        // Palabra de 32 bits leída
);

    // Señales internas de control y datos
    wire        WEM;
    wire        WE_LED;
    wire [1:0]  RdSel;
    wire [31:0] Data;
    wire [31:0] DSwitches;

    // Sin latencia variable de espera en esta etapa
    assign stall = 1'b0;

    Address_Decoder AD (
        .Address  (A),
        .MemWrite (WE),
        .WEM      (WEM),
        .WE_LED   (WE_LED),
        .RdSel    (RdSel)
    );

    Memory #(.DIR(10)) Datos (
        .clk      (clk),
        .A        (A),
        .WD       (WD),
        .ByteMask (ByteMask),
        .WE       (WEM),
        .RD       (Data)
    );

    Switches Switch (
        .clk          (clk),
        .reset        (reset),
        .sw0          (sw0),
        .sw1          (sw1),
        .read_data_sw (DSwitches)
    );

    Led led (
        .clk    (clk),
        .reset  (reset),
        .WE     (WE_LED),
        .Datos  (WD),
        .Led0   (Led0),
        .Led1   (Led1)
    );

    // sel es de 2 bits: 2'b00 -> 32'b0, 2'b01 -> Data (RAM), 2'b10 -> DSwitches
    MUX4_32 SELD (
        .A   (32'b0),
        .B   (Data),
        .C   (DSwitches),
        .D   (32'b0),
        .sel (RdSel),
        .Y   (RD)
    );

endmodule