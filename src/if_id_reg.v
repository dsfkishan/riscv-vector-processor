`timescale 1ns / 1ps
`include "defines.vh"

module if_id_reg (
    input  wire        clk,
    input  wire        reset,
    input  wire        enable,        // IF_ID_Write from Hazard Detection Unit
    input  wire [31:0] pc_in, 
    input  wire [31:0] instr_in,
    output reg  [31:0] pc_out,
    output reg  [31:0] instr_out
);

    always @(posedge clk) begin
        if (reset) begin
            pc_out    <= 32'b0;
            // RISC-V NOP (addi x0, x0, 0) prevents accidental execution of invalid opcodes during reset
            instr_out <= 32'h00000013; 
        end
        else if (enable) begin 
            // Hold current instruction if stalled (enable = 0)
            pc_out    <= pc_in;
            instr_out <= instr_in;
        end
    end

endmodule