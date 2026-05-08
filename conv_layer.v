// conv_layer.v 
// slides 3 different 3x3 kernels over a 28x28 image
// writes 3x 26x26 feature maps back to sram

// two state machines running together:
//   outer 'state'          -- idle / load weights / convolve / done
//   inner 'internal_state' 


module conv_layer(
    input  wire        clk,
    input  wire        reset,
    input  wire        start,
    output reg         done,

    input  wire [11:0] sram1_start_address,
    input  wire [11:0] sram2_start_address,

    // image pixels 
    output reg  [11:0] sram_address_1,
    input  wire [15:0] sram_readdata_1,
    output reg  [15:0] sram_writedata_1,
    output reg         sram_write_1,

    // kernel weights 
    output reg  [11:0] sram_address_2,
    input  wire [15:0] sram_readdata_2,
    output reg  [15:0] sram_writedata_2,
    output reg         sram_write_2,

    input  wire [5:0]  src1_row_size,
    input  wire [5:0]  src1_col_size,
    input  wire [5:0]  src2_row_size,
    input  wire [5:0]  src2_col_size,

    // output 
    input  wire [11:0] dest_start_address,
    output reg  [11:0] dest_address,
    output reg  [15:0] dest_writedata,
    input  wire [15:0] dest_readdata,
    output reg         dest_write
);

    reg [2:0] state;
    reg [2:0] internal_state;

    reg [15:0] imag_data, weight1, weight2, weight3;
    wire [15:0] operand_output[2:0];
    reg  [15:0] kernel_output[2:0];

    reg [3:0]  conv_counter;    // index into the 9 kernel weights 
    reg [4:0]  kernel_counter;  // counts up to 27 while loading all 3 kernels
    reg [1:0]  store_counter;
    reg [9:0]  imag_counter;    // how many output pixels done 

    reg [15:0] kernel1[8:0];
    reg [15:0] kernel2[8:0];
    reg [15:0] kernel3[8:0];

    reg internal_reset1, internal_reset2, internal_reset3;

    // 3 mac units in parallel, same pixel different weights each cycle
    mac_unit processUnit1(clk, internal_reset1, imag_data, weight1, operand_output[0]);
    mac_unit processUnit2(clk, internal_reset2, imag_data, weight2, operand_output[1]);
    mac_unit processUnit3(clk, internal_reset3, imag_data, weight3, operand_output[2]);

    // inner fsm - handles sram read latency cycle by cycle
    always @(posedge clk) begin
        if (reset) begin
            internal_state <= 0;
        end

        if (internal_state == 0 && ((state == 1 && kernel_counter == (src1_row_size - 2)) || (state == 2 || state == 3)))
            internal_state <= 1;
        else if (internal_state == 1 && conv_counter == 7)
            internal_state <= 3;
        else if ((conv_counter + 2) % 3 == 0 && internal_state == 1)
            internal_state <= 2;      // end of a kernel row, need to jump address
        else if (internal_state == 2 && conv_counter != 7)
            internal_state <= 1;
        else if (internal_state == 3)
            internal_state <= 4;
        else if (internal_state == 4)
            internal_state <= 5;
        else if (internal_state == 5 && store_counter == 2)
            internal_state <= 0;
        else
            internal_state <= internal_state;
    end

    // outer fsm - big phase transitions
    always @(posedge clk) begin
        if (reset) begin
            state <= 0;
        end
        else if (start) begin
            if (state == 0)
                state <= 1;
        end
        else if (state == 1 && kernel_counter == (src1_row_size - 2))
            state <= 2;
        else if (state == 2 && internal_state == 5 && store_counter == 2)
            state <= 3;
        else if (state == 3 && imag_counter == (src1_row_size-2)*(src1_row_size-2)-1
                 && internal_state == 0 && store_counter == 3)
            state <= 4;
        else
            state <= state;
    end

    always @(posedge clk) begin
        if (reset) begin
            conv_counter    <= 0;
            imag_counter    <= 0;
            internal_reset1 <= 1;
            internal_reset2 <= 1;
            internal_reset3 <= 1;
            dest_write      <= 0;
            store_counter   <= 0;
        end
        else begin
            if (internal_state == 0 && state == 1 && kernel_counter == 26)
                conv_counter <= conv_counter + 1;

            if (state == 1 && kernel_counter == 25) begin
                // weights fully loaded, get image address ready and release mac resets
                sram_address_1  <= sram1_start_address;
                internal_reset1 <= 0;
                internal_reset2 <= 0;
                internal_reset3 <= 0;
                dest_write      <= 0;
                store_counter   <= 0;
            end
            else if (state == 1 && kernel_counter == (src1_row_size - 2)) begin
                sram_address_1 <= sram_address_1 + 1;
            end
            else if (state == 2 || state == 3) begin
                case (internal_state)
                    0: begin
                        // dead cycle - sram do not have the data yet, just bump counters
                        dest_write     <= 0;
                        store_counter  <= 0;
                        sram_address_1 <= sram_address_1 + 1;
                        if (store_counter == 3)
                            imag_counter <= imag_counter + 1;
                        conv_counter <= conv_counter + 1;
                    end

                    1: begin
                        // reading pixels 0 and 1 in each row of the 3x3 window
                        sram_address_1 <= sram_address_1 + 1;
                        conv_counter   <= conv_counter + 1;
                    end

                    2: begin
                        // pixel 2 of kernel row done - jump to start of next row
                        sram_address_1 <= sram_address_1 + src1_col_size - 2;
                        conv_counter   <= conv_counter + 1;
                    end

                    3: begin
                        // all 9 pixels read, reset macs for next output pixel
                        if ((imag_counter + 1) % 26 == 0 && imag_counter > 0)
                            sram_address_1 <= sram_address_1 - (src1_col_size * 2) + 1;
                        else
                            sram_address_1 <= sram_address_1 - (src1_col_size * 2) - 1;

                        conv_counter    <= conv_counter + 1;
                        internal_reset1 <= 1;
                        internal_reset2 <= 1;
                        internal_reset3 <= 1;
                    end

                    4: begin
                        // dot product result and start writing first feature map
                        conv_counter   <= 0;
                        dest_writedata <= operand_output[store_counter];
                        dest_write     <= 1;

                        if (state == 2)
                            dest_address <= dest_start_address;
                        else if (state == 3)
                            dest_address <= dest_address - 2*(src1_row_size-2)*(src1_row_size-2) + 1;

                        kernel_output[0] <= operand_output[0];
                        kernel_output[1] <= operand_output[1];
                        kernel_output[2] <= operand_output[2];
                        store_counter    <= store_counter + 1;
                    end

                    5: begin
                        // write feature maps 2 and 3 (map 1 already written in state 4)
                        dest_writedata <= kernel_output[store_counter];
                        dest_address   <= dest_address + (src1_row_size-2)*(src1_row_size-2);
                        store_counter  <= store_counter + 1;

                        if (store_counter == 2) begin
                            internal_reset1 <= 0;
                            internal_reset2 <= 0;
                            internal_reset3 <= 0;
                        end
                    end
                endcase
            end
        end
    end

    // load 27 kernel weights from sram in state 1 (9 per filter)
    always @(posedge clk) begin
        if (reset) begin
            kernel_counter <= 0;
            done           <= 0;
        end

        case (state)
            0: sram_address_2 <= sram2_start_address;

            1: begin
                sram_address_2 <= sram_address_2 + 1;
                kernel_counter <= kernel_counter + 1;

                if (kernel_counter < 9)
                    kernel1[kernel_counter] <= sram_readdata_2;
                else if (kernel_counter < 18)
                    kernel2[kernel_counter - 9] <= sram_readdata_2;
                else
                    kernel3[kernel_counter - 18] <= sram_readdata_2;
            end

            4: done <= 1'b1;
        endcase
    end

    // feed the right pixel and weight into each mac unit every cycle
    always @(*) begin
        imag_data = sram_readdata_1;
        weight1   = kernel1[conv_counter];
        weight2   = kernel2[conv_counter];
        weight3   = kernel3[conv_counter];
    end

endmodule
