# Custom 32-bit RISC-V (RV32I) Processor with 128-bit Vector Extension

## Overview
This repository contains the complete Verilog RTL design and simulation files for a custom 32-bit RISC-V processor. The core features a classic 5-stage pipeline (Fetch, Decode, Execute, Memory, Writeback) and a fully custom 128-bit Vector Processing Unit (VPU) designed for SIMD (Single Instruction, Multiple Data) parallel processing.

## System Block Diagram
The processor is built on a 5-stage pipeline with full hazard detection, data forwarding, and a dual-path execution stage for scalar and vector operations.

```mermaid
graph TD
    %% Core Pipeline Stages
    IF[Instruction Fetch] --> ID[Instruction Decode]
    ID --> EX[Execute Stage]
    EX --> MEM[Memory Access]
    MEM --> WB[Writeback Stage]

    %% Components inside Stages
    subgraph IF Stage
        PC[Program Counter] --> IMEM[(Instruction Memory)]
    end

    subgraph ID Stage
        CU[Control Unit]
        RF[(Scalar Reg File)]
        VRF[(Vector Reg File)]
        HDU[Hazard Detection Unit]
    end

    subgraph EX Stage
        ALU[Scalar ALU]
        VU[Vector Arithmetic Unit]
        FU[Forwarding Unit]
    end

    subgraph MEM Stage
        DMEM[(Data Memory)]
    end

    %% Connections
    IMEM --> ID
    CU -.-> ALU
    CU -.-> VU
    RF --> ALU
    VRF --> VU
    ALU --> DMEM
    VU --> DMEM
    DMEM --> WB
    ALU --> WB
    VU --> WB
    WB --> RF
    WB --> VRF
    
    %% Feedback & Hazards
    FU -.-> ALU
    HDU -.-> PC
```

## Instruction Set Architecture (ISA)
The control unit is designed to decode standard RV32I instructions alongside a custom Vector extension. All instructions are 32 bits wide.

### Standard RV32I Formats
| Type | 31 ... 25 | 24 ... 20 | 19 ... 15 | 14 ... 12 | 11 ... 7 | 6 ... 0 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **R-Type** | `funct7` | `rs2` | `rs1` | `funct3` | `rd` | `opcode` |
| **I-Type** | \-\-\-\-\-\-\-\-\-\- `imm[11:0]` \-\-\-\-\-\-\-\-\-\- | `rs1` | `funct3` | `rd` | `opcode` |
| **S-Type** | `imm[11:5]` | `rs2` | `rs1` | `funct3` | `imm[4:0]` | `opcode` |
| **B-Type** | `imm[12\|10:5]` | `rs2` | `rs1` | `funct3` | `imm[4:1\|11]`| `opcode` |
| **J-Type** | \-\-\-\-\-\-\-\-\-\- `imm[20\|10:1\|11\|19:12]` \-\-\-\-\-\-\-\-\-\- | `rd` | `opcode` |

### Custom Vector Extension (V-Type)
The processor supports 128-bit SIMD operations, processing four 32-bit elements in parallel.

1. Arithmetic & Logic Operations (funct3 = 000)
These instructions perform parallel operations on each of the four lanes simultaneously.

vadd: Vector Addition — vd[i] = vs1[i] + vs2[i]

vsub: Vector Subtraction — vd[i] = vs1[i] - vs2[i]

vmul: Vector Multiplication — vd[i] = vs1[i] * vs2[i] (Decoded/Ready for ALU implementation)

vand / vor / vxor: Parallel Bitwise Operations.

2. Vector Manipulation & Permutations (funct3 = 010)
These instructions allow for data movement across lanes and conditional merging.

vmerge: Conditional Vector Merge. Uses a mask to choose between elements of vs1 and vs2.

vslideup: Shifts vector elements toward higher indices.

vslidedown: Shifts vector elements toward lower indices.

vextract: Vector-to-Scalar crossover. Extracts a specific 32-bit lane from a 128-bit vector register and moves it to a scalar register.

