// Runs the same 512 samples through all three modes and compares with NumPy (build/golden.hex)
`timescale 1ns/1ps
module tb_dsp_unit;
    localparam N = 512;
    reg clk = 0, rst = 1, in_valid = 0;
    reg  [1:0] mode = 0;
    reg  signed [11:0] x_in = 0;
    wire ready, out_valid;
    wire signed [11:0] y_out;
    always #12.5 clk = ~clk;                            // 40 MHz
    dsp_unit dut (.clk(clk), .rst(rst), .mode(mode), .in_valid(in_valid), .x_in(x_in),
                  .ready(ready), .out_valid(out_valid), .y_out(y_out));

    reg [11:0] x [0:N-1];
    reg [11:0] gold [0:3*N-1];
    integer m, n, fo, bad, cyc;
`ifndef VCD
`define VCD "build/dsp_unit.vcd"
`endif
`ifndef DUMP_DEPTH
`define DUMP_DEPTH 0
`endif
    initial begin
        $readmemh("build/x.hex", x);
        $readmemh("build/golden.hex", gold);
        $dumpfile(`VCD); $dumpvars(`DUMP_DEPTH, tb_dsp_unit);
        fo = $fopen("build/y_rtl.hex", "w");
        for (m = 0; m < 3; m = m + 1) begin
            @(negedge clk) rst = 1;                     // clear the sample memory between modes
            repeat (2) @(negedge clk);
            rst = 0;  mode = m;  bad = 0;
            for (n = 0; n < N; n = n + 1) begin
                x_in = x[n];  in_valid = 1;
                @(negedge clk) in_valid = 0;
                for (cyc = 1; !out_valid && cyc < 100; cyc = cyc + 1) @(negedge clk);
                if (y_out !== gold[m*N+n]) bad = bad + 1;
                $fwrite(fo, "%h\n", y_out);
            end
            if (bad == 0) $display("PASS  mode %0d: all %0d outputs match NumPy (%0d clock cycles per sample)", m, N, cyc);
            else          $display("FAIL  mode %0d: %0d of %0d outputs differ", m, bad, N);
        end
        $finish(0);
    end
endmodule
