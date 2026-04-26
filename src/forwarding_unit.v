`timescale 1ns / 1ps
`include "defines.vh"



module forwarding_unit(
    // -------------------------------------------------------------------------
    // SCALAR REGISTER INPUTS
    // -------------------------------------------------------------------------
    input  wire [4:0] idex_rs1,
    input  wire [4:0] idex_rs2,

    input  wire [4:0] exmem_rd,
    input  wire [4:0] memwb_rd,

    // -------------------------------------------------------------------------
    // SCALAR WRITE ENABLES
    // -------------------------------------------------------------------------
    input  wire       exmem_regwrite,
    input  wire       memwb_regwrite,

    // -------------------------------------------------------------------------
    // FORWARDING SELECTORS
    // -------------------------------------------------------------------------
    output reg  [1:0] ForwardA,
    output reg  [1:0] ForwardB
);

    always @(*) begin
        // Default: No forwarding, read from ID/EX pipeline register
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        // =====================================================================
        // 1. EX HAZARD (Forward from EX/MEM pipeline register)
        // =====================================================================
        if (exmem_regwrite && (exmem_rd != 5'b0) && (exmem_rd == idex_rs1))
            ForwardA = 2'b10;

        if (exmem_regwrite && (exmem_rd != 5'b0) && (exmem_rd == idex_rs2))
            ForwardB = 2'b10;

        // =====================================================================
        // 2. MEM HAZARD (Forward from MEM/WB pipeline register)
        // =====================================================================
        // Only forward from MEM/WB if an EX hazard isn't already taking priority
        
        if (memwb_regwrite && (memwb_rd != 5'b0) &&
            !(exmem_regwrite && (exmem_rd != 5'b0) && (exmem_rd == idex_rs1)) &&
            (memwb_rd == idex_rs1))
            ForwardA = 2'b01;

        if (memwb_regwrite && (memwb_rd != 5'b0) &&
            !(exmem_regwrite && (exmem_rd != 5'b0) && (exmem_rd == idex_rs2)) &&
            (memwb_rd == idex_rs2))
            ForwardB = 2'b01;
            
    end

endmodule