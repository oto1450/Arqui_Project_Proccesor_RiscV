`timescale 1ns / 1ps

module ILA_TB;

    reg sysclk_p = 1'b0;
    reg sysclk_n = 1'b1;
    reg reset    = 1'b1;

    Wrapper_ILA uut (
        .sysclk_p(sysclk_p),
        .sysclk_n(sysclk_n),
        .reset   (reset)
    );

    // Reloj diferencial
    always #7.5 begin
        sysclk_p = ~sysclk_p;
        sysclk_n = ~sysclk_n;
    end

    initial begin
        $dumpfile("ILA_TB.vcd");
        $dumpvars(0, ILA_TB);

        reset = 1'b1;
        #20;              // reset durante 20 ns
        reset = 1'b0;

        #600;             // dejar ejecutar el programa
        $finish;
    end

endmodule