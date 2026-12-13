// ============================================================================
//  Step 3 - Pipelined MAC: one register between the multiplier and the adder
//
//     a,b ──►(×)──►[ p_r reg ]──►(+)──►[ acc reg ]──► acc
//     en ─────────►[ en_r ]───────┘  control signals are delayed WITH the data
//     start ──────►[ start_r ]
//
//  Critical path: max(multiplier, adder) instead of multiplier + adder.
//  Still one (a, b) pair per clock. Cost: AW+BW+2 flip-flops and +1 cycle latency.
//  Latency: 2 clock cycles.
// ============================================================================
`timescale 1ns/1ps
module mac_pipe #(
    parameter AW    = 12,
    parameter BW    = 12,
    parameter GUARD = 8
) (
    input  wire                          clk,
    input  wire                          rst,
    input  wire                          en,
    input  wire                          start,
    input  wire signed [AW-1:0]          a,
    input  wire signed [BW-1:0]          b,
    output reg  signed [AW+BW+GUARD-1:0] acc
);
    reg signed [AW+BW-1:0] p_r;
    reg                    en_r, start_r;

    always @(posedge clk) begin                    // stage 1: multiply
        if (rst) begin
            p_r <= 0;  en_r <= 1'b0;  start_r <= 1'b0;
        end else begin
            p_r <= a * b;  en_r <= en;  start_r <= start;
        end
    end

    always @(posedge clk) begin                    // stage 2: accumulate
        if (rst)       acc <= 0;
        else if (en_r) acc <= start_r ? p_r : acc + p_r;
    end
endmodule
