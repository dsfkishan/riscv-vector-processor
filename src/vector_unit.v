`timescale 1ns / 1ps
`include "defines.vh"

module vector_unit #(
    parameter VREG_WIDTH = `VREG_WIDTH
)(
    input  wire [VREG_WIDTH-1:0] vs1_data,   
    input  wire [VREG_WIDTH-1:0] vs2_data,   
    input  wire [2:0]            funct3,
    input  wire [6:0]            funct7,
    input  wire [31:0]           imm,
    input  wire [31:0]           scalar_in,  
    output reg  [VREG_WIDTH-1:0] vec_result
);

    wire [VREG_WIDTH-1:0] alu_out;
    wire [VREG_WIDTH-1:0] perm_out;
    wire [31:0]           perm_scalar_out; 

    // 1. VECTOR ALU
    vector_alu valu (
        .a      (vs1_data),
        .b      (vs2_data),
        .vec_op (funct7), 
        .result (alu_out)
    );

    // 2. VECTOR PERMUTE 
    vector_permute vperm (
        .vs1        (vs1_data),
        .vs2        (vs2_data),
        .vec_op     (funct7), 
        .imm        (imm),
        .scalar_in  (scalar_in),
        .result     (perm_out),
        .scalar_out (perm_scalar_out)
    );

    // 3. RESULT MUX
    always @(*) begin
        case (funct3)
            `VEC_ARITH:   vec_result = alu_out;   
            `VEC_COMPARE: vec_result = alu_out;  
            `VEC_PERMUTE: vec_result = perm_out;    
            default:      vec_result = {VREG_WIDTH{1'b0}}; 
        endcase
    end
endmodule