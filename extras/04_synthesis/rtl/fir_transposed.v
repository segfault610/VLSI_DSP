// ============================================================================
//  Module 04 - Transposed-form FIR  (same y[n], different hardware!)
//
//            x_in ──┬──────────┬──────────┬───── ... ───┐
//                 (×h0)      (×h1)      (×h2)        (×hN-1)
//                   │          │          │             │
//   y_out ◄─[reg]◄─(+)◄─[r1]◄─(+)◄─[r2]◄─(+)◄─ ... ◄─[rN-1]
//
//  * every multiplier sees the CURRENT input (broadcast) -> no input delay line
//  * the registers sit between the adders -> critical path = 1 multiplier + 1 adder,
//    independent of the number of taps (direct form: 1 multiplier + N-1 adders)
//  Latency: 1 clock cycle
// ============================================================================
`timescale 1ns/1ps
`include "fir_coeffs.vh"

module fir_transposed #(
    parameter NTAPS = `FIR_NTAPS,
    parameter DW    = `FIR_DW,
    parameter CW    = `FIR_CW,
    parameter OW    = `FIR_OW,
    parameter [NTAPS*CW-1:0] COEFFS = `FIR_COEFFS
) (
    input  wire                 clk,
    input  wire                 rst,
    input  wire                 in_valid,
    input  wire signed [DW-1:0] x_in,
    output reg                  out_valid,
    output reg  signed [OW-1:0] y_out
);
    reg signed [OW-1:0] r [1:NTAPS-1];          // partial-sum registers
    integer k;

    always @(posedge clk) begin
        if (rst) begin
            for (k = 1; k < NTAPS; k = k + 1) r[k] <= 0;
            out_valid <= 1'b0;
            y_out     <= 0;
        end else begin
            out_valid <= in_valid;
            if (in_valid) begin
                y_out <= x_in * $signed(COEFFS[0 +: CW]) + r[1];
                for (k = 1; k < NTAPS-1; k = k + 1)
                    r[k] <= x_in * $signed(COEFFS[k*CW +: CW]) + r[k+1];
                r[NTAPS-1] <= x_in * $signed(COEFFS[(NTAPS-1)*CW +: CW]);
            end
        end
    end
endmodule
