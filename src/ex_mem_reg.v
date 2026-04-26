`timescale 1ns / 1ps
`include "defines.vh"

module ex_mem_reg #(
    parameter VREG_WIDTH = `VREG_WIDTH
)(
    input  wire                  clk,
    input  wire                  reset,

    // -------------------------------------------------------------------------
    // SCALAR DATA
    // -------------------------------------------------------------------------
    input  wire [31:0]           alu_result_in,  
    input  wire [31:0]           reg2_in,        // Scalar store data
    input  wire [31:0]           pc_plus4_in,
    input  wire [4:0]            rd_in,

    // -------------------------------------------------------------------------
    // VECTOR DATA
    // -------------------------------------------------------------------------
    input  wire [VREG_WIDTH-1:0] vec_result_in,  // Result from Vector Compute Unit
    input  wire [VREG_WIDTH-1:0] vreg2_in,       // Vector store data (from vs2)

    // -------------------------------------------------------------------------
    // CONTROL SIGNALS
    // -------------------------------------------------------------------------
    input  wire [14:0]           control_in,
    
    // Custom Vector Controls
    input  wire                  vec_en_in,
    input  wire                  mem_vec_en_in,
    input  wire                  vec_mem_write_in,
    input  wire                  vec_reg_write_in,

    // =========================================================================
    // REGISTER OUTPUTS
    // =========================================================================
    output reg  [31:0]           alu_result_out,
    output reg  [31:0]           reg2_out,
    output reg  [31:0]           pc_plus4_out,
    output reg  [4:0]            rd_out,

    output reg  [VREG_WIDTH-1:0] vec_result_out,
    output reg  [VREG_WIDTH-1:0] vreg2_out,

    output reg  [14:0]           control_out,
    
    output reg                   vec_en_out,
    output reg                   mem_vec_en_out,
    output reg                   vec_mem_write_out,
    output reg                   vec_reg_write_out
);

    always @(posedge clk) begin
        if (reset) begin
            alu_result_out    <= 32'b0;
            reg2_out          <= 32'b0;
            pc_plus4_out      <= 32'b0;
            rd_out            <= 5'b0;
            
            vec_result_out    <= {VREG_WIDTH{1'b0}};
            vreg2_out         <= {VREG_WIDTH{1'b0}}; // Prevent latching stale vector data
            
            control_out       <= 15'b0;
            
            vec_en_out        <= 1'b0;
            mem_vec_en_out    <= 1'b0;
            vec_mem_write_out <= 1'b0;
            vec_reg_write_out <= 1'b0;
        end else begin
            alu_result_out    <= alu_result_in;
            reg2_out          <= reg2_in;
            pc_plus4_out      <= pc_plus4_in;
            rd_out            <= rd_in;
            
            vec_result_out    <= vec_result_in;
            vreg2_out         <= vreg2_in;           // Pass vector store data to MEM
            
            control_out       <= control_in;
            
            vec_en_out        <= vec_en_in;
            mem_vec_en_out    <= mem_vec_en_in;
            vec_mem_write_out <= vec_mem_write_in;
            vec_reg_write_out <= vec_reg_write_in;
        end
    end

endmodule