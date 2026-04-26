`timescale 1ns / 1ps
`include "defines.vh"
 
module id_ex_reg #(
    parameter VREG_WIDTH = `VREG_WIDTH
)(
    input  wire                  clk,
    input  wire                  reset,

    // -------------------------------------------------------------------------
    // SCALAR DATA & ADDRESSES
    // -------------------------------------------------------------------------
    input  wire [31:0]           pc_in,
    input  wire [31:0]           reg1_in,
    input  wire [31:0]           reg2_in,
    input  wire [31:0]           imm_in,
    input  wire [4:0]            rs1_in,
    input  wire [4:0]            rs2_in,
    input  wire [4:0]            rd_in,

    // -------------------------------------------------------------------------
    // VECTOR DATA (NEW)
    // -------------------------------------------------------------------------
    input  wire [VREG_WIDTH-1:0] vreg1_in,   // 128-bit vector operand 1
    input  wire [VREG_WIDTH-1:0] vreg2_in,   // 128-bit vector operand 2

    // -------------------------------------------------------------------------
    // CONTROL SIGNALS
    // -------------------------------------------------------------------------
    input  wire [2:0]            func3_in,
    input  wire [6:0]            funct7_in,
    input  wire [14:0]           control_in,
    input  wire                  memread_in,
    
    // Custom Vector Controls
    input  wire                  vec_en_in,
    input  wire                  mem_vec_en_in,
    input  wire                  vec_mem_write_in,
    input  wire                  vec_reg_write_in, // NEW: For WB stage and HDU

    // =========================================================================
    // REGISTER OUTPUTS
    // =========================================================================
    output reg  [31:0]           pc_out,
    output reg  [31:0]           reg1_out,
    output reg  [31:0]           reg2_out,
    output reg  [31:0]           imm_out,
    output reg  [4:0]            rs1_out,
    output reg  [4:0]            rs2_out,
    output reg  [4:0]            rd_out,

    output reg  [VREG_WIDTH-1:0] vreg1_out,
    output reg  [VREG_WIDTH-1:0] vreg2_out,

    output reg  [2:0]            func3_out,
    output reg  [6:0]            funct7_out,
    output reg  [14:0]           control_out,
    output reg                   memread_out,

    output reg                   vec_en_out,
    output reg                   mem_vec_en_out,
    output reg                   vec_mem_write_out,
    output reg                   vec_reg_write_out
);

    always @(posedge clk) begin
        if (reset) begin
            pc_out            <= 32'b0;
            reg1_out          <= 32'b0;
            reg2_out          <= 32'b0;
            imm_out           <= 32'b0;
            rs1_out           <= 5'b0;
            rs2_out           <= 5'b0;
            rd_out            <= 5'b0;
            
            vreg1_out         <= {VREG_WIDTH{1'b0}};
            vreg2_out         <= {VREG_WIDTH{1'b0}};

            func3_out         <= 3'b0;
            funct7_out        <= 7'b0;
            control_out       <= 15'b0;
            memread_out       <= 1'b0;

            vec_en_out        <= 1'b0;
            mem_vec_en_out    <= 1'b0;
            vec_mem_write_out <= 1'b0;
            vec_reg_write_out <= 1'b0;
        end else begin
            // Normal Pipeline Progression (No stall pin here; bubbles are 
            // handled by zeroing the control_in signals before they enter)
            pc_out            <= pc_in;
            reg1_out          <= reg1_in;
            reg2_out          <= reg2_in;
            imm_out           <= imm_in;
            rs1_out           <= rs1_in;
            rs2_out           <= rs2_in;
            rd_out            <= rd_in;

            vreg1_out         <= vreg1_in;
            vreg2_out         <= vreg2_in;

            func3_out         <= func3_in;
            funct7_out        <= funct7_in;
            control_out       <= control_in;
            memread_out       <= memread_in;

            vec_en_out        <= vec_en_in;
            mem_vec_en_out    <= mem_vec_en_in;
            vec_mem_write_out <= vec_mem_write_in;
            vec_reg_write_out <= vec_reg_write_in;
        end
    end

endmodule