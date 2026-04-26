`timescale 1ns / 1ps

module instr_mem (
    input  wire [31:0] addr,    
    output wire [31:0] data     
);

    // 1024 words (4KB total memory)
    reg [31:0] memory [0:1023];

    // Read logic: Word-aligned access
    // Slice [11:2] perfectly maps to the 10-bit index (0 to 1023)
    assign data = memory[addr[11:2]];

    // Initialize memory from file
    initial begin
        // Ensure "assembly_program.mem" is loaded into your Vivado/simulation directory
        $readmemh("assembly_program.mem", memory);
    end

endmodule