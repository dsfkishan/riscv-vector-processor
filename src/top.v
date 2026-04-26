`timescale 1ns / 1ps
`include "defines.vh"

// -----------------------------------------------------------------------------
// TOP MODULE
//
// This integrates the 5-stage pipelined CPU core (Datapath) with the 
// Instruction Memory and the dual-port (Scalar/Vector) Data Memory.
// -----------------------------------------------------------------------------

module top(
    input wire clk,
    input wire rst
);

    // =========================================================================
    // INTERNAL INTERCONNECT WIRES
    // =========================================================================
    
    // Instruction Fetch Wires
    wire [31:0]  pc_wire;
    wire [31:0]  instr_wire;

    // Data Memory Wires
    wire [31:0]  mem_addr_wire;
    wire         mem_write_wire;       
    wire         vec_mem_en_wire;
    
    // Scalar Data Wires
    wire [31:0]  mem_wdata_scalar_wire;
    wire [31:0]  mem_rdata_scalar_wire;
    
    // Vector Data Wires (128-bit)
    wire [127:0] mem_wdata_vec_wire;
    wire [127:0] mem_rdata_vec_wire;

    // =========================================================================
    // MODULE INSTANTIATIONS
    // =========================================================================

    // -------------------------------------------------------------------------
    // 1. DATAPATH (The CPU Core)
    // -------------------------------------------------------------------------
    datapath core (
        .clk                (clk),
        .rst                (rst),
        
        // Instruction Memory Interface
        .instr              (instr_wire),
        .pc_out             (pc_wire),
        
        // Data Memory Interface      
        .mem_rdata_scalar   (mem_rdata_scalar_wire),
        .mem_rdata_vec      (mem_rdata_vec_wire),
        
        .mem_addr           (mem_addr_wire),
        .mem_wdata_scalar   (mem_wdata_scalar_wire),
        .mem_wdata_vec      (mem_wdata_vec_wire),
        .mem_write          (mem_write_wire),
        .vec_mem_en         (vec_mem_en_wire)
    );

    // -------------------------------------------------------------------------
    // 2. INSTRUCTION MEMORY (ROM)
    // -------------------------------------------------------------------------
    instr_mem i_mem (
        .addr (pc_wire),
        .data (instr_wire)
    );

    // -------------------------------------------------------------------------
    // 3. DATA MEMORY (RAM - Supports both 32-bit and 128-bit access)
    // -------------------------------------------------------------------------
    data_mem d_mem ( 
        .clk           (clk),
        .mem_write     (mem_write_wire),
        .vec_en        (vec_mem_en_wire),
        
        .addr          (mem_addr_wire),
        
        .w_data_scalar (mem_wdata_scalar_wire),
        .w_data_vec    (mem_wdata_vec_wire),
        
        .r_data_scalar (mem_rdata_scalar_wire),
        .r_data_vec    (mem_rdata_vec_wire)
    );

endmodule