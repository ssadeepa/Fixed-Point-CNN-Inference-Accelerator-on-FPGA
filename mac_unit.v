// mac_unit.v 
// multiply accumulate - pixel * weight, add to running total
//
// conv_layer makes 3 of these, one per filter, all get the same pixel
// but different weights so all 3 feature maps compute at the same time.

// raise reset between pixels to clear the accumulator.

module mac_unit(clk, reset, a, b, out);

    parameter DATA_WIDTH = 16;

    input  signed          clk;
    input  signed          reset;
    input  signed [DATA_WIDTH-1:0] a;   // pixel value
    input  signed [DATA_WIDTH-1:0] b;   // kernel weight
    output reg signed [DATA_WIDTH-1:0] out;

    wire signed [DATA_WIDTH-1:0] mulResult;
    signed_mult multiplication(clk, a, b, mulResult);

    always @(posedge clk) begin
        if (reset)
            out <= 0;
        else
            out <= out + mulResult;
    end

endmodule
