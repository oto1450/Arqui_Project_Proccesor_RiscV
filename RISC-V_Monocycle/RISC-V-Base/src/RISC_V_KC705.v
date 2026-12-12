`timescale 1ns / 1ps

module RISC_V(
    input  wire        clk_p,       // 200 MHz diferencial (SYSCLK_P)
    input  wire        clk_n,       // 200 MHz diferencial (SYSCLK_N)
    input  wire        reset,       // CPU_RESET, activo alto
    output wire [31:0] ALUResult,
    output wire [6:0]  op
);

    // ---------------------------------------------------------
    // Reloj: diferencial -> single-ended -> red de reloj global
    // ---------------------------------------------------------
    wire clk_ibuf;
    wire clk;

    IBUFDS #(
        .DIFF_TERM("TRUE"),
        .IOSTANDARD("LVDS")
    ) u_ibufds_clk (
        .I  (clk_p),
        .IB (clk_n),
        .O  (clk_ibuf)
    );

    BUFG u_bufg_clk (
        .I (clk_ibuf),
        .O (clk)
    );

    // ---------------------------------------------------------
    // Sincronizador de reset: asserción asíncrona, liberación síncrona
    // ---------------------------------------------------------
    reg [1:0] rst_sync;

    always @(posedge clk or posedge reset) begin
        if (reset) rst_sync <= 2'b11;
        else       rst_sync <= {rst_sync[0], 1'b0};
    end

    wire rst = rst_sync[1];

    // ---------------------------------------------------------
    // Señales internas
    // ---------------------------------------------------------
    wire        PCSrc;
    wire [1:0]  ResultSrc;
    wire        MemWrite;
    wire        ALUSrcA;
    wire        ALUSrcB;
    wire [2:0]  ImmSrc;
    wire        RegWrite;
    wire [3:0]  ALUControl;
    wire [1:0]  LoadSize;
    wire        LoadUnsigned;
    wire [1:0]  SaveSize;
    wire [31:0] Inst;
    wire        Zero;

    assign op = Inst[6:0];

    wire [2:0] funct3 = Inst[14:12];
    wire [6:0] funct7 = Inst[31:25];

    Control_Unit control_unit_inst (
        .Zero(Zero),
        .op(op),
        .funct3(funct3),
        .funct7(funct7),
        
        .PCSrc(PCSrc),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .ALUSrcA(ALUSrcA),
        .ALUSrcB(ALUSrcB),
        .ImmSrc(ImmSrc),
        .RegWrite(RegWrite),
        .ALUControl(ALUControl),
        .LoadSize(LoadSize),
        .LoadUnsigned(LoadUnsigned),
        .SaveSize(SaveSize)
    );

    Datapath datapath_inst (
        .clk(clk),
        .reset(rst),
        .PCSrc(PCSrc),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .ALUControl(ALUControl),
        .ALUSrcA(ALUSrcA),
        .ALUSrcB(ALUSrcB),
        .ImmSrc(ImmSrc),
        .RegWrite(RegWrite),
        .LoadSize(LoadSize),
        .LoadUnsigned(LoadUnsigned),
        .SaveSize(SaveSize),
        
        .Inst(Inst),
        .Zero(Zero),
        .ALUResult(ALUResult)
    );

endmodule