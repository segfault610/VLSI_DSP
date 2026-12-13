// ============================================================================
//  Module 04 - A small DSP unit: one MAC runs a low-, band- or high-pass filter
//
//      y[n] = sum_k  h[k] * x[n-k]        31 taps, 12-bit samples and coefficients
//
//   x_in ─►[ sample memory: 31 x 12 bit ]───►[a_r]─┐
//                        ▲                         ├─►( MAC )──►( round + saturate )─► y_out
//                        k (counter)               │
//                        ▼                         │
//   mode ─►[ coefficient ROM: 3 x 31 x 12 ]──►[b_r]─┘
//
//   a_r and b_r are pipeline registers: reading the memories and multiplying
//   get one clock cycle each (the same idea as mac_pipe in Module 03).
//
//   The FSM is one counter:   IDLE ─in_valid─► RUN k = 0 ... 30 ─► LAST ─► OUT ─► IDLE
//   Cost: 1 multiplier instead of 31.   Price: 34 clock cycles per sample.
//   At 40 MHz that is 1.2 million samples/s, about 25x more than 48 kHz audio needs.
//
//   mode: 0 = low-pass   1 = band-pass   2 = high-pass   (sampled with in_valid)
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
module dsp_unit (
    input  wire               clk,
    input  wire               rst,          // synchronous, active high
    input  wire        [1:0]  mode,
    input  wire               in_valid,     // accepted only while ready = 1
    input  wire signed [11:0] x_in,
    output wire               ready,
    output reg                out_valid,    // high for one cycle
    output reg  signed [11:0] y_out
);
    `include "coeffs.vh"                    // localparam NTAPS + function coeff(mode, k)

    localparam IDLE = 2'd0, RUN = 2'd1, LAST = 2'd2, OUT = 2'd3;
    reg [1:0] state, mode_r;
    reg [4:0] k;
    assign ready = (state == IDLE);

    // ---------------- sample memory: x[0] is the newest sample ----------------
    reg signed [11:0] x [0:NTAPS-1];
    integer i;
    always @(posedge clk) begin
        if (rst) for (i = 0; i < NTAPS; i = i + 1) x[i] <= 0;
        else if (ready && in_valid) begin
            x[0] <= x_in;
            for (i = 1; i < NTAPS; i = i + 1) x[i] <= x[i-1];
        end
    end

    // ---------------- control: which tap is being computed --------------------
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;  k <= 0;  mode_r <= 0;
        end else case (state)
            IDLE:    if (in_valid) begin state <= RUN;  k <= 0;  mode_r <= mode; end
            RUN:     if (k == NTAPS-1) state <= LAST;  else k <= k + 1'b1;
            LAST:    state <= OUT;          // the last product is being added
            default: state <= IDLE;
        endcase
    end

    // ---------------- datapath: the MAC from Module 03 ------------------------
    reg  signed [11:0] a_r, b_r;
    reg                en_r, start_r;
    always @(posedge clk) begin
        if (rst) begin a_r <= 0;  b_r <= 0;  en_r <= 1'b0;  start_r <= 1'b0; end
        else begin
            a_r  <= x[k];            b_r     <= coeff(mode_r, k);
            en_r <= (state == RUN);  start_r <= (k == 0);
        end
    end

    wire signed [28:0] acc;                 // 12 + 12 + 5 guard bits (31 <= 2^5)
    wire signed [11:0] y;
    mac #(.AW(12), .BW(12), .GUARD(5)) u_mac (
        .clk(clk), .rst(rst), .en(en_r), .start(start_r),
        .a(a_r), .b(b_r), .acc(acc));
    round_sat #(.IW(29), .OW(12), .SHIFT(11)) u_rs (.in(acc), .out(y));

    always @(posedge clk) begin
        if (rst) begin out_valid <= 1'b0;  y_out <= 0; end
        else begin
            out_valid <= (state == OUT);
            if (state == OUT) y_out <= y;
        end
    end
endmodule
`default_nettype wire
