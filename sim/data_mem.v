`timescale 1ns / 1ps
`include "defines.vh"

module data_mem (
    input  wire         clk,
    input  wire         mem_write,
    input  wire         vec_en,       // 1 = vector access, 0 = scalar access
    input  wire [31:0]  addr,
    input  wire [127:0] w_data_vec,
    input  wire [31:0]  w_data_scalar,
    output reg  [127:0] r_data_vec,
    output reg  [31:0]  r_data_scalar
);

    // 1024 entries of 128-bits (16KB total data memory)
    reg [127:0] mem [0:1023];

    // ------------------------------------------------------------------
    // ADDRESS DECODING
    // ------------------------------------------------------------------
    wire [9:0] index    = addr[13:4]; 
    
    // Word alignment (Selects which 32-bit lane inside the 128-bit block)
    wire [1:0] word_sel = addr[3:2];

    // ------------------------------------------------------------------
    // COMBINATIONAL READ
    // ------------------------------------------------------------------
    // Declare the integer outside the loop
    integer k; 
    initial begin
        // 1. Clear the entire memory to 0
        for (k = 0; k < 1024; k = k + 1) begin
            mem[k] = 128'b0;
        end
     // v1 (Address 144) -> [10, 20, 30, 40]
        mem[9] = {32'd10, 32'd20, 32'd30, 32'd40}; 
        
        // v2 (Address 160) -> [1, 2, 3, 4]
        mem[10] = {32'd1, 32'd2, 32'd3, 32'd4};
    end
    always @(*) begin
        // Always read the full 128-bit vector out
        r_data_vec = mem[index];
        
        // Multiplex out the correct 32-bit scalar word
        case (word_sel)
            2'b00: r_data_scalar = mem[index][31:0];
            2'b01: r_data_scalar = mem[index][63:32];
            2'b10: r_data_scalar = mem[index][95:64];
            2'b11: r_data_scalar = mem[index][127:96];
        endcase
    end

    // ------------------------------------------------------------------
    // SYNCHRONOUS WRITE (BRAM INFERENCE FRIENDLY)
    // ------------------------------------------------------------------
    always @(posedge clk) begin
        if (mem_write) begin
            if (vec_en) begin
                // Vector Store: Overwrite the entire 128-bit block
                mem[index] <= w_data_vec;
            end else begin
                // Scalar Store: Overwrite ONLY the targeted 32-bit slice
                // Vivado infers this perfectly as byte/word write-enables in BRAM.
                case (word_sel)
                    2'b00: mem[index][31:0]   <= w_data_scalar;
                    2'b01: mem[index][63:32]  <= w_data_scalar;
                    2'b10: mem[index][95:64]  <= w_data_scalar;
                    2'b11: mem[index][127:96] <= w_data_scalar;
                endcase
            end
        end
    end
   
endmodule