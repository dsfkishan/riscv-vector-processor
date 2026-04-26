`timescale 1ns / 1ps

module top_tb();

    // Testbench signals
    reg clk;
    reg rst;

    // Instantiate the Top Module
    top uut (
        .clk(clk),
        .rst(rst)
    );

    // -------------------------------------------------------------------------
    // 1. CLOCK GENERATION (100 MHz)
    // -------------------------------------------------------------------------
    always #5 clk = ~clk; // 10ns period

    // -------------------------------------------------------------------------
    // 2. SIMULATION SETUP & STIMULUS
    // -------------------------------------------------------------------------
    initial begin
        // Initialize clock and apply reset
        clk = 0;
        rst = 1;
        
        $display("===============================================================");
        $display(" STARTING RISC-V CUSTOM VECTOR EXTENSION SIMULATION");
        $display("===============================================================");
 
        // Hold reset for 2 clock cycles
        #20;
        rst = 0;

        // Run the simulation for enough cycles to clear the pipeline
        #200;
        
        $display("===============================================================");
        $display(" SIMULATION FINISHED");
        $display("===============================================================");
        $finish;
    end

    
    always @(negedge clk) begin
        if (!rst) begin
            $display("---------------------------------------------------------------");
            $display("Time: %0t ns", $time);
            
            // Track the Instruction Fetch stage
            $display("[FETCH]  PC: %h | Instr: %h", uut.core.pc_out, uut.instr_wire);
            
            // Track the Scalar Registers (Base addresses for our Vector Loads)
            $display("[SCALAR] x1: %0d | x2: %0d | x3: %0d | x4: %0d | x5: %0d | x6: %0d", 
                     uut.core.rf.block[1], 
                     uut.core.rf.block[2],
                     uut.core.rf.block[3],
                     uut.core.rf.block[4],
                     uut.core.rf.block[5],
                     uut.core.rf.block[6]);
            
            // -----------------------------------------------------------------
            // DEEP PIPELINE PROBES (NEW)
            // -----------------------------------------------------------------
            
            // 1. Check EX Stage (Address Calculation & ALU Compute)
            if (uut.core.idex_mem_vec_en) begin
                $display("[EX STAGE -> VLOAD]  Target Addr: %0d | Expected: 272 or 288", uut.core.alu_result);
            end
            if (uut.core.idex_vec_en && !uut.core.idex_mem_vec_en) begin
                $display("[EX STAGE -> VCOMPUTE] vs1 data: %h", uut.core.idex_vs1);
                $display("                       vs2 data: %h", uut.core.idex_vs2);
                $display("                       ALU Out : %h", uut.core.vec_result);
            end

            // 2. Check MEM Stage (What is coming OUT of the memory?)
            if (uut.core.exmem_mem_vec_en) begin
                $display("[MEM STAGE -> READ]  Mem output to pipeline: %h", uut.mem_rdata_vec_wire);
            end

            // 3. Check WB Stage (What is actually writing to the register file?)
            if (uut.core.memwb_vec_reg_write) begin
                $display("[WB STAGE -> WRITE]  Writing to vd(%0d) Data: %h", uut.core.memwb_rd, uut.core.vec_wb_data);
            end

            // -----------------------------------------------------------------
            // VECTOR REGISTER FILE TRACKING
            // -----------------------------------------------------------------
            $display("[VECTOR REGS]");
            $display("         v1: [%0d, %0d, %0d, %0d]", 
                     uut.core.vrf.vreg[1][127:96], uut.core.vrf.vreg[1][95:64], 
                     uut.core.vrf.vreg[1][63:32],  uut.core.vrf.vreg[1][31:0]);
                     
            $display("         v2: [%0d, %0d, %0d, %0d]", 
                     uut.core.vrf.vreg[2][127:96], uut.core.vrf.vreg[2][95:64], 
                     uut.core.vrf.vreg[2][63:32],  uut.core.vrf.vreg[2][31:0]);
                     
            $display("         v3: [%0d, %0d, %0d, %0d]", 
                     uut.core.vrf.vreg[3][127:96], uut.core.vrf.vreg[3][95:64], 
                     uut.core.vrf.vreg[3][63:32],  uut.core.vrf.vreg[3][31:0]);
                     
             $display("         v4: [%0d, %0d, %0d, %0d]", 
                     uut.core.vrf.vreg[4][127:96], uut.core.vrf.vreg[4][95:64], 
                     uut.core.vrf.vreg[4][63:32],  uut.core.vrf.vreg[4][31:0]);
            // Monitor the HDU stall signal
            if (uut.core.ControlMux == 1'b1) begin
                $display(">>>>> PIPELINE STALLED (Hazard Detected) <<<<<");
            end
        end
    end

endmodule