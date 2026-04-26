`timescale 1ns / 1ps
`include "defines.vh"

module mem_wb_reg #(
    parameter VREG_WIDTH = `VREG_WIDTH
)(
    input  wire                  clk,
    input  wire                  reset,

    // -------------------------------------------------------------------------
    // SCALAR DATA
    // -------------------------------------------------------------------------
    input  wire [31:0]           mem_data_scalar_in,
    input  wire [31:0]           alu_result_in,
    input  wire [31:0]           pc_plus4_in,
    input  wire [4:0]            rd_in,

    // -------------------------------------------------------------------------
    // VECTOR DATA
    // -------------------------------------------------------------------------
    input  wire [VREG_WIDTH-1:0] mem_data_vec_in, // Loaded from Data Memory
    input  wire [VREG_WIDTH-1:0] vec_result_in,   // Forwarded from Vector ALU

    // -------------------------------------------------------------------------
    // CONTROL SIGNALS
    // -------------------------------------------------------------------------
    input  wire [14:0]           control_in,
    
    // Custom Vector Controls
    input  wire                  vec_en_in,
    input  wire                  mem_vec_en_in,    
    input  wire                  vec_reg_write_in, 

    // =========================================================================
    // REGISTER OUTPUTS
    // =========================================================================
    output reg  [31:0]           mem_data_scalar_out,
    output reg  [31:0]           alu_result_out,
    output reg  [31:0]           pc_plus4_out,
    output reg  [4:0]            rd_out,

    output reg  [VREG_WIDTH-1:0] mem_data_vec_out,
    output reg  [VREG_WIDTH-1:0] vec_result_out,

    output reg  [14:0]           control_out,
    
    output reg                   vec_en_out,
    output reg                   mem_vec_en_out,
    output reg                   vec_reg_write_out
);

    always @(posedge clk) begin
        if (reset) begin
            mem_data_scalar_out <= 32'b0;
            alu_result_out      <= 32'b0;
            pc_plus4_out        <= 32'b0;
            rd_out              <= 5'b0;
            
            mem_data_vec_out    <= {VREG_WIDTH{1'b0}};
            vec_result_out      <= {VREG_WIDTH{1'b0}};
            
            control_out         <= 15'b0;
            
            vec_en_out          <= 1'b0;
            mem_vec_en_out      <= 1'b0;
            vec_reg_write_out   <= 1'b0;
        end else begin
            mem_data_scalar_out <= mem_data_scalar_in;
            alu_result_out      <= alu_result_in;
            pc_plus4_out        <= pc_plus4_in;
            rd_out              <= rd_in;
            
            mem_data_vec_out    <= mem_data_vec_in;
            vec_result_out      <= vec_result_in;
            
            control_out         <= control_in;
            
            vec_en_out          <= vec_en_in;
            mem_vec_en_out      <= mem_vec_en_in;
            vec_reg_write_out   <= vec_reg_write_in;
        end
    end

endmodule