// Exhaustive test of mult_array: every 8-bit x 8-bit pair (65 536 products) against "*"
// Also dumps a compact waveform (build/mult.vcd) of representative signed corner cases for GTKWave.
`timescale 1ns/1ps
module tb_mult;
    reg  signed [7:0]  a = 0, b = 0;
    wire signed [15:0] p;
    wire signed [15:0] expected = a * b;
    wire               err      = (p !== expected);
    integer i, j, bad = 0;
    mult_array #(.AW(8), .BW(8)) dut (.a(a), .b(b), .p(p));

    task show;
        input signed [7:0] va, vb;
        begin
            a = va; b = vb; #10;
        end
    endtask

    initial begin
        // Compact GTKWave showcase: positive/negative combinations and signed extremes
        $dumpfile("build/mult.vcd");
        $dumpvars(0, tb_mult);
        show(   0,    0);
        show(   3,    5);
        show(  -5,    3);
        show(   5,   -3);
        show(  -5,   -3);
        show(  42,   19);
        show(  42,  -19);
        show( -42,   19);
        show( -42,  -19);
        show( 127,  127);
        show( 127, -128);
        show(-128,  127);
        show(-128, -128);
        show(  -1,   -1);
        show(  -1,  127);
        show( 127,   -1);
        $dumpoff;

        // Exhaustive check of all 65,536 signed 8x8 products
        for (i = -128; i < 128; i = i + 1)
            for (j = -128; j < 128; j = j + 1) begin
                a = i; b = j; #1;
                if (p !== i * j) begin
                    if (bad < 5) $display("   %0d * %0d = %0d, got %0d", i, j, i * j, p);
                    bad = bad + 1;
                end
            end
        if (bad == 0) $display("PASS  mult_array: all 65536 products correct");
        else          $display("FAIL  mult_array: %0d of 65536 products wrong (look at the sign of b)", bad);
        $finish(0);
    end
endmodule
