// Exhaustive test of mult_array: every 8-bit x 8-bit pair (65 536 products) against "*"
`timescale 1ns/1ps
module tb_mult;
    reg  signed [7:0]  a, b;
    wire signed [15:0] p;
    integer i, j, bad = 0;
    mult_array #(.AW(8), .BW(8)) dut (.a(a), .b(b), .p(p));
    initial begin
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
