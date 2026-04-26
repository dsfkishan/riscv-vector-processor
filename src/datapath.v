`timescale 1ns / 1ps
`include "defines.vh"

module datapath (
    input  wire         clk,
    input  wire         rst,
    input  wire [31:0]  instr,
    
    // External Memory Interface
    input  wire [127:0] mem_rdata_vec,
    input  wire [31:0]  mem_rdata_scalar,
    
    output wire [31:0]  pc_out,
    output wire [31:0]  mem_addr,
    output wire [127:0] mem_wdata_vec,
    output wire [31:0]  mem_wdata_scalar,
    output wire         mem_write,
    output wire         vec_mem_en
);

// =============================================================================
// 1. IF STAGE (Instruction Fetch)
// =============================================================================
wire [31:0] pc, pc_plus_4, pc_target;
wire        isbranchtarget, PCWrite, IF_ID_Write;

assign pc_out = pc;

instr_fetch i_f (
    .clk            (clk),
    .rst            (rst),
    .pc_enable      (PCWrite),
    .isbranchtarget (isbranchtarget),
    .pc_target      (pc_target),
    .pc             (pc),
    .pc_plus_4      (pc_plus_4)
);

wire [31:0] ifid_pc, ifid_instr;

if_id_reg IF_ID (
    .clk       (clk),
    .reset     (rst),
    .enable    (IF_ID_Write),
    .pc_in     (pc),
    .instr_in  (isbranchtarget ? 32'h00000013 : instr),
    .pc_out    (ifid_pc),
    .instr_out (ifid_instr)
);

// =============================================================================
// 2. ID STAGE (Instruction Decode)
// =============================================================================
wire [14:0] control_bus;
wire        ControlMux;
wire        vec_en, mem_vec_en_ctrl, vec_mem_write, vec_reg_write;

control_unit CU (
    .opcode        (ifid_instr[6:0]),
    .funct3        (ifid_instr[14:12]),
    .funct7        (ifid_instr[31:25]),
    .control_bus   (control_bus),
    .vec_en        (vec_en),
    .mem_vec_en    (mem_vec_en_ctrl),
    .vec_mem_write (vec_mem_write),
    .vec_reg_write (vec_reg_write)
);

// Hazard Bubble & Pipeline Flush Insertion
wire flush = isbranchtarget; // From EX stage
wire [14:0] control_bus_gated = (ControlMux | flush) ? 15'b0 : control_bus;
wire id_vec_en                = (ControlMux | flush) ? 1'b0 : vec_en;
wire id_mem_vec_en            = (ControlMux | flush) ? 1'b0 : mem_vec_en_ctrl;
wire id_vec_mem_write         = (ControlMux | flush) ? 1'b0 : vec_mem_write;
wire id_vec_reg_write         = (ControlMux | flush) ? 1'b0 : vec_reg_write;

// Register Addresses
wire [4:0] rs1_addr = ifid_instr[19:15];
wire [4:0] rs2_addr = ifid_instr[24:20];
wire [4:0] rd_addr  = ifid_instr[11:7];

// --- Scalar Register File ---
wire [31:0] rs1_data, rs2_data, wb_data_scalar;
wire        memwb_regwrite;
wire [4:0]  memwb_rd;

register_block rf (
    .clk     (clk),
    .rst     (rst),
    .rs1     (rs1_addr),
    .rs2     (rs2_addr),
    .rd      (memwb_rd),
    .iswb    (memwb_regwrite),
    .data_in (wb_data_scalar),
    .out1    (rs1_data),
    .out2    (rs2_data)
);

// --- Vector Register File ---
wire [127:0] vs1_data, vs2_data, vec_wb_data;
wire         memwb_vec_reg_write;

vector_reg vrf (
    .clk     (clk),
    .reset   (rst),
    .vs1     (rs1_addr[2:0]), 
    .vs2     (rs2_addr[2:0]),
    .rd1     (vs1_data),
    .rd2     (vs2_data),
    .we      (memwb_vec_reg_write),
    .vd      (memwb_rd[2:0]),
    .wd      (vec_wb_data)
);

wire [31:0] imm;
imm_gen ig (
    .instr (ifid_instr),
    .sel   (control_bus[8:6]),
    .imm   (imm)
);

// --- ID/EX Pipeline Register ---
wire [31:0]  idex_pc, idex_rs1, idex_rs2, idex_imm;
wire [127:0] idex_vs1, idex_vs2;
wire [4:0]   idex_rs1_addr, idex_rs2_addr, idex_rd;
wire [2:0]   idex_func3;
wire [6:0]   idex_funct7;
wire [14:0]  idex_control;
wire         idex_memread, idex_vec_en, idex_mem_vec_en, idex_vec_mem_write, idex_vec_reg_write;

id_ex_reg ID_EX (
    .clk                (clk),
    .reset              (rst),
    .pc_in              (ifid_pc),
    .reg1_in            (rs1_data),
    .reg2_in            (rs2_data),
    .imm_in             (imm),
    .rs1_in             (rs1_addr),
    .rs2_in             (rs2_addr),
    .rd_in              (rd_addr),
    .vreg1_in           (vs1_data),
    .vreg2_in           (vs2_data),
    .func3_in           (ifid_instr[14:12]),
    .funct7_in          (ifid_instr[31:25]),
    .control_in         (control_bus_gated),
    .memread_in         (control_bus_gated[10] && !control_bus_gated[9]), 
    .vec_en_in          (id_vec_en),
    .mem_vec_en_in      (id_mem_vec_en),
    .vec_mem_write_in   (id_vec_mem_write),
    .vec_reg_write_in   (id_vec_reg_write),
    
    .pc_out             (idex_pc),
    .reg1_out           (idex_rs1),
    .reg2_out           (idex_rs2),
    .imm_out            (idex_imm),
    .rs1_out            (idex_rs1_addr),
    .rs2_out            (idex_rs2_addr),
    .rd_out             (idex_rd),
    .vreg1_out          (idex_vs1),
    .vreg2_out          (idex_vs2),
    .func3_out          (idex_func3),
    .funct7_out         (idex_funct7),
    .control_out        (idex_control),
    .memread_out        (idex_memread),
    .vec_en_out         (idex_vec_en),
    .mem_vec_en_out     (idex_mem_vec_en),
    .vec_mem_write_out  (idex_vec_mem_write),
    .vec_reg_write_out  (idex_vec_reg_write)
);

// --- Hazard Detection Unit ---
wire [4:0] exmem_rd;
wire       exmem_vec_reg_write;

hazard_detection_unit HDU (
    .ID_EX_MemRead        (idex_memread),
    .ID_EX_rd             (idex_rd),
    .IF_ID_rs1            (rs1_addr),
    .IF_ID_rs2            (rs2_addr),
    .IF_ID_vec_en         (vec_en),
    .IF_ID_vs1            (rs1_addr[2:0]),
    .IF_ID_vs2            (rs2_addr[2:0]),
    .ID_EX_vec_reg_write  (idex_vec_reg_write),
    .ID_EX_vd             (idex_rd[2:0]),
    .EX_MEM_vec_reg_write (exmem_vec_reg_write),
    .EX_MEM_vd            (exmem_rd[2:0]),
    .PCWrite              (PCWrite),
    .IF_ID_Write          (IF_ID_Write),
    .ControlMux           (ControlMux)
);

// =============================================================================
// 3. EX STAGE (Execute)
// =============================================================================

wire [1:0] ForwardA, ForwardB;
wire [31:0] exmem_alu, memwb_alu;
wire [14:0] exmem_control, memwb_control;

forwarding_unit FU (
    .idex_rs1       (idex_rs1_addr),
    .idex_rs2       (idex_rs2_addr),
    .exmem_rd       (exmem_rd),
    .memwb_rd       (memwb_rd),
    .exmem_regwrite (exmem_control[14]),
    .memwb_regwrite (memwb_control[14]),
    .ForwardA       (ForwardA),
    .ForwardB       (ForwardB)
);

reg [31:0] alu_operand_a, alu_operand_b_forward;

always @(*) begin
    case (ForwardA)
        2'b00: alu_operand_a = idex_rs1;
        2'b10: alu_operand_a = exmem_alu;
        2'b01: alu_operand_a = wb_data_scalar;
        default: alu_operand_a = idex_rs1;
    endcase
end

always @(*) begin
    case (ForwardB)
        2'b00: alu_operand_b_forward = idex_rs2;
        2'b10: alu_operand_b_forward = exmem_alu;
        2'b01: alu_operand_b_forward = wb_data_scalar;
        default: alu_operand_b_forward = idex_rs2;
    endcase
end

wire [31:0] alu_operand_b = idex_control[12] ? idex_imm : alu_operand_b_forward;

wire [31:0] alu_result;
wire [1:0]  alu_flags;

alu my_alu (
    .a         (alu_operand_a),
    .b         (alu_operand_b),
    .alu_ctrl  (idex_control[5:2]),
    .result    (alu_result),
    .alu_flags (alu_flags)
);

wire is_jump   = (idex_control[10:9] == 2'b10); 
wire is_branch = (idex_control[11] && alu_flags[0]); 

assign isbranchtarget = is_jump | is_branch;
assign pc_target      = idex_control[0] ? alu_result : (idex_pc + idex_imm);
// --- Vector Unit ---
wire [127:0] vec_result;

vector_unit VU (
    .vs1_data   (idex_vs1),
    .vs2_data   (idex_vs2),
    .funct3     (idex_func3),
    .funct7     (idex_funct7),
    .imm        (idex_imm),
    .scalar_in  (alu_operand_a), 
    .vec_result (vec_result)
);

// --- EX/MEM Pipeline Register ---
wire [31:0]  exmem_rs2;
wire [31:0]  exmem_pc_plus4;
wire [127:0] exmem_vs2;
wire [127:0] exmem_vec_result;
wire         exmem_vec_en, exmem_mem_vec_en, exmem_vec_mem_write;

ex_mem_reg EX_MEM (
    .clk               (clk),
    .reset             (rst),
    .alu_result_in     (alu_result),             
    .reg2_in           (alu_operand_b_forward), 
    .pc_plus4_in       (idex_pc + 32'd4),
    .rd_in             (idex_rd),
    .vec_result_in     (vec_result),             
    .vreg2_in          (idex_vs2),               
    .control_in        (idex_control),
    .vec_en_in         (idex_vec_en),
    .mem_vec_en_in     (idex_mem_vec_en),
    .vec_mem_write_in  (idex_vec_mem_write),
    .vec_reg_write_in  (idex_vec_reg_write),
    
    .alu_result_out    (exmem_alu),
    .reg2_out          (exmem_rs2),
    .pc_plus4_out      (exmem_pc_plus4),
    .rd_out            (exmem_rd),
    .vec_result_out    (exmem_vec_result),
    .vreg2_out         (exmem_vs2),
    .control_out       (exmem_control),
    .vec_en_out        (exmem_vec_en),
    .mem_vec_en_out    (exmem_mem_vec_en),
    .vec_mem_write_out (exmem_vec_mem_write),
    .vec_reg_write_out (exmem_vec_reg_write)
);

// =============================================================================
// 4. MEM STAGE (Outputs to external data_mem)
// =============================================================================

assign mem_addr         = exmem_alu;
assign mem_wdata_scalar = exmem_rs2;
assign mem_wdata_vec    = exmem_vs2;
assign mem_write        = exmem_control[13] | exmem_vec_mem_write;
assign vec_mem_en       = exmem_mem_vec_en;

// --- MEM/WB Pipeline Register ---
wire [31:0]  memwb_memdata_scalar;
wire [127:0] memwb_memdata_vec;
wire [127:0] memwb_vec_result;
wire         memwb_vec_en, memwb_mem_vec_en;

mem_wb_reg MEM_WB (
    .clk                 (clk),
    .reset               (rst),
    .mem_data_scalar_in  (mem_rdata_scalar), 
    .mem_data_vec_in     (mem_rdata_vec),    
    .alu_result_in       (exmem_alu),
    .pc_plus4_in         (exmem_pc_plus4),
    .rd_in               (exmem_rd),
    .vec_result_in       (exmem_vec_result),
    .control_in          (exmem_control),
    .vec_en_in           (exmem_vec_en),
    .mem_vec_en_in       (exmem_mem_vec_en),
    .vec_reg_write_in    (exmem_vec_reg_write),
    
    .mem_data_scalar_out (memwb_memdata_scalar),
    .alu_result_out      (memwb_alu),
    .pc_plus4_out        (memwb_pc_plus4),
    .rd_out              (memwb_rd),
    .mem_data_vec_out    (memwb_memdata_vec),
    .vec_result_out      (memwb_vec_result),
    .control_out         (memwb_control),
    .vec_en_out          (memwb_vec_en),
    .mem_vec_en_out      (memwb_mem_vec_en),
    .vec_reg_write_out   (memwb_vec_reg_write)
);

// =============================================================================
// 5. WB STAGE (Writeback)
// =============================================================================

// --- Scalar Writeback ---
assign memwb_regwrite = memwb_control[14] & ~memwb_vec_en;

reg [31:0] wb_data_reg;
always @(*) begin
    case (memwb_control[10:9])
        2'b00: wb_data_reg = memwb_alu;
        2'b01: wb_data_reg = memwb_memdata_scalar;
        2'b10: wb_data_reg = memwb_pc_plus4;
        default: wb_data_reg = 32'b0;
    endcase
end
assign wb_data_scalar = wb_data_reg;

// --- Vector Writeback ---
assign vec_wb_data = memwb_mem_vec_en ? memwb_memdata_vec : memwb_vec_result;

endmodule