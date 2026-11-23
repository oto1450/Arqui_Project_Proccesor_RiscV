`timescale 1ns / 1ps

module Data_Memory #(
    parameter DIR = 12 // Tamaño en bytes (2^DIR bytes)
)(
    input         clk,
    input  [31:0] A,        // Dirección de byte (viene de la ALU)
    input  [31:0] WD,       // Dato ya alineado (viene de SaveUnit.DataOut)
    input  [3:0]  ByteMask, // Máscara de bytes (viene de SaveUnit.ByteMask)
    input         WE,       // Write Enable general (MemWrite)
    output [31:0] RD        // Palabra de 32 bits completa leída de memoria
);

    reg [7:0] d_mem [0:(1<<DIR)-1];

    integer i;
    initial begin
        for (i = 0; i < (1<<DIR); i = i + 1) begin
            d_mem[i] = 8'd0;
        end
    end

    wire [31:0] aligned_addr = {A[31:2], 2'b00};

    // Escritura sincronizada controlada por WE y ByteMask (Little Endian)
    always @(posedge clk) begin
        if (WE) begin
            if (ByteMask[0]) d_mem[aligned_addr + 32'd0] <= WD[7:0];
            if (ByteMask[1]) d_mem[aligned_addr + 32'd1] <= WD[15:8];
            if (ByteMask[2]) d_mem[aligned_addr + 32'd2] <= WD[23:16];
            if (ByteMask[3]) d_mem[aligned_addr + 32'd3] <= WD[31:24];
        end
    end

    // Lectura combinacional de palabra de 32 bits (Little Endian)
    assign RD = {
        d_mem[aligned_addr + 32'd3],
        d_mem[aligned_addr + 32'd2],
        d_mem[aligned_addr + 32'd1],
        d_mem[aligned_addr + 32'd0]
    };

endmodule