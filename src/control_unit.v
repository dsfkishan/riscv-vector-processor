`timescale 1ns / 1ps
`include "defines.vh"

module control_unit (
    input  wire [6:0]  opcode,
    input  wire [2:0]  funct3,
    input  wire [6:0]  funct7,     

    // Scalar Control Bus (15 bits)
    output reg  [14:0] control_bus,
    
    // Custom Vector Extension Control Signals
    output reg         vec_en,          // High for vector compute/permute
    output reg         mem_vec_en,      // High for vector loads/stores
    output reg         vec_mem_write,   // High for vector stores
    output reg         vec_reg_write    // High if writing to vector register file
);

    // Internal scalar signal flags
    reg       reg_write;
    reg       isStore;
    reg       isImm;
    reg       branch;
    reg [1:0] result_ctrl;
    reg [2:0] imm_sel;
    reg [3:0] alu_ctrl;
    reg [1:0] alu_op;
    reg       is_jalr;
    
    // Extract bit 5 for scalar arithmetic logic
    wire funct7_b5 = funct7[5];

    always @(*) begin
        // ---------------------------------------------------------------------
        // 1. DEFAULT VALUES (Prevents latches)
        // ---------------------------------------------------------------------
        reg_write     = 0;
        isStore       = 0;
        isImm         = 0;
        branch        = 0;
        result_ctrl   = 2'b00;
        imm_sel       = `IMM_I;
        alu_op        = 2'b00;
        
        vec_en        = 0;
        mem_vec_en    = 0;
        
        vec_mem_write = 0;
        vec_reg_write = 0;
        is_jalr=0;

        // ---------------------------------------------------------------------
        // 2. MAIN OPCODE DECODING
        // ---------------------------------------------------------------------
        case (opcode)

            `OPCODE_R_TYPE: begin
                reg_write = 1;
                isImm     = 0;
                alu_op    = 2'b10;
            end

            `OPCODE_I_TYPE: begin
                reg_write = 1;
                isImm     = 1;
                imm_sel   = `IMM_I;
                alu_op    = 2'b11;
            end

            `OPCODE_LOAD: begin
                reg_write   = 1;
                isImm       = 1;
                imm_sel     = `IMM_I;
                alu_op      = 2'b00;
                result_ctrl = 2'b01; 
            end

            `OPCODE_STORE: begin
                isStore = 1;
                isImm   = 1;
                imm_sel = `IMM_S;
                alu_op  = 2'b00;
            end

            `OPCODE_BRANCH: begin
                branch  = 1;
                isImm   = 0;
                imm_sel = `IMM_B;
                alu_op  = 2'b01;
            end

            7'b1101111: begin
                reg_write   = 1;
                isImm       = 1;
                imm_sel     = `IMM_J;
                result_ctrl = 2'b10;
                branch      = 1;
                alu_op      = 2'b00;
            end
            
            7'b1100111: begin
                reg_write   = 1;
                isImm       = 1;
                imm_sel     = `IMM_I;
                result_ctrl = 2'b10;
                branch      = 1;
                is_jalr=1;
                alu_op      = 2'b00;
            end

            // -----------------------------------------------------------------
            // VECTOR EXTENSION DECODING
            // -----------------------------------------------------------------
            `OPCODE_VECTOR: begin
                
                // Vector Memory (VLD, VST)
                if (funct3 == `VEC_MEM) begin
                    mem_vec_en = 1;
                    isImm      = 1;      
                    alu_op     = 2'b00;  
                    
                    if (funct7 == `VST) begin
                        vec_mem_write = 1;
                        isStore       = 1;      
                        imm_sel       = `IMM_S; 
                    end else begin 
                        vec_reg_write = 1;
                        imm_sel       = `IMM_I; 
                    end
                end 
                
                // Vector Compute / Permute
                else begin 
                    vec_en        = 1;
                    vec_reg_write = 1;
                    
                    // Permutations (like vslide) use an immediate
                    if (funct3 == `VEC_PERMUTE) begin
                        isImm   = 1;
                        imm_sel = `IMM_I;
                    end
                end
            end

            default: ;
        endcase
    end

    // -------------------------------------------------------------------------
    // 3. SCALAR ALU CONTROL DECODING
    // -------------------------------------------------------------------------
    always @(*) begin
        case (alu_op)
            2'b00: alu_ctrl = `ALU_ADD;
            2'b01: alu_ctrl = `ALU_SUB;

            default: begin
                case (funct3)
                    `FUNCT3_ADD_SUB:
                        if (alu_op == 2'b10 && funct7_b5) alu_ctrl = `ALU_SUB;
                        else                              alu_ctrl = `ALU_ADD;

                    `FUNCT3_SLL:     alu_ctrl = `ALU_SLL;
                    `FUNCT3_SLT:     alu_ctrl = `ALU_SLT;
                    `FUNCT3_SLTU:    alu_ctrl = `ALU_SLTU;
                    `FUNCT3_XOR:     alu_ctrl = `ALU_XOR;

                    `FUNCT3_SRL_SRA:
                        if (funct7_b5) alu_ctrl = `ALU_SRA;
                        else           alu_ctrl = `ALU_SRL;

                    `FUNCT3_OR:      alu_ctrl = `ALU_OR;
                    `FUNCT3_AND:     alu_ctrl = `ALU_AND;

                    default:         alu_ctrl = `ALU_ADD;
                endcase
            end
        endcase
    end

    // -------------------------------------------------------------------------
    // 4. CONTROL BUS PACKING
    // -------------------------------------------------------------------------
    always @(*) begin
        control_bus = {
            reg_write,    // [14]
            isStore,      // [13]
            isImm,        // [12]
            branch,       // [11]
            result_ctrl,  // [10:9]
            imm_sel,      // [8:6]
            alu_ctrl,     // [5:2]
            1'b0,
            is_jalr        
        };
    end

endmodule