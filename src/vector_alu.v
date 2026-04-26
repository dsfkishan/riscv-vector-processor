`timescale 1ns / 1ps
`include "defines.vh"

module vector_alu #(
    parameter VREG_WIDTH = `VREG_WIDTH,
    parameter LANE_WIDTH = `LANE_WIDTH,
    parameter LANES      = `VREG_LANES
)(
    input  wire [VREG_WIDTH-1:0] a,      
    input  wire [VREG_WIDTH-1:0] b,      
    input  wire [6:0]            vec_op, 
    output reg  [VREG_WIDTH-1:0] result
);

    wire [LANE_WIDTH-1:0] a_lane [0:LANES-1];
    wire [LANE_WIDTH-1:0] b_lane [0:LANES-1];
    reg  [LANE_WIDTH-1:0] r_lane [0:LANES-1];

    genvar i;
    generate
        for (i = 0; i < LANES; i = i + 1) begin : LANE_SPLIT
            assign a_lane[i] = a[(i*LANE_WIDTH) +: LANE_WIDTH];
            assign b_lane[i] = b[(i*LANE_WIDTH) +: LANE_WIDTH];
        end
    endgenerate

    integer j;
    always @(*) begin
        for (j = 0; j < LANES; j = j + 1) r_lane[j] = {LANE_WIDTH{1'b0}};

        case (vec_op)
            `VADD: begin 
                for (j = 0; j < LANES; j = j + 1) r_lane[j] = a_lane[j] + b_lane[j];
            end
            `VSUB: begin
                for (j = 0; j < LANES; j = j + 1) r_lane[j] = a_lane[j] - b_lane[j];
            end
            `VMUL: begin
                for (j = 0; j < LANES; j = j + 1) r_lane[j] = a_lane[j] * b_lane[j];
            end
            `VCMPGT: begin
                for (j = 0; j < LANES; j = j + 1) r_lane[j] = ($signed(a_lane[j]) > $signed(b_lane[j])) ? 32'd1 : 32'd0;
            end
            default: begin end
        endcase
    end

    always @(*) begin
        for (j = 0; j < LANES; j = j + 1) result[(j*LANE_WIDTH) +: LANE_WIDTH] = r_lane[j];
    end
endmodule