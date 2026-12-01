`timescale 1ns / 1ps

module RISC_V_Mono_2_tb;

    reg clk;
    reg reset;

    wire [31:0] ALUResult;
    wire [6:0]  op;

    // Instancia del diseño bajo prueba (top)
    RISC_V_Mono_2 uut (
        .clk       (clk),
        .reset     (reset),
        .ALUResult (ALUResult),
        .op        (op)
    );

    // Reloj de 100 MHz (periodo de 10 ns: posedge en 5, 15, 25, ...)
    initial begin
        clk = 1'b0;
        forever #6 clk = ~clk;
    end

    // Estímulos con margen respecto a los flancos de reloj
    initial begin
        reset = 1'b1;

        // Mantener reset activo un poco más de 2 ciclos y soltar lejos del posedge (en 22 ns)
        #24;
        reset = 1'b0;

        // Tiempo suficiente para recorrer el programa de prueba (ajusta según tu clock)
        #500;

        $display("--- Fin de simulacion en %0t ns ---", $time);
        $finish;
    end

    // Monitor usando únicamente los puertos visibles del top
    initial begin
        $display("Time(ns) | rst | op      | ALUResult");
        $monitor("%8t |  %b  | %7b | %h", $time, reset, op, ALUResult);
    end

endmodule

