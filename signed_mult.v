// signed_mult.v
// Q1.13 fixed-point multiplier, 16-bit in, 16-bit out


module signed_mult(clk, a, b, out);

    input  signed         clk;
    input  signed [15:0]  a;
    input  signed [15:0]  b;
    output signed [15:0]  out;

    wire signed [31:0] mult_out;
    assign mult_out = a * b;

    assign out = {mult_out[31], mult_out[27:13]};

endmodule
