`timescale 1ns / 1ps

module Switches (
    input  wire        clk,
    input  wire        reset,
    input  wire        sw0,
    input  wire        sw1,
    output wire [31:0] read_data_sw
);

    reg [1:0] sw_sync1, sw_sync2;

    always @(posedge clk) begin
        if (reset) begin
            sw_sync1 <= 2'b00;
            sw_sync2 <= 2'b00;
        end else begin
            sw_sync1 <= {sw1, sw0};
            sw_sync2 <= sw_sync1;
        end
    end

    assign read_data_sw = {30'b0, sw_sync2};

endmodule