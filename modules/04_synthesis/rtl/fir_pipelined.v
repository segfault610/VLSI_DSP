// ============================================================================
//  Module 04 - CHALLENGE: pipelined direct-form FIR
//
//  Start from the direct form (Module 03) and insert ONE register stage between the
//  multipliers and the adder chain:
//
//     x[k] ──(×h_k)──►[ p[k] reg ]──► (+ chain) ──►[ y_out reg ]
//
//  Critical path drops from  T_mult + T_addchain  to  max(T_mult, T_addchain).
//  Cost: NTAPS extra (DW+CW)-bit registers and +1 cycle latency.
//  Latency: 3 clock cycles   (delay line -> product regs -> output reg)
//  >>> TODO: complete the product register stage and the valid pipeline.
//      Then:  make verify  &&  make compare     Stuck? solutions/fir_pipelined.v
// ============================================================================
`timescale 1ns/1ps
`include "fir_coeffs.vh"

module fir_pipelined #(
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
    reg signed [DW-1:0]    x [0:NTAPS-1];       // delay line   (stage 1)
    reg signed [DW+CW-1:0] p [0:NTAPS-1];       // products     (stage 2)
    reg                    x_valid, p_valid;
    reg signed [OW-1:0]    acc;
    integer k, j;

    // stage 1: delay line (same as Module 03)
    always @(posedge clk) begin
        if (rst) begin
            for (k = 0; k < NTAPS; k = k + 1) x[k] <= 0;
            x_valid <= 1'b0;
        end else begin
            x_valid <= in_valid;
            if (in_valid) begin
                x[0] <= x_in;
                for (k = 1; k < NTAPS; k = k + 1) x[k] <= x[k-1];
            end
        end
    end

    // stage 2: registered products
    always @(posedge clk) begin
        if (rst) begin
            for (j = 0; j < NTAPS; j = j + 1) p[j] <= 0;
            p_valid <= 1'b0;
        end else begin
            // TODO: p_valid follows x_valid; when x_valid, p[j] <= x[j] * h[j] for every j

        end
    end

    // stage 3: add the registered products, register the result
    always @(*) begin
        acc = 0;
        for (j = 0; j < NTAPS; j = j + 1) acc = acc + p[j];
    end

    always @(posedge clk) begin
        if (rst) begin
            out_valid <= 1'b0;
            y_out     <= 0;
        end else begin
            out_valid <= p_valid;
            if (p_valid) y_out <= acc;
        end
    end
endmodule
