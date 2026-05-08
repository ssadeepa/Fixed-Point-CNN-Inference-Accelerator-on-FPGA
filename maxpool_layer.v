// maxpool_layer.v 
// 2x2 max pooling, 26x26 -> 13x13 per feature map

// scans non-overlapping 2x2 blocks, keeps the biggest value from each.

module maxpool_layer(
    input  wire        clk,
    input  wire        reset,
    input  wire        start,
    output reg         done,

    input  wire [11:0] src1_start_address,
    output reg  [11:0] sram_address_1,
    input  wire signed [15:0] sram_readdata_1,
    output wire        sram_write,        // always 0, we only read here

    input  wire [5:0]  src1_row_size,     // 26
    input  wire [5:0]  src1_col_size,     // 26
    input  wire [5:0]  src2_row_size,     // 2
    input  wire [5:0]  src2_col_size,     // 2

    input  wire [11:0] dest_start_address,
    output reg  [11:0] dest_address,
    output reg  signed [15:0] dest_writedata,
    output reg         dest_write_en
);

    reg [5:0] row_count;
    reg [5:0] col_count;
    reg [5:0] row_index;
    reg [5:0] col_index;

    reg signed [15:0] max_pool = -16'sd32768;  // tried 0 also

    wire signed [5:0] dim;
    assign sram_write = 0;

    reg [3:0] state = 4'd2;
    reg [5:0] val   = 1;

    assign dim = (src1_col_size / src2_col_size);   // 26/2 = 13

    always @(posedge clk) begin
        if (reset) begin
            state          <= 4'd2;
            row_count      <= 0;
            col_count      <= 0;
            row_index      <= 0;
            col_index      <= 0;
            sram_address_1 <= src1_start_address;
            dest_address   <= dest_start_address;
            max_pool       <= -16'sd32768;
            done           <= 0;
        end
        else begin
            case (state)

                4'd0: begin
                    sram_address_1 <= src1_start_address;
                    dest_address   <= dest_start_address - 1;
                    max_pool       <= -16'sd32768;
                    state          <= 4'd1;
                end

                4'd1: begin
                    if (row_count < src2_row_size - 1) begin
                        // still moving across this row of the 2x2 block
                        sram_address_1 <= sram_address_1 + 1;
                        row_count      <= row_count + 1;
                        if ($signed(sram_readdata_1) > $signed(max_pool))
                            max_pool <= $signed(sram_readdata_1);
                        dest_write_en <= 0;
                    end
                    else if (col_count < src2_col_size - 1) begin
                        // end of first row of block, jump down to next row
                        sram_address_1 <= sram_address_1 + src1_row_size - 1;
                        col_count      <= col_count + 1;
                        row_count      <= 0;
                        if ($signed(sram_readdata_1) > $signed(max_pool))
                            max_pool <= $signed(sram_readdata_1);
                        dest_write_en <= 0;
                    end
                    else begin
                        // last pixel of this block
                        dest_write_en <= 0;
                        if ($signed(sram_readdata_1) > $signed(max_pool))
                            max_pool <= $signed(sram_readdata_1);
                        state <= 4'd3;
                    end
                end

                4'd3: begin
                    // write the max out, then check where next block starts
                    dest_writedata <= $signed(max_pool);
                    dest_write_en  <= 1;
                    dest_address   <= dest_address + 1;
                    val            <= val + 1;
                    row_count      <= 0;
                    col_count      <= 0;
                    max_pool       <= -16'sd32768;

                    if (val % dim == 0)
                        sram_address_1 <= sram_address_1 + 1;
                    else
                        sram_address_1 <= sram_address_1 - src1_row_size - 1 + src2_row_size;

                    if (val == (dim * dim))
                        state <= 4'd4;
                    else
                        state <= 4'd1;
                end

                4'd2: begin
                    if (start == 1) begin
                        state         <= 4'd0;
                        dest_write_en <= 0;
                        done          <= 0;
                    end
                    else begin
                        dest_write_en  <= 0;
                        row_count      <= 0;
                        col_count      <= 0;
                        row_index      <= 0;
                        col_index      <= 0;
                        sram_address_1 <= src1_start_address;
                        dest_address   <= dest_start_address;
                    end
                end

                4'd4: done <= 1'b1;

                default: begin
                    row_count      <= 0;
                    col_count      <= 0;
                    row_index      <= 0;
                    col_index      <= 0;
                    sram_address_1 <= src1_start_address;
                    dest_address   <= dest_start_address;
                    done           <= 0;
                end
            endcase
        end
    end

endmodule
