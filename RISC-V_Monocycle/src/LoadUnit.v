
`timescale 1ns / 1ps

module LoadUnit(
    input [31:0] RD,
    input [1:0] Address,
    input [1:0] LoadSize,
    input LoadUnsigned,
    output reg [31:0] LoadData
);

initial begin
LoadData = 31'b0;
end

reg [7:0] ByteData;
reg [15:0] HalfData;

always @(*) begin

    // Seleccion del byte
    case (Address)
        2'b00: ByteData = RD[7:0];
        2'b01: ByteData = RD[15:8];
        2'b10: ByteData = RD[23:16];
        2'b11: ByteData = RD[31:24];
        default: ByteData = 8'b0;
    endcase

    // Seleccion del halfword
    case (Address[1])
        1'b0: HalfData = RD[15:0];
        1'b1: HalfData = RD[31:16];
        default: HalfData = 16'b0;
    endcase

    // Seleccion del tamaño y extension
    case (LoadSize)

        2'b00: begin // BYTE
            if (LoadUnsigned)
                LoadData = {24'b0, ByteData};
            else
                LoadData = {{24{ByteData[7]}}, ByteData};
        end

        2'b01: begin // HALFWORD
            if (LoadUnsigned)
                LoadData = {16'b0, HalfData};
            else
                LoadData = {{16{HalfData[15]}}, HalfData};
        end

        2'b10: begin // WORD
            LoadData = RD;
        end

        default: begin
            LoadData = 32'b0;
        end

    endcase

end

endmodule
