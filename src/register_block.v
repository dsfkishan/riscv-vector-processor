`timescale 1ns / 1ps
`include "defines.vh"

module register_block (
    input  wire        clk,
    input  wire        rst,
    
    // Read ports (ID stage)
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    output wire [31:0] out1,
    output wire [31:0] out2,
    
    // Write port (WB stage)
    input  wire [4:0]  rd,
    input  wire [31:0] data_in,
    input  wire        iswb
);

    // 32 registers, each 32 bits wide
    reg [31:0] block [0:31];
    integer i;

    assign out1 = (rs1 == 5'b00000) ? 32'b0 : 
                  (iswb && (rd == rs1)) ? data_in : block[rs1];

    assign out2 = (rs2 == 5'b00000) ? 32'b0 : 
                  (iswb && (rd == rs2)) ? data_in : block[rs2];

    // -------------------------------------------------------------------------
    // SYNCHRONOUS WRITE & RESET
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            // Clear all registers on reset
            for (i = 0; i < 32; i = i + 1) begin
                block[i] <= 32'b0;
            end
        end else if (iswb && (rd != 5'b00000)) begin
            // Write to register if enabled, protecting x0 from being overwritten
            block[rd] <= data_in;
        end
    end

endmodule