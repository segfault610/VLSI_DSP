// Five runs (normal, plus extreme Q/R and rail-to-rail input) compared with NumPy
`timescale 1ns/1ps
`include "build/params.vh"
module tb_kalman;
    reg clk = 0, rst = 1, in_valid = 0;
    reg signed [11:0] z = 0;
    reg [12:0] q = 0, r = 1;
    wire ready, out_valid;
    wire signed [15:0] x;
    wire [14:0] k;
    always #15 clk = ~clk;                              // 33 MHz
    kalman1d dut (.clk(clk), .rst(rst), .q(q), .r(r), .in_valid(in_valid), .z(z),
                  .ready(ready), .out_valid(out_valid), .x(x), .k(k));

    reg [11:0] zm [0:`NZ-1];
    reg [27:0] qr [0:`NZ-1];
    reg [3:0]  fresh [0:`NZ-1];                         // 1 = first sample of a run: reset first
    reg [31:0] gold [0:`NZ-1];
    integer n, fo, bad = 0, cyc;
`ifndef VCD
`define VCD "build/kalman.vcd"
`endif
`ifndef DUMP_DEPTH
`define DUMP_DEPTH 0
`endif
    initial begin
        $readmemh("build/z.hex", zm);       $readmemh("build/qr.hex", qr);
        $readmemh("build/new.hex", fresh);  $readmemh("build/golden.hex", gold);
        $dumpfile(`VCD); $dumpvars(`DUMP_DEPTH, tb_kalman);
        fo = $fopen("build/xk_rtl.hex", "w");
        @(negedge clk);
        for (n = 0; n < `NZ; n = n + 1) begin
            if (fresh[n][0]) begin rst = 1; repeat (2) @(negedge clk); rst = 0; end
            {q, r} = qr[n][25:0];  z = zm[n];  in_valid = 1;
            @(negedge clk) in_valid = 0;
            for (cyc = 1; !out_valid && cyc < 100; cyc = cyc + 1) @(negedge clk);
            if ({x, k} !== gold[n][30:0]) begin
                if (bad < 5) $display("   sample %0d: x = %0d, k = %0d", n, x, k);
                bad = bad + 1;
            end
            $fwrite(fo, "%h\n", {x[15], x, k});     // 32 bits, sign kept
        end
        if (bad == 0) $display("PASS  all %0d estimates and gains match NumPy (%0d clock cycles each)", `NZ, cyc);
        else          $display("FAIL  %0d of %0d differ", bad, `NZ);
        $finish(0);
    end
endmodule
