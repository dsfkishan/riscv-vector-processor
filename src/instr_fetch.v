`timescale 1ns / 1ps
`include "defines.vh"

module instr_fetch (
    input  wire        clk,
    input  wire        rst,
    
    // Control signals (from Hazard Detection and EX stage)
    input  wire        pc_enable,       // High to update PC; Low to stall
    input  wire        isbranchtarget,  // 1 if taking a branch or jump
    input  wire [31:0] pc_target,       // Target address from EX stage
    
    // Outputs
    output reg  [31:0] pc,
    output wire [31:0] pc_plus_4
);

    wire [31:0] pc_nxt;

    // -------------------------------------------------------------------------
    // NEXT PC LOGIC
    // -------------------------------------------------------------------------
    // Default sequential execution
    assign pc_plus_4 = pc + 32'd4;
    
    // Multiplexer to select next PC (Branch vs Sequential)
    assign pc_nxt = isbranchtarget ? pc_target : pc_plus_4;

    // -------------------------------------------------------------------------
    // SYNCHRONOUS PC UPDATE
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            // Reset to instruction memory base address
            pc <= 32'd0; 
        end else if (pc_enable) begin
            // Update PC only if not stalling
            pc <= pc_nxt;
        end
    end

    // -------------------------------------------------------------------------
    // SIMULATION DEBUG
    // -------------------------------------------------------------------------
`ifdef SIMULATION
    always @(posedge clk) begin
        $display("Time=%0t | IF Stage | PC=%h | PC_Next=%h | BranchTarget=%h | Taken=%b",
                 $time, pc, pc_nxt, pc_target, isbranchtarget);
    end
`endif

endmodule