3. Vector Memory Operations (funct3 = 011)
vld: Vector Load. Fetches a contiguous 128-bit block from memory into a vector register.

vst: Vector Store. Writes a 128-bit vector register to a contiguous memory address.

| Vector Op | 31 ... 25 (`funct7`) | 24 ... 20 (`vs2`) | 19 ... 15 (`vs1`) | 14 ... 12 (`funct3`) | 11 ... 7 (`vd`) | 6 ... 0 (`opcode`) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **VADD** | `0000000` | `vs2` addr | `vs1` addr | `000` (Arith) | `vd` addr | `1011011` |
| **VSUB** | `0100000` | `vs2` addr | `vs1` addr | `000` (Arith) | `vd` addr | `1011011` |
| **VLD** | \-\-\-\-\-\-\-\-\-\- `imm[11:0]` \-\-\-\-\-\-\-\-\-\- | `rs1` (Base) | `011` (Mem) | `vd` addr | `1011011` |

## Key Features
* **Pipelined Architecture:** Fully functional scalar datapath with internal register write-throughs to resolve back-to-back hazards.
* **Hazard Resolution:** * Custom Hazard Detection Unit (HDU) inserts pipeline bubbles and stalls the PC for load-use hazards.
  * Data Forwarding Unit handles EX-to-EX and MEM-to-EX data dependencies to maintain maximum throughput.
* **Control Flow:** Full support for Branching (`beq`) and Function Calls/Returns (`jal`, `jalr`) with precise pipeline flushing logic.
* **Custom Vector Processing Unit (VPU):**
  * 128-bit wide Vector Register File (vrf).
  * Vector ALU supporting parallel scalar processing.
  * Vector memory interfaces for 128-bit contiguous load/store operations.
## Unified Scalar-Vector Memory Architecture

A **Unified Banked Memory System** supports both **32-bit scalar** and **128-bit vector** operations using the same physical memory, avoiding separate hardware for each.

### 1. 128-bit Wide Datapath
- Memory is organized as **128-bit rows**
- **Vector Access (`vld`)**: Reads the full 128-bit row in one cycle
- **Scalar Access (`lw`)**: Reads one 32-bit word from the row using a lane-selection MUX

---

### 2. Four-Bank Physical Layout

| Bank | Lane | Bit Range |
|------|------|-----------|
| Bank 0 | Lane 0 | 31:0 |
| Bank 1 | Lane 1 | 63:32 |
| Bank 2 | Lane 2 | 95:64 |
| Bank 3 | Lane 3 | 127:96 |
#### Modes:
- **Vector Mode:** All four banks active
- **Scalar Mode:** Only one bank active (power efficient)
### 3. Addressing Logic
#### Scalar Instructions
`Addr[1:0]` selects the lane:
| Addr[1:0] | Lane | Bank |
|-----------|------|------|
| 00 | Lane 0 | Bank 0 |
| 01 | Lane 1 | Bank 1 |
| 10 | Lane 2 | Bank 2 |
| 11 | Lane 3 | Bank 3 |
#### Vector Instructions
- Ignore `Addr[1:0]`
- Require 128-bit aligned base address
- Fetch full row
## Benefits
- Shared scalar/vector memory
- Reduced hardware cost
- Single-cycle vector loads
- Efficient scalar access
- Lower power through selective bank activation
## Repository Structure
* `/src/`: Contains all Verilog RTL source files (Datapath, Control Unit, ALU, VPU, Pipeline Registers).
* `/sim/`: Contains Xilinx Vivado simulation testbenches, Memory models, and `assembly_program.mem` containing the hexadecimal machine code.

## Simulation
This project was designed and verified using **Xilinx Vivado**. To run the simulation:
1. Initialize a new Vivado project and load the `/src/` files as Design Sources.
2. Load the `/sim/` files as Simulation Sources.
3. Modify `assembly_program.mem` with your desired hexadecimal instructions.
4. Run the Behavioral Simulation.
