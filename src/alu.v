`timescale 1ns / 1ps
`include "defines.vh"

module alu (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  alu_ctrl,
    output reg  [31:0] result,
    output wire [1:0]  alu_flags
);

    // alu_flags[0] is the Zero flag (1 if result is 0), used for branch resolution
    // alu_flags[1] is the Sign flag (1 if result is negative)
    assign alu_flags[0] = (result == 32'b0);
    assign alu_flags[1] = result[31];

    always @(*) begin
        case (alu_ctrl)
            // Arithmetic
            `ALU_ADD:  result = a + b;
            `ALU_SUB:  result = a - b;
            
            // Logical
            `ALU_AND:  result = a & b;
            `ALU_OR:   result = a | b;
            `ALU_XOR:  result = a ^ b;
            
            // Shifts 
            `ALU_SLL:  result = a << b[4:0];               // Shift Left Logical
            `ALU_SRL:  result = a >> b[4:0];               // Shift Right Logical
            `ALU_SRA:  result = $signed(a) >>> b[4:0];     // Shift Right Arithmetic (preserves sign)
            
            // Set Less Than
            `ALU_SLT:  result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // Signed compare
            `ALU_SLTU: result = (a < b) ? 32'd1 : 32'd0;                   // Unsigned compare
            
            // Default catch-all
            default:   result = 32'b0;
        endcase
    end

endmodule