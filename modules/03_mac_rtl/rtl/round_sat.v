// ============================================================================
//  Step 4 - Back to a short word: round, then saturate      (combinational)
//
//   in  : wide accumulator with SHIFT extra fractional bits
//   out : in / 2^SHIFT, rounded to nearest, clipped to the OW-bit range
//
//   Just dropping the low bits would always round down (a DC offset).
//   Just dropping the high bits would WRAP: a loud positive peak turns negative.
// ============================================================================
`timescale 1ns/1ps
module round_sat #(
    parameter IW    = 32,
    parameter OW    = 12,
    parameter SHIFT = 11
) (
    input  wire signed [IW-1:0] in,
    output wire signed [OW-1:0] out
);
    localparam signed [IW:0] HALF = 1 <<< (SHIFT-1);
    localparam signed [IW:0] MAX  = (1 <<< (OW-1)) - 1;
    localparam signed [IW:0] MIN  = -(1 <<< (OW-1));

    wire signed [IW:0] sum = in + HALF;            // +1/2 LSB, then floor = round to nearest
    wire signed [IW:0] r   = sum >>> SHIFT;

    assign out = (r > MAX) ? MAX[OW-1:0] :
                 (r < MIN) ? MIN[OW-1:0] : r[OW-1:0];
endmodule
