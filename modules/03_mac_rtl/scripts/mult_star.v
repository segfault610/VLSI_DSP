// the same multiplier, left to the synthesis tool (compare with mult_array in `make synth`)
module mult_star (input signed [11:0] a, b, output signed [23:0] p);
    assign p = a * b;
endmodule
