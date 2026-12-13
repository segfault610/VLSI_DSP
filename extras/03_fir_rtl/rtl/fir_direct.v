// ============================================================================
//  Module 03 - Direct-form FIR filter          y[n] = sum_k h[k] * x[n-k]
//
//      x_in ──►[z^-1]──►[z^-1]──► ... ──►[z^-1]        tapped delay line
//               │ x[0]   │ x[1]              │ x[N-1]
//              (×h0)    (×h1)              (×hN-1)     constant multipliers
//               └────────┴──────(+)──────────┘         adder chain
//                                │
//                             [ reg ] ──► y_out
//
//  Sizes + coefficients come from vectors/fir_coeffs.vh (generated in Module 02).
//  Latency: 2 clock cycles (delay-line register + output register).
//  >>> YOUR TASK: fill in the two TODO blocks.  Stuck? see solutions/fir_direct.v
// ============================================================================
`timescale 1ns/1ps
`include "fir_coeffs.vh"

module fir_direct #(
    parameter NTAPS = `FIR_NTAPS,           // number of taps
    parameter DW    = `FIR_DW,              // input sample width   (Q0.DW-1)
    parameter CW    = `FIR_CW,              // coefficient width    (Q0.CW-1)
    parameter OW    = `FIR_OW,              // full-precision output width
    parameter [NTAPS*CW-1:0] COEFFS = `FIR_COEFFS   // h[k] = COEFFS[k*CW +: CW]
) (
    input  wire                 clk,
    input  wire                 rst,        // synchronous, active high
    input  wire                 in_valid,   // a new sample is present on x_in
    input  wire signed [DW-1:0] x_in,
    output reg                  out_valid,
    output reg  signed [OW-1:0] y_out
);
    // ---------------- tapped delay line: x[0] = newest sample -----------------
    reg signed [DW-1:0] x [0:NTAPS-1];
    reg                 x_valid;
    integer k, j;          // separate loop variables per always-block

    always @(posedge clk) begin
        if (rst) begin
            for (k = 0; k < NTAPS; k = k + 1) x[k] <= 0;
            x_valid <= 1'b0;
        end else begin
            x_valid <= in_valid;
            if (in_valid) begin
                // TODO 1: shift the delay line: newest sample into x[0], x[k] <= x[k-1]
                //         (hint: one assignment + one for-loop)

            end
        end
    end

    // ---------------- multiply-accumulate (combinational) ---------------------
    reg signed [OW-1:0] acc;
    always @(*) begin
        acc = 0;
        // TODO 2: acc = sum over j of  x[j] * h[j]   (use loop variable j)
        //         h[j] is  $signed(COEFFS[j*CW +: CW])

    end

    // ---------------- output register -----------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            out_valid <= 1'b0;
            y_out     <= 0;
        end else begin
            out_valid <= x_valid;
            if (x_valid) y_out <= acc;
        end
    end
endmodule
