`timescale 1ns / 1ps

module MainDecoder (
    input  wire [6:0] op,           // RV32I opcode field (instruction[6:0])
    input  wire [2:0] funct3,       // RV32I funct3 field (instruction[14:12])
    input  wire [6:0] funct7,       // RV32I funct7 field (instruction[31:25])

    output reg        RegWrite,     // Enable register file write
    output reg  [2:0] ImmSrc,       // Immediate generator format select (000:I, 001:S, 010:B, 011:J, 100:U)
    output reg        ALUSrcA,
    output reg        ALUSrcB,      // ALU operand B mux select (0: RS2, 1: Immediate)
    output reg        MemWrite,     // Data memory write enable
    output reg  [1:0] ResultSrc,    // Writeback mux select (00: ALU/Imm, 01: Load, 10: PC+4)
    output reg  [1:0] ALUOp,        // High-level operation class for ALU_Decoder
    output reg        Branch,       // Conditional branch enable
    output reg        Jump,         // Unconditional jump enable
    output reg  [1:0] LoadSize,     // Load width (00: byte, 01: halfword, 10: word)
    output reg        LoadUnsigned, // Zero-extend vs sign-extend for loads
    output reg  [1:0] SaveSize      // Store width (00: byte, 01: halfword, 10: word)
);

initial begin
    RegWrite     = 1'b0;
    ImmSrc       = 3'b000;
    ALUSrcA      = 1'b0;
    ALUSrcB      = 1'b0;
    MemWrite     = 1'b0;
    ResultSrc    = 2'b00;
    ALUOp        = 2'b00;
    Branch       = 1'b0;
    Jump         = 1'b0;
    LoadSize     = 2'b00;
    LoadUnsigned = 1'b0;
    SaveSize     = 2'b00;
end

// Combinational main control decoder (full default assignments prevent latches)
always @(*) begin
    // Safe default control signals
    RegWrite     = 1'b0;
    ImmSrc       = 3'b000;
    ALUSrcA      = 1'b0;
    ALUSrcB      = 1'b0;
    MemWrite     = 1'b0;
    ResultSrc    = 2'b00;
    ALUOp        = 2'b00;
    Branch       = 1'b0;
    Jump         = 1'b0;
    LoadSize     = 2'b00;
    LoadUnsigned = 1'b0;
    SaveSize     = 2'b00;

    case (op)
        // Loads: LB, LH, LW, LBU, LHU (opcode = 7'b0000011 = 7'd3)
        7'd3: begin
            RegWrite  = 1'b1;
            ImmSrc    = 3'b000;
            ALUSrcB   = 1'b1;
            MemWrite  = 1'b0;
            ResultSrc = 2'b01;
            ALUOp     = 2'b00;

            case (funct3)
                3'b000: begin // LB (signed byte)
                    LoadSize     = 2'b00;
                    LoadUnsigned = 1'b0;
                end
                3'b001: begin // LH (signed halfword)
                    LoadSize     = 2'b01;
                    LoadUnsigned = 1'b0;
                end
                3'b010: begin // LW (word)
                    LoadSize     = 2'b10;
                    LoadUnsigned = 1'b0;
                end
                3'b100: begin // LBU (unsigned byte)
                    LoadSize     = 2'b00;
                    LoadUnsigned = 1'b1;
                end
                3'b101: begin // LHU (unsigned halfword)
                    LoadSize     = 2'b01;
                    LoadUnsigned = 1'b1;
                end
                default: begin
                    RegWrite  = 1'b0;
                    ResultSrc = 2'b00;
                end
            endcase
        end

        // Stores: SB, SH, SW (opcode = 7'b0100011 = 7'd35)
        7'd35: begin
            RegWrite  = 1'b0;
            ImmSrc    = 3'b001;
            ALUSrcB   = 1'b1;
            MemWrite  = 1'b1;
            ResultSrc = 2'b00;
            ALUOp     = 2'b00;

            case (funct3)
                3'b000: SaveSize = 2'b00; // SB (byte)
                3'b001: SaveSize = 2'b01; // SH (halfword)
                3'b010: SaveSize = 2'b10; // SW (word)
                default: SaveSize = 2'b00;
            endcase
        end

        // R-type ALU operations (opcode = 7'b0110011 = 7'd51)
        7'd51: begin
            RegWrite  = 1'b1;
            ImmSrc    = 3'b000;
            ALUSrcB   = 1'b0;
            MemWrite  = 1'b0;
            ResultSrc = 2'b00;
            ALUOp     = 2'b10;
        end

        // Branch instructions (opcode = 7'b1100011 = 7'd99)
        7'd99: begin
            RegWrite  = 1'b0;
            ImmSrc    = 3'b010;
            ALUSrcB   = 1'b0;
            MemWrite  = 1'b0;
            ResultSrc = 2'b00;
            Branch    = 1'b1;
            ALUOp     = 2'b01;
        end

        // I-type ALU / shift / comparison immediates (opcode = 7'b0010011 = 7'd19)
        7'd19: begin
            RegWrite  = 1'b1;
            ImmSrc    = 3'b000;
            ALUSrcB   = 1'b1;
            MemWrite  = 1'b0;
            ResultSrc = 2'b00;
            ALUOp     = 2'b10;
        end

        // Unconditional jump: JAL (opcode = 7'b1101111 = 7'd111)
        7'd111: begin
            RegWrite  = 1'b1;
            ImmSrc    = 3'b011;
            ALUSrcB   = 1'b0;
            MemWrite  = 1'b0;
            ResultSrc = 2'b10;
            ALUOp     = 2'b00;
            Jump      = 1'b1;
        end
        
        // Jump and Link Register: JALR (opcode = 7'b1100111 = 7'd103, funct3 = 3'b000)
        7'd103: begin
            if (funct3 == 3'b000) begin
                RegWrite  = 1'b1;      // Escribe PC + 4 en rd
                ImmSrc    = 3'b000;    // Inmediato tipo I (bits [31:20] con signo)
                ALUSrcA   = 1'b0;      // Entrada A de ALU desde rs1
                ALUSrcB   = 1'b1;      // Entrada B de ALU desde inmediato tipo I
                MemWrite  = 1'b0;
                ResultSrc = 2'b10;     // Escribe PC + 4 en rd (igual que JAL)
                ALUOp     = 2'b00;     // Suma (rs1 + imm_i) para dirección destino
                Branch    = 1'b0;
                Jump      = 1'b1;      // Activa salto (o señal dedicada si separas JAL y JALR)
            end
        end

        // Upper immediate load: LUI (opcode = 7'b0110111 = 7'd55)
        7'd55: begin
            RegWrite  = 1'b1;
            ImmSrc    = 3'b100;
            ALUSrcA   = 1'b0;
            ALUSrcB   = 1'b1;
            MemWrite  = 1'b0;
            ResultSrc = 2'b00;
            ALUOp     = 2'b11;
            Branch    = 1'b0;
            Jump      = 1'b0;
        end
        
        // auipc
        7'd23: begin
            RegWrite  = 1'b1;
            ImmSrc    = 3'b100;
            ALUSrcA   = 1'b1;
            ALUSrcB   = 1'b1;
            MemWrite  = 1'b0;
            ResultSrc = 2'b00;
            ALUOp     = 2'b00;
            Branch    = 1'b0;
            Jump      = 1'b0;
        end

        default: begin
            // Defaults already set above
        end
    endcase
end

endmodule
