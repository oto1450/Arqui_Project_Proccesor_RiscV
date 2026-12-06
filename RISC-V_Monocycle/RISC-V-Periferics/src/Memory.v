`timescale 1ns / 1ps

module Memory #(
    parameter DIR = 4 // Tamaño en bytes = 2^DIR (DIR = 4 -> 16 bytes: 0..15)
)(
    input         clk,
    input  [31:0] A,        // Dirección de byte (viene de la ALU)
    input  [31:0] WD,       // Dato ya alineado (viene de SaveUnit.DataOut)
    input  [3:0]  ByteMask, // Máscara de bytes (viene de SaveUnit.ByteMask)
    input         WE,       // Write Enable general (MemWrite)
    output [31:0] RD        // Palabra de 32 bits completa leída de memoria
);

    localparam integer MEM_BYTES = (1 << DIR);

    reg [7:0] d_mem [0:MEM_BYTES-1];

    integer i;
    initial begin
        for (i = 0; i < MEM_BYTES; i = i + 1) begin
            d_mem[i] = 8'd0;
        end
    end

    // Toma solo los bits bajos dentro de MEM_BYTES y alinea a palabra de 4 bytes
    wire [DIR-1:0] word_base = (DIR >= 2) ? {A[DIR-1:2], 2'b00} : {DIR{1'b0}};

    // Escritura sincronizada controlada por WE y ByteMask (Little Endian)
    always @(posedge clk) begin
        if (WE) begin
            if (ByteMask[0]) d_mem[word_base + {{(DIR-1){1'b0}}, 1'b0}] <= WD[7:0];
            if (ByteMask[1]) d_mem[word_base + {{(DIR-2){1'b0}}, 2'd1}] <= WD[15:8];
            if (ByteMask[2]) d_mem[word_base + {{(DIR-2){1'b0}}, 2'd2}] <= WD[23:16];
            if (ByteMask[3]) d_mem[word_base + {{(DIR-2){1'b0}}, 2'd3}] <= WD[31:24];
        end
    end

    // Lectura combinacional de palabra de 32 bits (Little Endian)
    assign RD = {
        d_mem[word_base + {{(DIR-2){1'b0}}, 2'd3}],
        d_mem[word_base + {{(DIR-2){1'b0}}, 2'd2}],
        d_mem[word_base + {{(DIR-2){1'b0}}, 2'd1}],
        d_mem[word_base + {{(DIR-1){1'b0}}, 1'b0}]
    };

endmodule