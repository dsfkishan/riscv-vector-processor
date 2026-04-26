`timescale 1ns / 1ps
`include "defines.vh"

module vector_permute #(
    parameter VREG_WIDTH = `VREG_WIDTH,
    parameter LANE_WIDTH = `LANE_WIDTH,
    parameter LANES      = `VREG_LANES
)(
    input  wire [VREG_WIDTH-1:0] vs1,
    input  wire [VREG_WIDTH-1:0] vs2,
    input  wire [6:0]            vec_op, 
    
    input  wire [31:0]           imm,
    input  wire [LANE_WIDTH-1:0] scalar_in,
    
    output reg  [VREG_WIDTH-1:0] result,
    output reg  [LANE_WIDTH-1:0] scalar_out
);

    wire [1:0] shift = imm[1:0];

    wire [LANE_WIDTH-1:0] lane1 [0:LANES-1];
    wire [LANE_WIDTH-1:0] lane2 [0:LANES-1];
    reg  [LANE_WIDTH-1:0] out_lane [0:LANES-1];

    genvar i;
    generate
        for (i = 0; i < LANES; i = i + 1) begin : SPLIT
            assign lane1[i] = vs1[(i*LANE_WIDTH) +: LANE_WIDTH];
            assign lane2[i] = vs2[(i*LANE_WIDTH) +: LANE_WIDTH];
        end
    endgenerate

    integer j;
    always @(*) begin
        for (j = 0; j < LANES; j = j + 1) out_lane[j] = {LANE_WIDTH{1'b0}};
        scalar_out = {LANE_WIDTH{1'b0}};

        case (vec_op)
            `VSLIDEUP: begin 
                for (j = 0; j < LANES; j = j + 1) begin
                    if (j >= shift) out_lane[j] = lane1[j - shift];
                end
            end
            `VSLIDEDOWN: begin
                for (j = 0; j < LANES; j = j + 1) begin
                    if ((j + shift) < LANES) out_lane[j] = lane1[j + shift];
                end
            end
            `VMERGE: begin
                for (j = 0; j < LANES; j = j + 1) out_lane[j] = lane2[j][0] ? lane1[j] : lane2[j];
            end
            `VBROADCAST: begin
                for (j = 0; j < LANES; j = j + 1) out_lane[j] = scalar_in;
            end
            `VEXTRACT: begin
                scalar_out = lane1[shift];
            end
            `VINSERT: begin
                for (j = 0; j < LANES; j = j + 1) out_lane[j] = (j == shift) ? scalar_in : lane1[j];
            end
            default: begin end
        endcase
    end

    always @(*) begin
        for (j = 0; j < LANES; j = j + 1) result[(j*LANE_WIDTH) +: LANE_WIDTH] = out_lane[j];
    end
endmodule