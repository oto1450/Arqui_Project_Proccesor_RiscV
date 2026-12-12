`timescale 1ns / 1ps

module RISC_V_tb;

    // ==========================================================
    // Reloj de la placa: 200 MHz diferencial (periodo 10 ns)
    // ==========================================================
    reg  sysclk_p = 1'b0;
    wire sysclk_n = ~sysclk_p;
    always #5 sysclk_p = ~sysclk_p;

    // ==========================================================
    // Botón de reset (activo alto)
    // ==========================================================
    reg reset = 1'b1;

    // ==========================================================
    // DUT
    // ==========================================================
    wire [31:0] ALUResult;
    wire [31:0]  Inst;
    wire [31:0]  PC;

    RISC_V uut (
        .clk_p     (sysclk_p),
        .clk_n     (sysclk_n),
        .reset     (reset),
        .ALUResult (ALUResult),
        .Inst      (Inst),
        .PC        (PC)
    );

    // Señales internas para observar en simulación
    wire cpu_clk = uut.clk;
    wire rst_int = uut.rst;

    // ==========================================================
    // Secuencia de arranque
    // ==========================================================
    initial begin
        $dumpfile("RISC_V_tb.vcd");
        $dumpvars(0, RISC_V_tb);

        // Cargar el programa antes de soltar reset.
        // Ajusta la ruta a la memoria de instrucciones real de tu Datapath:
        // $readmemh("program.hex", uut.datapath_inst.<instancia_imem>.mem);

        // 1) Reset con reloj presente
        reset = 1'b1;
        repeat (20) @(posedge sysclk_p);

        // 2) Soltar el botón en un flanco de bajada
        @(negedge sysclk_p);
        reset = 1'b0;

        // 3) Dejar que el sincronizador libere el núcleo
        repeat (10) @(posedge cpu_clk);
        $display("[%0t ns] Núcleo en ejecución", $time);

        // 4) Ejecutar el programa (43 instrucciones, monociclo)
        repeat (300) @(posedge cpu_clk);

        $display("--- Fin de simulacion en %0t ns ---", $time);
        $finish;
    end

    // ==========================================================
    // Monitor: muestrea en flanco de bajada para leer valores
    // estables del ciclo (evita carreras con el flanco de subida)
    // ==========================================================
    always @(negedge cpu_clk) begin
        if (!rst_int)
            $display("%8t ns | op=0x%02h | ALUResult=0x%08h",
                     $time, PC, Inst, ALUResult);
    end

    // ==========================================================
    // Watchdog
    // ==========================================================
    initial begin
        #350;   // 200 us
        $display("TIMEOUT: la simulacion no termino a tiempo");
        $finish;
    end

endmodule

