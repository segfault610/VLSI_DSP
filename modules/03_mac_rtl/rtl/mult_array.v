// ============================================================================
//  Step 1 - What is inside "a * b"?   A signed multiplier from AND gates + adders
//
//            1 0 1 1   a = -5                  partial product i = b[i] ? a : 0,
//          x 0 0 1 1   b =  3                  shifted left by i bits
//          ---------
//    1 1 1 1 1 0 1 1   b[0] -> + (a << 0)
//    1 1 1 1 0 1 1     b[1] -> + (a << 1)
//    0 0 0 0 0 0       b[2] -> + 0
//    0 0 0 0 0         b[3] -> - 0             the SIGN bit has weight -2^(BW-1):
//    ---------------                           this one row is SUBTRACTED
//    1 1 1 1 0 0 0 1   = -15
// ============================================================================
`timescale 1ns/1ps
module mult_array #(
    parameter AW = 12,
    parameter BW = 12
) (
    input  wire signed [AW-1:0]    a,
    input  wire signed [BW-1:0]    b,
    output reg  signed [AW+BW-1:0] p
);
    wire signed [AW+BW-1:0] a_ext = a;      // sign-extend a to the full product width
    integer i;

    always @(*) begin
        p = 0;
        // rows 0 .. BW-2: add (a << i) when b[i] is 1
        for (i = 0; i < BW-1; i = i + 1)
            if (b[i]) p = p + (a_ext <<< i);
        // TODO 1: the last row belongs to the SIGN bit b[BW-1].
        //         When that bit is 1, SUBTRACT (a_ext <<< (BW-1))

    end
endmodule
