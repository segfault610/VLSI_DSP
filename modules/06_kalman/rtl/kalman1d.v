// ============================================================================
//  Module 06 - Scalar Kalman filter, built around the MAC from Module 03
//
//   For every noisy measurement z:                          operation   cycles
//     1. predict   Pp = P + Q                               adder         -
//     2. gain      K  = Pp / (Pp + R)                       divider      15
//     3. update    x  = x*1  + K*(z - x)                    MAC x 2       2
//     4. update    P  = Pp*1 - K*Pp                         MAC x 2       2
//
//   Number formats
//     z     12-bit signed  Q0.11      measurement
//     x     16-bit signed  Q0.15      estimate (4 extra bits: it is an average)
//     K     0 ... 1.0 stored as 0 ... 2^14
//     P,Q,R unsigned integers in one common unit (only their RATIO matters).
//           Allowed: 1 <= R <= 8191 and Q <= 8191, so that Pp + R always fits.
//   Throughput: one measurement every 21 clock cycles.
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
module kalman1d #(
    parameter P0 = 8191                      // "I know nothing yet": large start variance
) (
    input  wire               clk,
    input  wire               rst,           // synchronous, active high
    input  wire        [12:0] q,             // how much the true value moves per step
    input  wire        [12:0] r,             // how noisy the sensor is
    input  wire               in_valid,      // accepted only while ready = 1
    input  wire signed [11:0] z,
    output wire               ready,
    output reg                out_valid,
    output reg  signed [15:0] x,
    output reg         [14:0] k              // the gain, so you can watch it settle
);
    localparam signed [15:0] ONE = 16'sd16384;           // 1.0 in the format of K

    localparam IDLE = 3'd0, DIV = 3'd1, X1 = 3'd2, X2 = 3'd3, P1 = 3'd4, P2 = 3'd5, DONE = 3'd6;
    reg [2:0] state;
    reg [3:0] cnt;
    assign ready = (state == IDLE);

    reg  signed [11:0] z_r;
    reg         [13:0] p, pp;                            // P, and the predicted P
    wire signed [16:0] err = {z_r[11], z_r, 4'b0} - {x[15], x};     // z - x, z aligned to Q0.15

    // ---------------- serial divider: one quotient bit per clock --------------
    reg  [15:0] rem;
    wire [15:0] den = pp + r;
    wire        fits = (rem >= den);
    wire [15:0] rem_next = fits ? rem - den : rem;

    // ---------------- one MAC, four uses --------------------------------------
    reg  signed [16:0] a;
    reg  signed [15:0] b;
    always @(*) case (state)
        X1:      begin a = x;                 b = ONE; end              // acc  = x * 1
        X2:      begin a = err;               b = $signed({1'b0, k}); end   // acc += e * K
        P1:      begin a = $signed({3'b0, pp}); b = ONE; end            // acc  = Pp * 1
        default: begin a = $signed({3'b0, pp}); b = -$signed({1'b0, k}); end // acc -= Pp * K
    endcase

    wire               en    = (state == X1) || (state == X2) || (state == P1) || (state == P2);
    wire               start = (state == X1) || (state == P1);
    wire signed [33:0] acc;
    wire signed [15:0] res;
    mac #(.AW(17), .BW(16), .GUARD(1)) u_mac (
        .clk(clk), .rst(rst), .en(en), .start(start), .a(a), .b(b), .acc(acc));
    round_sat #(.IW(34), .OW(16), .SHIFT(14)) u_rs (.in(acc), .out(res));

    // ---------------- control -------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;  out_valid <= 1'b0;  cnt <= 0;
            x <= 0;  p <= P0;  pp <= 0;  k <= 0;  z_r <= 0;  rem <= 0;
        end else begin
            out_valid <= 1'b0;
            case (state)
                IDLE: if (in_valid) begin
                    z_r <= z;
                    pp  <= p + q;                        // predict
                    rem <= p + q;
                    cnt <= 0;
                    state <= DIV;
                end
                DIV: begin                               // long division, MSB first
                    k   <= {k[13:0], fits};
                    rem <= rem_next << 1;
                    cnt <= cnt + 1'b1;
                    if (cnt == 4'd14) state <= X1;
                end
                X1: state <= X2;
                X2: state <= P1;
                P1: begin x <= res; state <= P2; end     // acc now holds x + K*e
                P2: state <= DONE;
                default: begin                           // acc now holds Pp - K*Pp
                    p <= res[13:0];
                    out_valid <= 1'b1;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule
`default_nettype wire
