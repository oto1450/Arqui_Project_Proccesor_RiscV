`timescale 1ns / 1ps

module Address_Decoder (
    input  wire [31:0] Address,
    input  wire        MemWrite,
    output reg         WEM,      // Escritura en memoria de datos (0x1000_0000 - 0x1FFF_FFFF)
    output reg         WE_LED,   // Escritura en registro de LEDs (0x2000_0001)
    output reg  [1:0]  RdSel     // 2'b00: cero, 2'b01: RAM, 2'b10: Switches, 2'b11: cero
);

    initial begin
        WEM    = 1'b0;
        WE_LED = 1'b0;
        RdSel  = 2'b00;
    end

    always @(*) begin
        // Valores por defecto: evita latches y bloquea escrituras accidentales
        WEM    = 1'b0;
        WE_LED = 1'b0;
        RdSel  = 2'b00;

        case (Address[31:28])
            4'b0000: begin
                // 0x0000_0000 - 0x0FFF_FFFF: Instrucciones (memoria aislada)
                WEM    = 1'b0;
                WE_LED = 1'b0;
                RdSel  = 2'b00;
            end

            4'b0001: begin
                // 0x1000_0000 - 0x1FFF_FFFF: Memoria de datos
                WEM    = MemWrite;
                WE_LED = 1'b0;
                RdSel  = 2'b01;
            end

            4'b0010: begin
                case (Address[27:2])
                    26'd0: RdSel = 2'b10;                 // 0x2000_0000 Switches (R)
                    26'd1: begin                          // 0x2000_0004 LEDs (W)
                        WE_LED = MemWrite;
                        RdSel  = 2'b11;
                    end
                    default: ;
                endcase
            end

            default: begin
                WEM    = 1'b0;
                WE_LED = 1'b0;
                RdSel  = 2'b00;
            end
        endcase
    end

endmodule