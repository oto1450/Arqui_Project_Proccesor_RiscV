`timescale 1ns / 1ps

// Comenta o elimina la siguiente línea para simulaciones Post-Synthesis / Post-Implementation
`define DEBUG_PRE_SYNTH

module RISC_V_Mono_2_tb;

    reg clk;
    reg reset;
    reg sw0;
    reg sw1;

    wire Led0;
    wire Led1;

`ifdef DEBUG_PRE_SYNTH
    wire [31:0] dbg_PC         = uut.datapath_inst.PC;
    wire [31:0] dbg_Inst       = uut.Inst;
    wire [31:0] dbg_ALUResult  = uut.ALUResult;
    wire [31:0] dbg_ALUControl = uut.ALUControl;
`endif

    RISC_V_Mono_2 uut (
        .clk   (clk),
        .reset (reset),
        .sw0   (sw0),
        .sw1   (sw1),
        .Led0  (Led0),
        .Led1  (Led1)
    );

    // Reloj de 12 ns (periodo de 12 ns; cambia a #5 para 10 ns)
    initial begin
        clk = 1'b0;
        forever #6 clk = ~clk;
    end

    // Estímulos de reset y switches
    initial begin
        reset = 1'b1;
        sw0   = 1'b0;
        sw1   = 1'b0;

        #24;
        reset = 1'b0;

        #420;
        sw0 = 1'b1;
        sw1 = 1'b0;

        #60;
        sw0 = 1'b0;
        sw1 = 1'b1;

        #60;
        sw0 = 1'b1;
        sw1 = 1'b1;

        #60;
        sw0 = 1'b0;
        sw1 = 1'b0;

        #60;
        $display("--- Fin de simulacion en %0t ns ---", $time);
        $finish;
    end

    // Monitor condicional según el modo de simulación
    initial begin
`ifdef DEBUG_PRE_SYNTH
        $display("Time(ns) | rst |   PC     | ALUResult | ALUctl | sw1 sw0 | Led1 Led0");
        $monitor("%8t |  %b  | %h | %h  |  %b  |   %b   %b |   %b    %b",
                 $time, reset, dbg_PC, dbg_ALUResult, dbg_ALUControl, sw1, sw0, Led1, Led0);
`else
        $display("Time(ns) | rst | sw1 sw0 | Led1 Led0");
        $monitor("%8t |  %b  |   %b   %b |   %b    %b",
                 $time, reset, sw1, sw0, Led1, Led0);
`endif
    end

endmodule