// -----------------------------------------------------------------------------
// DEFINES.VH - RISC-V 32I Constants
// -----------------------------------------------------------------------------

// =============================================================================
// 1. ALU CONTROL SIGNALS (Internal - We define these, not RISC-V)
// =============================================================================
// These match the case statement in your ALU.v
`define ALU_ADD   4'b0000
`define ALU_SUB   4'b1000  // SUB and ADD differ by MSB usually
`define ALU_AND   4'b0111
`define ALU_OR    4'b0110
`define ALU_XOR   4'b0100
`define ALU_SLL   4'b0001  // Shift Left Logical
`define ALU_SRL   4'b0101  // Shift Right Logical
`define ALU_SRA   4'b1101  // Shift Right Arithmetic
`define ALU_SLT   4'b0010  // Set Less Than (Signed)
`define ALU_SLTU  4'b0011  // Set Less Than Unsigned

// =============================================================================
// 2. RISC-V OPCODE MAP (Standard 7-bit Opcodes)
// =============================================================================
// These are HARDCODED in the RISC-V Spec. Do not change.
`define OPCODE_R_TYPE    7'b0110011 // ADD, SUB, SLL, etc.
`define OPCODE_I_TYPE    7'b0010011 // ADDI, SLTI, ANDI...
`define OPCODE_LOAD      7'b0000011 // LB, LH, LW...
`define OPCODE_STORE     7'b0100011 // SB, SH, SW...
`define OPCODE_BRANCH    7'b1100011 // BEQ, BNE, BLT...
`define OPCODE_JAL       7'b1101111 // Jump And Link
`define OPCODE_JALR      7'b1100111 // Jump And Link Register
`define OPCODE_LUI       7'b0110111 // Load Upper Immediate
`define OPCODE_AUIPC     7'b0010111 // Add Upper Immediate to PC
`define OPCODE_SYSTEM    7'b1110011 // ECALL, EBREAK (Environment)
// =============================================================================
// 3. FUNCT3 CODES (Distinguishes instructions with same Opcode)
// =============================================================================

// For R-Type and I-Type (Arithmetic)
`define FUNCT3_ADD_SUB   3'b000 // ADD/SUB/ADDI
`define FUNCT3_SLL       3'b001 // SLL/SLLI
`define FUNCT3_SLT       3'b010 // SLT/SLTI
`define FUNCT3_SLTU      3'b011 // SLTU/SLTIU
`define FUNCT3_XOR       3'b100 // XOR/XORI
`define FUNCT3_SRL_SRA   3'b101 // SRL/SRA/SRLI/SRAI
`define FUNCT3_OR        3'b110 // OR/ORI
`define FUNCT3_AND       3'b111 // AND/ANDI

// For Branch (B-Type)
`define FUNCT3_BEQ       3'b000
`define FUNCT3_BNE       3'b001
`define FUNCT3_BLT       3'b100
`define FUNCT3_BGE       3'b101
`define FUNCT3_BLTU      3'b110
`define FUNCT3_BGEU      3'b111

// For Load (I-Type)
`define FUNCT3_LB        3'b000
`define FUNCT3_LH        3'b001
`define FUNCT3_LW        3'b010
`define FUNCT3_LBU       3'b100
`define FUNCT3_LHU       3'b101

// For Store (S-Type)
`define FUNCT3_SB        3'b000
`define FUNCT3_SH        3'b001
`define FUNCT3_SW        3'b010

// =============================================================================
// 4. FUNCT7 CODES (Distinguishes ADD from SUB, SRL from SRA)
// =============================================================================
`define FUNCT7_NORMAL    7'b0000000 // ADD, SRL, etc.
`define FUNCT7_ALT       7'b0100000 // SUB, SRA (The "Alternate" version)
// =============================================================================
// 5. IMMEDIATE SELECTION CODES (Used by Control Unit -> ImmGen)
// =============================================================================
`define IMM_I   3'b000  // I-Type (ADDI, LW, JALR)
`define IMM_S   3'b001  // S-Type (SW)
`define IMM_B   3'b010  // B-Type (BEQ)
`define IMM_J   3'b011  // J-Type (JAL)
`define IMM_U   3'b100  // U-Type (LUI)

// -----------------------------------------------------------------------------
// VECTOR EXTENSION DEFINES (Custom RISC-V)
// -----------------------------------------------------------------------------

// =============================================================================
// 1. VECTOR OPCODE (Custom)
// =============================================================================
`define OPCODE_VECTOR 7'b1011011

// =============================================================================
// 2. VECTOR FUNCT3 (Instruction Category)
// =============================================================================
// Used in decode stage to route to correct sub-unit

`define VEC_ARITH     3'b000   // vadd, vsub, vmul
`define VEC_MEM       3'b001   // vld, vst
`define VEC_PERMUTE   3'b010   // slide, merge, broadcast, insert, extract
`define VEC_COMPARE   3'b011   // vcmpgt


// =============================================================================
// 3. VECTOR FUNCT7 (Operation Encoding)
// =============================================================================

// ---------- Arithmetic ----------
`define VADD   7'b0000000
`define VSUB   7'b0000001
`define VMUL   7'b0000010

// ---------- Memory ----------
`define VLD    7'b0001000
`define VST    7'b0001001

// ---------- Permutation / Manipulation ----------
`define VSLIDEUP    7'b0010000
`define VSLIDEDOWN  7'b0010001
`define VMERGE      7'b0010010
`define VBROADCAST  7'b0010011
`define VEXTRACT    7'b0010100
`define VINSERT     7'b0010101

// ---------- Compare ----------
`define VCMPGT      7'b0100000


// =============================================================================
// 4. INTERNAL VECTOR CONTROL SIGNALS (for control unit)
// =============================================================================

// These are NOT ISA fields, but internal signals sent to vector unit

`define VEC_OP_ADD        4'b0000
`define VEC_OP_SUB        4'b0001
`define VEC_OP_MUL        4'b0010
`define VEC_OP_CMPGT      4'b0011

`define VEC_OP_SLIDEUP    4'b0100
`define VEC_OP_SLIDEDOWN  4'b0101
`define VEC_OP_MERGE      4'b0110
`define VEC_OP_BROADCAST  4'b0111
`define VEC_OP_EXTRACT    4'b1000
`define VEC_OP_INSERT     4'b1001

`define VEC_OP_LOAD       4'b1010
`define VEC_OP_STORE      4'b1011


// =============================================================================
// 5. VECTOR PARAMETERS
// =============================================================================
`define VREG_WIDTH   128
`define VREG_LANES   4
`define LANE_WIDTH   32
`define VREG_COUNT   8


// =============================================================================
// 6. VECTOR ENABLE FLAG
// =============================================================================
`define VEC_ENABLE   1'b1
`define VEC_DISABLE  1'b0