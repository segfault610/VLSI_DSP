// ============================================================================
//  Testbench for every FIR variant in this course (direct, transposed, pipelined).
//  - streams vectors/x.hex into the DUT, one sample per clock
//  - logs every valid output to build/y_rtl.hex
//  The DUT module name is chosen at compile time:  iverilog -DDUT=fir_transposed ...
//  Latency does not matter: only outputs with out_valid=1 are logged, in order.
// ============================================================================
`timescale 1ns/1ps
`include "fir_coeffs.vh"
`ifndef DUT
  `define DUT fir_direct
`endif

module tb_fir;
    reg                          clk = 1'b0, rst = 1'b1, in_valid = 1'b0;
    reg  signed [`FIR_DW-1:0]    x_in = 0;
    wire                         out_valid;
    wire signed [`FIR_OW-1:0]    y_out;

    always #5 clk = ~clk;                       // 100 MHz clock

    `DUT dut (.clk(clk), .rst(rst), .in_valid(in_valid), .x_in(x_in),
              .out_valid(out_valid), .y_out(y_out));

    reg [`FIR_DW-1:0] xmem [0:`FIR_NSAMP-1];
    integer n, fo, nout = 0;

    initial begin
        $readmemh("vectors/x.hex", xmem);
        $dumpfile("build/fir.vcd");
        $dumpvars(0, tb_fir);
        fo = $fopen("build/y_rtl.hex", "w");

        repeat (3) @(posedge clk);
        @(negedge clk) rst = 1'b0;
        for (n = 0; n < `FIR_NSAMP; n = n + 1) begin      // drive on negedge -> no races
            @(negedge clk);
            in_valid = 1'b1;
            x_in     = xmem[n];
        end
        @(negedge clk) in_valid = 1'b0;
        repeat (20) @(posedge clk);                       // flush the pipeline
        $fclose(fo);
        $display("tb_fir: inputs=%0d  outputs=%0d", `FIR_NSAMP, nout);
        $finish;
    end

    always @(posedge clk) if (out_valid) begin
        $fwrite(fo, "%h\n", y_out);
        nout = nout + 1;
    end
endmodule
