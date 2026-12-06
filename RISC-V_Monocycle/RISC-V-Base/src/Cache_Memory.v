`timescale 1ns / 1ps

module Cache_Memory(
    input clk,
    input reset,
    input [31:0] Addr,
    input [31:0] WD,
    input MW,
    input MR,
    output reg [31:0] RD, 
    output stall
    );
    
wire [23:0] tag        = Addr[31:8];
wire [3:0]  index      = Addr[7:4];
wire [1:0]  word_sel   = Addr[3:2]; // 0, 1, 2 o 3 (palabra dentro de la linea de 16 B)
wire [1:0]  byte_sel   = Addr[1:0]; // byte dentro de la palabra de 32 bits
    
    
endmodule
