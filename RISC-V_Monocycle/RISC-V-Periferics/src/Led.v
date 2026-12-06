`timescale 1ns / 1ps

module Led (
    input  wire        clk,
    input  wire        reset,
    input  wire        WE,      // Conectado a WE_LED desde Address_Decoder
    input  wire [31:0] Datos,   // Conectado a WD (dato a escribir en LEDs)
    output wire        Led0,
    output wire        Led1
);

    reg [1:0] led_reg;

    always @(posedge clk) begin
        if (reset) begin
            led_reg <= 2'b00;
        end else if (WE) begin
            led_reg <= Datos[1:0];
        end
    end

    assign Led0 = led_reg[0];
    assign Led1 = led_reg[1];

endmodule
