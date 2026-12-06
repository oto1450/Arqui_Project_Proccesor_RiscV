`timescale 1ns / 1ps

module ALU (
    input  wire [31:0] A,          // Operand A (RS1 or PC)
    input  wire [31:0] B,          // Operand B (RS2 or sign-extended immediate)
    input  wire [3:0]  ALUcontrol, // Operation select code from ALU_Decoder
    output reg  [31:0] C,          // Combinational 32-bit ALU result
    output reg         Zero        // Branch condition flag (1 when branch condition holds)
);

initial begin
C = 32'b0;
Zero = 1'b0;
end

    // Shared adder/subtractor path (subtracts when ALUcontrol == 4'b0001)
    wire [31:0] b_sub_mux;
    wire [31:0] add_sub_res;
    wire [4:0]  shamt;

    assign b_sub_mux   = (ALUcontrol == 4'b0001) ? ~B : B;
    assign add_sub_res = A + b_sub_mux + {{31{1'b0}}, (ALUcontrol == 4'b0001)};
    assign shamt       = B[4:0]; // RV32I shift amount uses lower 5 bits

    // Literal comparison signals
    wire signed_less_than         = ($signed(A) <  $signed(B)); // A < B (signed)
    wire unsigned_less_than       = (A < B);                   // A < B (unsigned)
    wire equal                    = (A == B);                  // A == B
    wire not_equal                = (A != B);                  // A != B
    wire greater_or_equal_signed   = ~signed_less_than;         // A >= B (signed)
    wire greater_or_equal_unsigned = ~unsigned_less_than;       // A >= B (unsigned)

    // Combinational logic for result C and branch condition Zero (no latches)
    always @(*) begin
        // Safe defaults
        C    = 32'h00000000;
        Zero = 1'b0;

        // ALU result multiplexer
        case (ALUcontrol)
            4'b0000: C = add_sub_res;               // ADD / ADDI
            4'b0001: C = add_sub_res;               // SUB
            4'b0010: C = A & B;                     // AND / ANDI
            4'b0011: C = A | B;                     // OR / ORI
            4'b0100: C = A ^ B;                     // XOR / XORI
            4'b0101: C = {31'b0, signed_less_than};   // SLT / SLTI
            4'b0110: C = {31'b0, unsigned_less_than}; // SLTU / SLTIU
            4'b0111: C = A << shamt;                // SLL / SLLI
            4'b1000: C = A >> shamt;                // SRL / SRLI
            4'b1001: C = $signed(A) >>> shamt;      // SRA / SRAI
            4'b1010: C = {B[31:12], 12'b0};         // LUI
            default: C = 32'h00000000;
        endcase

        // Branch condition flag multiplexer
        case (ALUcontrol)
            4'b0000: Zero = equal;                    // BEQ (A == B)
            4'b0001: Zero = greater_or_equal_signed;   // BGE (A >= B signed)
            4'b0010: Zero = not_equal;                // BNE (A != B)
            4'b0011: Zero = signed_less_than;         // BLT (A < B signed)
            4'b0100: Zero = unsigned_less_than;       // BLTU (A < B unsigned)
            4'b0101: Zero = greater_or_equal_unsigned; // BGEU (A >= B unsigned)
            default: Zero = 1'b0;
        endcase
    end

endmodule