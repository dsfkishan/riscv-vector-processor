`timescale 1ns / 1ps
`include "defines.vh"

module imm_gen(
    input  wire [31:0] instr,
    input  wire [2:0]  sel,
    output reg  [31:0] imm
);

    always @(*) begin
        case(sel)
            // I-Type: ADDI, LW, JALR, Vector Loads (vld), Vector Immediates (vslide)
            `IMM_I : imm = { {20{instr[31]}}, instr[31:20] };
            
            // S-Type: SW, Vector Stores (vst)
            `IMM_S : imm = { {20{instr[31]}}, instr[31:25], instr[11:7] };
            
            // B-Type: BEQ, BNE, BLT, BGE, etc.
            `IMM_B : imm = { {20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0 };
            
            // U-Type: LUI, AUIPC
            `IMM_U : imm = { instr[31:12], 12'd0 };
            
            // J-Type: JAL
            `IMM_J : imm = { {12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0 };
            
            // Default (R-Type or invalid)
            default: imm = 32'b0;
        endcase
    end

endmodule