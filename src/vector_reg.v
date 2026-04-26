`timescale 1ns / 1ps
`include "defines.vh"

module vector_reg #(
    // Inherit from defines.vh, defaulting to 128-bit width and 8 registers
    parameter VREG_WIDTH = `VREG_WIDTH, 
    parameter VREG_COUNT = `VREG_COUNT  
)(
    input  wire                  clk,
    input  wire                  reset,
    
    // Read ports (ID Stage)
    input  wire [2:0]            vs1,
    input  wire [2:0]            vs2,
    output wire [VREG_WIDTH-1:0] rd1,
    output wire [VREG_WIDTH-1:0] rd2,
    
    // Write port (WB Stage)
    input  wire                  we,
    input  wire [2:0]            vd,
    input  wire [VREG_WIDTH-1:0] wd
);

    // Vector register array
    reg [VREG_WIDTH-1:0] vreg [0:VREG_COUNT-1];
    integer i;

    // -------------------------------------------------------------------------
    // SYNCHRONOUS WRITE & RESET
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (reset) begin
            // Clear all vector registers on reset
            for (i = 0; i < VREG_COUNT; i = i + 1) begin
                vreg[i] <= {VREG_WIDTH{1'b0}};
            end
        end else if (we && (vd != 3'b000)) begin
            // Protect v0 from being overwritten
            vreg[vd] <= wd;
        end
    end

    // -------------------------------------------------------------------------
    // COMBINATIONAL READ
    // -------------------------------------------------------------------------
    // Ensure reading v0 always yields exactly 0, bypassing the array entirely
    assign rd1 = (we && (vd == vs1) && (vd != 3'b0)) ? wd : vreg[vs1];
    assign rd2 = (we && (vd == vs2) && (vd != 3'b0)) ? wd : vreg[vs2];

endmodule