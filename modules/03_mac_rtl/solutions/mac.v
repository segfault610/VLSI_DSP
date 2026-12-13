// ============================================================================
//  Step 2 - The multiply-accumulate unit          acc <= acc + a * b
//
//     a ──┐                 start
//         (×)── p ──►(+)──►[mux]──►[ acc reg ]──┬──► acc
//     b ──┘           ▲                         │
//                     └─────────────────────────┘
//
//   en    = 1 : this clock cycle carries a valid (a, b) pair
//   start = 1 : first pair of a new sum, so load p instead of adding to the old sum
//
//  Width: one product needs AW+BW bits. Adding N products needs ceil(log2 N) more
//  (the GUARD bits), so the sum can never overflow for N <= 2^GUARD.
//  Latency: 1 clock cycle.   Critical path: multiplier + adder.
// ============================================================================
`timescale 1ns/1ps
module mac #(
    parameter AW    = 12,
    parameter BW    = 12,
    parameter GUARD = 8
) (
    input  wire                          clk,
    input  wire                          rst,      // synchronous, active high
    input  wire                          en,
    input  wire                          start,
    input  wire signed [AW-1:0]          a,
    input  wire signed [BW-1:0]          b,
    output reg  signed [AW+BW+GUARD-1:0] acc
);
    wire signed [AW+BW-1:0] p = a * b;             // synthesis picks a fast multiplier

    always @(posedge clk) begin
        if (rst)     acc <= 0;
        else if (en) acc <= start ? p : acc + p;   // p is signed: sign-extended automatically
    end
endmodule
