// ============================================================================
//  Testbench for mac and mac_pipe (choose with -DDUT=... -DLAT=...).
//  Every line of build/stim.hex is one clock cycle: {start, en, a, b}.
//  build/golden.hex holds the accumulator NumPy expects after that cycle.
// ============================================================================
`timescale 1ns/1ps
`include "build/params.vh"
module tb_mac;
    reg  clk = 0, rst = 1, en = 0, start = 0;
    reg  signed [11:0] a = 0, b = 0;
    wire signed [31:0] acc;
    wire signed [11:0] y;                                  // rounded + saturated result

    always #5 clk = ~clk;                                  // 100 MHz
    `DUT dut (.clk(clk), .rst(rst), .en(en), .start(start), .a(a), .b(b), .acc(acc));   // default: 12 x 12 + 8 guard bits
    round_sat #(.IW(32), .OW(12), .SHIFT(11)) rs (.in(acc), .out(y));

    reg [25:0] stim [0:`NCYC-1];
    reg [43:0] gold [0:`NCYC-1];                           // {acc, y}
    integer n, bad = 0;
`ifndef VCD
`define VCD "build/mac.vcd"
`endif
`ifndef DUMP_DEPTH
`define DUMP_DEPTH 0
`endif
    initial begin
        $readmemh("build/stim.hex", stim);
        $readmemh("build/golden.hex", gold);
        $dumpfile(`VCD); $dumpvars(`DUMP_DEPTH, tb_mac);
        repeat (3) @(posedge clk);
        @(negedge clk) rst = 0;
        for (n = 0; n < `NCYC + `LAT; n = n + 1) begin     // drive and check on negedge: no races
            if (n >= `LAT && {acc, y} !== gold[n-`LAT]) begin
                if (bad < 5) $display("   cycle %0d: acc = %0d, NumPy expects %0d", n-`LAT, acc,
                                      $signed(gold[n-`LAT][43:12]));
                bad = bad + 1;
            end
            if (n < `NCYC) {start, en, a, b} = stim[n]; else en = 0;
            @(negedge clk);
        end
        if (bad == 0) $display("PASS  accumulator and rounded output match NumPy in all %0d cycles", `NCYC);
        else          $display("FAIL  %0d of %0d cycles differ", bad, `NCYC);
        $finish(0);
    end
endmodule
