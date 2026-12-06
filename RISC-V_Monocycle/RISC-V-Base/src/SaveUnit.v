`timescale 1ns / 1ps

module SaveUnit(
    input [31:0] DataIn,       // El dato que viene del registro (WD)
    input [1:0]  Address,      // Los 2 bits menos significativos de la dirección (A[1:0])
    input [1:0]  SaveSize,     // 2'b00: Byte (sb), 2'b01: Halfword (sh), 2'b10: Word (sw)
    output reg [31:0] DataOut, // El dato ya desplazado para alinearse a la memoria
    output reg [3:0]  ByteMask // Qué bytes específicos de los 4 se van a escribir
);

initial begin
DataOut = 32'b0;
ByteMask = 4'b0;
end

always @(*) begin
    // Valores por defecto
    DataOut  = 32'b0;
    ByteMask = 4'b0000;

    case (SaveSize)
        2'b00: begin // SB (Store Byte)
            case (Address)
                2'b00: begin DataOut = {24'b0, DataIn[7:0]};              ByteMask = 4'b0001; end
                2'b01: begin DataOut = {16'b0, DataIn[7:0], 8'b0};        ByteMask = 4'b0010; end
                2'b10: begin DataOut = {8'b0, DataIn[7:0], 16'b0};        ByteMask = 4'b0100; end
                2'b11: begin DataOut = {DataIn[7:0], 24'b0};              ByteMask = 4'b1000; end
            endcase
        end

        2'b01: begin // SH (Store Halfword)
            case (Address[1])
                1'b0:  begin DataOut = {16'b0, DataIn[15:0]};             ByteMask = 4'b0011; end
                1'b1:  begin DataOut = {DataIn[15:0], 16'b0};             ByteMask = 4'b1100; end
            endcase
        end

        2'b10: begin // SW (Store Word)
            DataOut  = DataIn;
            ByteMask = 4'b1111; // Escribe los 4 bytes completos
        end

        default: begin
            DataOut  = 32'b0;
            ByteMask = 4'b0000;
        end
    endcase
end

endmodule
