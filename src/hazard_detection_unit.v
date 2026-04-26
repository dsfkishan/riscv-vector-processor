`timescale 1ns / 1ps

module hazard_detection_unit (
    // -------------------------------------------------------------------------
    // SCALAR INPUTS
    // -------------------------------------------------------------------------
    input  wire       ID_EX_MemRead,
    input  wire [4:0] ID_EX_rd,
    input  wire [4:0] IF_ID_rs1,
    input  wire [4:0] IF_ID_rs2,

    // -------------------------------------------------------------------------
    // VECTOR INPUTS
    // -------------------------------------------------------------------------
    input  wire       IF_ID_vec_en,          // Current instr in ID is a vector op
    input  wire [2:0] IF_ID_vs1,
    input  wire [2:0] IF_ID_vs2,

    input  wire       ID_EX_vec_reg_write,   // Instr in EX will write to vector reg
    input  wire [2:0] ID_EX_vd,

    input  wire       EX_MEM_vec_reg_write,  // Instr in MEM will write to vector reg
    input  wire [2:0] EX_MEM_vd,

    // -------------------------------------------------------------------------
    // OUTPUTS
    // -------------------------------------------------------------------------
    output reg        PCWrite,
    output reg        IF_ID_Write,
    output reg        ControlMux
);

    always @(*) begin
        // Default: No stall
        PCWrite     = 1'b1;
        IF_ID_Write = 1'b1;
        ControlMux  = 1'b0;

        // =====================================================================
        // 1. SCALAR LOAD-USE HAZARD
        // =====================================================================
        if (ID_EX_MemRead && (ID_EX_rd != 5'b0) && 
           ((ID_EX_rd == IF_ID_rs1) || (ID_EX_rd == IF_ID_rs2))) 
        begin
            PCWrite     = 1'b0;
            IF_ID_Write = 1'b0;
            ControlMux  = 1'b1;
        end

        // =====================================================================
        // 2. VECTOR RAW HAZARDS (No Forwarding for Vectors)
        // =====================================================================
        else if (IF_ID_vec_en) begin
            
          
            if (ID_EX_vec_reg_write && (ID_EX_vd != 3'b0) && 
               ((ID_EX_vd == IF_ID_vs1) || (ID_EX_vd == IF_ID_vs2))) 
            begin
                PCWrite     = 1'b0;
                IF_ID_Write = 1'b0;
                ControlMux  = 1'b1;
            end
            
            else if (EX_MEM_vec_reg_write && (EX_MEM_vd != 3'b0) && 
                    ((EX_MEM_vd == IF_ID_vs1) || (EX_MEM_vd == IF_ID_vs2))) 
            begin
                PCWrite     = 1'b0;
                IF_ID_Write = 1'b0;
                ControlMux  = 1'b1;
            end
            
        end
    end

endmodule