// fc_layer.v  
// fully connected layer, 507 inputs -> 10 digit scores, returns the winner

// does a dot product of the input vector against each of the 10 weight rows,
// keeps track of which row scored highest (argmax), returns that index.

// 5070 weights do not fit in one sram bank, so they splited:
//   digits 0-4 weights in bank 2 (sram_data_2)
//   digits 5-9 weights in bank 3 (sram_data_3)


module fc_layer(
    input  wire        clk,
    input  wire        reset,
    input  wire        start,
    output reg         done,

    input  wire [11:0] src1_start_address,   // flattened feature vector 
    input  wire [11:0] src2_start_address,   // weight rows for digits 0-4
    input  wire [11:0] src3_start_address,  // weight rows for digits 5-9

    output reg  [11:0] sram_address_1,
    input  wire [15:0] sram_data_1,

    output reg  [11:0] sram_address_2,
    input  wire [15:0] sram_data_2,

    output reg  [11:0] sram_address_3,
    input  wire [15:0] sram_data_3,

    output reg  [3:0]  final_result
);

    reg [3:0]  state      = 4'd0;
    reg [31:0] sum_out;        // accumulates dot product for current digit
    reg [31:0] best_score;     // for argmax
    reg [3:0]  count;          // which digit scoring currently

    wire [15:0] multiplex_out;
    signed_mult_fc mult1(.clk(clk), .out(multiplex_out), .a(sram_data_1), .b(sram_data_2));

    always @(posedge clk) begin
        if (reset) begin
            state <= 4'd0;
            done  <= 1'd0;
        end

        if (state == 4'd0 && start == 1'd1) begin
            sram_address_1 <= src1_start_address;
            sram_address_2 <= src2_start_address;
            sram_address_3 <= src3_start_address;
            count          <= 4'd0;
            final_result   <= 4'd0;
            state          <= 4'd1;
            best_score     <= 32'd0;
        end

        if (state == 4'd1) begin
            sum_out <= 32'd0;    // fresh accumultor for this digit
            state   <= 4'd2;
        end

        if (state == 4'd2 && count < 5) begin
            sram_address_1 <= sram_address_1 + 12'd1;
            sram_address_2 <= sram_address_2 + 12'd1;
            sum_out        <= multiplex_out + sum_out;
            state          <= (sram_address_1 == 12'd506) ? 4'd3 : 4'd2;
        end

        if (state == 4'd2 && count >= 5) begin
            // switch to bank 3 for the second half of digits
            sram_address_1 <= sram_address_1 + 12'd1;
            sram_address_3 <= sram_address_3 + 12'd1;
            sum_out        <= multiplex_out + sum_out;
            state          <= (sram_address_1 == 12'd506) ? 4'd3 : 4'd2;
        end

        if (state == 4'd3) begin
            // update argmax if this digit beat the current highest dogit
            best_score   <= (sum_out >= best_score) ? sum_out : best_score;
            final_result <= (sum_out >= best_score) ? count   : final_result;

            if (count == 4'd9)
                state <= 4'd4;
            else begin
                count  <= count + 4'd1;
                state  <= 4'd1;
            end

            sram_address_1 <= src1_start_address;   // rewind for next digit's dot product
        end

        if (state == 4'd4)
            done <= 1'b1;
    end

endmodule


// local multiplier
module signed_mult_fc(clk, a, b, out);

    input  signed         clk;
    input  signed [15:0]  a;
    input  signed [15:0]  b;
    output signed [15:0]  out;

    wire signed [31:0] mult_out;
    assign mult_out = a * b;

    assign out = {mult_out[31], mult_out[27:13]};

endmodule
