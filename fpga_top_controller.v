// fpga_top_controller.v 
// top-level for the DE1-SoC MNIST accelerator

// pin declarations and Computer_System instantiation come from the Terasic


module fpga_top_controller(

    CLOCK_50, CLOCK2_50, CLOCK3_50, CLOCK4_50,
    ADC_CS_N, ADC_DIN, ADC_DOUT, ADC_SCLK,
    AUD_ADCDAT, AUD_ADCLRCK, AUD_BCLK, AUD_DACDAT, AUD_DACLRCK, AUD_XCK,
    DRAM_ADDR, DRAM_BA, DRAM_CAS_N, DRAM_CKE, DRAM_CLK, DRAM_CS_N,
    DRAM_DQ, DRAM_LDQM, DRAM_RAS_N, DRAM_UDQM, DRAM_WE_N,
    FPGA_I2C_SCLK, FPGA_I2C_SDAT,
    GPIO_0, GPIO_1,
    HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
    IRDA_RXD, IRDA_TXD,
    KEY, LEDR,
    PS2_CLK, PS2_DAT, PS2_CLK2, PS2_DAT2,
    SW,
    TD_CLK27, TD_DATA, TD_HS, TD_RESET_N, TD_VS,
    VGA_B, VGA_BLANK_N, VGA_CLK, VGA_G, VGA_HS, VGA_R, VGA_SYNC_N, VGA_VS,
    HPS_DDR3_ADDR, HPS_DDR3_BA, HPS_DDR3_CAS_N, HPS_DDR3_CKE,
    HPS_DDR3_CK_N, HPS_DDR3_CK_P, HPS_DDR3_CS_N, HPS_DDR3_DM,
    HPS_DDR3_DQ, HPS_DDR3_DQS_N, HPS_DDR3_DQS_P, HPS_DDR3_ODT,
    HPS_DDR3_RAS_N, HPS_DDR3_RESET_N, HPS_DDR3_RZQ, HPS_DDR3_WE_N,
    HPS_ENET_GTX_CLK, HPS_ENET_INT_N, HPS_ENET_MDC, HPS_ENET_MDIO,
    HPS_ENET_RX_CLK, HPS_ENET_RX_DATA, HPS_ENET_RX_DV,
    HPS_ENET_TX_DATA, HPS_ENET_TX_EN,
    HPS_FLASH_DATA, HPS_FLASH_DCLK, HPS_FLASH_NCSO,
    HPS_GSENSOR_INT, HPS_GPIO,
    HPS_I2C_CONTROL, HPS_I2C1_SCLK, HPS_I2C1_SDAT, HPS_I2C2_SCLK, HPS_I2C2_SDAT,
    HPS_KEY, HPS_LED,
    HPS_SD_CLK, HPS_SD_CMD, HPS_SD_DATA,
    HPS_SPIM_CLK, HPS_SPIM_MISO, HPS_SPIM_MOSI, HPS_SPIM_SS,
    HPS_UART_RX, HPS_UART_TX,
    HPS_CONV_USB_N, HPS_USB_CLKOUT, HPS_USB_DATA, HPS_USB_DIR, HPS_USB_NXT, HPS_USB_STP
);

    // from Terasic all board pin directions
    input         CLOCK_50, CLOCK2_50, CLOCK3_50, CLOCK4_50;
    inout         ADC_CS_N;
    output        ADC_DIN;
    input         ADC_DOUT;
    output        ADC_SCLK;
    input         AUD_ADCDAT;
    inout         AUD_ADCLRCK, AUD_BCLK;
    output        AUD_DACDAT;
    inout         AUD_DACLRCK;
    output        AUD_XCK;
    output [12:0] DRAM_ADDR;
    output [ 1:0] DRAM_BA;
    output        DRAM_CAS_N, DRAM_CKE, DRAM_CLK, DRAM_CS_N;
    inout  [15:0] DRAM_DQ;
    output        DRAM_LDQM, DRAM_RAS_N, DRAM_UDQM, DRAM_WE_N;
    output        FPGA_I2C_SCLK;
    inout         FPGA_I2C_SDAT;
    inout  [35:0] GPIO_0, GPIO_1;
    output [ 6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
    input         IRDA_RXD;
    output        IRDA_TXD;
    input  [ 3:0] KEY;
    output [ 9:0] LEDR;
    inout         PS2_CLK, PS2_DAT, PS2_CLK2, PS2_DAT2;
    input  [ 9:0] SW;
    input         TD_CLK27;
    input  [ 7:0] TD_DATA;
    input         TD_HS;
    output        TD_RESET_N;
    input         TD_VS;
    output [ 7:0] VGA_B;
    output        VGA_BLANK_N, VGA_CLK;
    output [ 7:0] VGA_G;
    output        VGA_HS;
    output [ 7:0] VGA_R;
    output        VGA_SYNC_N, VGA_VS;
    output [14:0] HPS_DDR3_ADDR;
    output [ 2:0] HPS_DDR3_BA;
    output        HPS_DDR3_CAS_N, HPS_DDR3_CKE, HPS_DDR3_CK_N, HPS_DDR3_CK_P;
    output        HPS_DDR3_CS_N;
    output [ 3:0] HPS_DDR3_DM;
    inout  [31:0] HPS_DDR3_DQ;
    inout  [ 3:0] HPS_DDR3_DQS_N, HPS_DDR3_DQS_P;
    output        HPS_DDR3_ODT, HPS_DDR3_RAS_N, HPS_DDR3_RESET_N;
    input         HPS_DDR3_RZQ;
    output        HPS_DDR3_WE_N;
    output        HPS_ENET_GTX_CLK;
    inout         HPS_ENET_INT_N;
    output        HPS_ENET_MDC;
    inout         HPS_ENET_MDIO;
    input         HPS_ENET_RX_CLK;
    input  [ 3:0] HPS_ENET_RX_DATA;
    input         HPS_ENET_RX_DV;
    output [ 3:0] HPS_ENET_TX_DATA;
    output        HPS_ENET_TX_EN;
    inout  [ 3:0] HPS_FLASH_DATA;
    output        HPS_FLASH_DCLK, HPS_FLASH_NCSO;
    inout         HPS_GSENSOR_INT;
    inout  [ 1:0] HPS_GPIO;
    inout         HPS_I2C_CONTROL, HPS_I2C1_SCLK, HPS_I2C1_SDAT;
    inout         HPS_I2C2_SCLK, HPS_I2C2_SDAT;
    inout         HPS_KEY, HPS_LED;
    output        HPS_SD_CLK;
    inout         HPS_SD_CMD;
    inout  [ 3:0] HPS_SD_DATA;
    output        HPS_SPIM_CLK;
    input         HPS_SPIM_MISO;
    output        HPS_SPIM_MOSI;
    inout         HPS_SPIM_SS;
    input         HPS_UART_RX;
    output        HPS_UART_TX;
    inout         HPS_CONV_USB_N;
    input         HPS_USB_CLKOUT;
    inout  [ 7:0] HPS_USB_DATA;
    input         HPS_USB_DIR, HPS_USB_NXT;
    output        HPS_USB_STP;

    // 7-seg display wiring
    wire [15:0] hex3_hex0;
    assign HEX4 = 7'b1111111;
    assign HEX5 = 7'b1111111;
    HexDigit Digit0(HEX0, hex3_hex0[ 3: 0]);
    HexDigit Digit1(HEX1, hex3_hex0[ 7: 4]);
    HexDigit Digit2(HEX2, hex3_hex0[11: 8]);
    HexDigit Digit3(HEX3, hex3_hex0[15:12]);

    // sram bus wires - three banks shared between all cnn modules
    wire [15:0] sram_readdata,   sram_writedata;
    wire [11:0] sram_address;
    wire        sram_write;
    wire        sram_clken      = 1'b1;
    wire        sram_chipselect = 1'b1;

    wire [15:0] sram_readdata_0, sram_writedata_0;
    wire [11:0] sram_address_0;
    wire        sram_write_0;
    wire        sram_clken_0      = 1'b1;
    wire        sram_chipselect_0 = 1'b1;

    wire [15:0] sram_readdata_1, sram_writedata_1;
    wire [11:0] sram_address_1;
    wire        sram_write_1;
    wire        sram_clken_1      = 1'b1;
    wire        sram_chipselect_1 = 1'b1;

    wire [31:0] load_fc, fc_start_sign;
    reg         reset;
    wire        fc_start, conv_start, mp_start;
    wire        conv_done, fc_done, mp_done;
    wire        conv_we, conv_we_0, conv_we_1;
    wire        mp_we_0, mp_we_1, mp_we;
    wire        fc_we;

    wire [11:0] conv_address_0, conv_address_1, conv_address;
    wire [11:0] fc_address_0,   fc_address_1,   fc_address;
    wire [11:0] mp_address,     mp_address_0,   mp_address_1;
    wire [3:0]  final_result;

    wire [15:0] conv_writedata_0, conv_writedata_1, conv_writedata;
    wire [15:0] fc_writedata,     fc_writedata_0,   fc_writedata_1;
    wire [15:0] mp_writedata,     mp_writedata_0;

    assign load_fc = mp_done;   // tell ARM cpu pooling is done and to send FC weights

    // sram bus mux - only one module drives at a time, FC has priority
    assign sram_writedata = (fc_start)   ? fc_writedata   :
                            (conv_start) ? conv_writedata  :
                            (mp_start)   ? mp_writedata    : 16'd0;

    assign sram_writedata_0 = (fc_start)   ? fc_writedata_0  :
                              (conv_start) ? conv_writedata_0 : 16'd0;

    assign sram_writedata_1 = (fc_start)   ? fc_writedata_1  :
                              (conv_start) ? conv_writedata_1 : 16'd0;

    assign sram_address_0 = (fc_start)   ? fc_address_0  :
                            (conv_start) ? conv_address_0 :
                            (mp_start)   ? mp_address_0   : 12'd0;

    assign sram_address_1 = (fc_start)   ? fc_address_1  :
                            (conv_start) ? conv_address_1 :
                            (mp_start)   ? mp_address_1   : 12'd0;

    assign sram_address   = (fc_start)   ? fc_address   :
                            (conv_start) ? conv_address  :
                            (mp_start)   ? mp_address    : 12'd0;

    assign sram_write   = (fc_start)   ? fc_we   :
                          (conv_start) ? conv_we  :
                          (mp_start)   ? mp_we    : 1'd0;

    assign sram_write_0 = (mp_start)   ? mp_we_0   :
                          (conv_start) ? conv_we_0  : 1'd0;

    assign sram_write_1 = (mp_start)   ? mp_we_1   :
                          (conv_start) ? conv_we_1  : 1'd0;

    assign hex3_hex0[15:12] = final_result;        // digit result on HEX3
    assign hex3_hex0[11: 8] = {{3'd0}, mp_start};  // HEX2 shows pooling active
    assign hex3_hex0[ 7: 4] = {{3'd0}, fc_start};  // HEX1 shows FC active
    assign hex3_hex0[ 3: 0] = 4'd0;

    always @(posedge CLOCK_50) begin
        reset <= ~KEY[0] ? 1'd1 : 1'd0;
    end

    // press KEY[1] to kick off the whole pipeline
    // each stage auto-starts when the previous one raises done
    assign conv_start = (~KEY[1] && fc_start == 1'd0 && mp_start == 1'd0)         ? 1'd1 : 1'd0;
    assign mp_start   = (conv_done && fc_start == 1'd0 && conv_start == 1'd0)      ? 1'd1 : 1'd0;
    assign fc_start   = (mp_done && conv_start == 1'd0 && fc_start_sign[0] == 1'd1)? 1'd1 : 1'd0;

    // convolution layer
    conv_layer conv_layer_inst(
        .clk                (CLOCK_50),
        .reset              (reset),
        .start              (conv_start),
        .done               (conv_done),
        .sram1_start_address(12'd0),
        .sram2_start_address(12'd0),
        .sram_address_1     (conv_address_0),
        .sram_readdata_1    (sram_readdata_0),
        .sram_writedata_1   (conv_writedata_0),
        .sram_write_1       (conv_we_0),
        .sram_address_2     (conv_address_1),
        .sram_readdata_2    (sram_readdata_1),
        .sram_writedata_2   (conv_writedata_1),
        .sram_write_2       (conv_we_1),
        .src1_row_size      (6'd28),
        .src1_col_size      (6'd28),
        .src2_row_size      (6'd3),
        .src2_col_size      (6'd3),
        .dest_start_address (12'd0),
        .dest_address       (conv_address),
        .dest_writedata     (conv_writedata),
        .dest_readdata      (sram_readdata),
        .dest_write         (conv_we)
    );

    // max pooling layer
    maxpool_layer maxpool_layer_inst(
        .clk                (CLOCK_50),
        .reset              (reset),
        .start              (mp_start),
        .done               (mp_done),
        .src1_start_address (12'd0),
        .sram_address_1     (mp_address),
        .sram_readdata_1    (sram_readdata),
        .sram_write         (mp_we),
        .src1_row_size      (6'd26),
        .src1_col_size      (6'd26),
        .src2_row_size      (6'd2),
        .src2_col_size      (6'd2),
        .dest_start_address (12'd0),
        .dest_address       (mp_address_0),
        .dest_writedata     (mp_writedata_0),
        .dest_write_en      (mp_we_0)
    );

    // fully connected layer
    fc_layer fc_layer_inst(
        .clk                (CLOCK_50),
        .reset              (reset),
        .start              (fc_start),
        .done               (fc_done),
        .src1_start_address (12'd0),
        .src2_start_address (12'd0),
        .src3_start_address (12'd0),
        .sram_address_1     (fc_address_0),
        .sram_data_1        (sram_readdata_0),
        .sram_address_2     (fc_address_1),
        .sram_data_2        (sram_readdata_1),
        .sram_address_3     (fc_address),
        .sram_data_3        (sram_readdata),
        .final_result       (final_result)
    );

   
    Computer_System The_System(
        .system_pll_ref_clk_clk      (CLOCK_50),
        .system_pll_ref_reset_reset  (1'b0),
        .onchip_sram_s1_address      (sram_address),
        .onchip_sram_s1_clken        (sram_clken),
        .onchip_sram_s1_chipselect   (sram_chipselect),
        .onchip_sram_s1_write        (sram_write),
        .onchip_sram_s1_readdata     (sram_readdata),
        .onchip_sram_s1_writedata    (sram_writedata),
        .onchip_sram_s1_byteenable   (2'b11),
        .onchip_sram_0_s1_address    (sram_address_0),
        .onchip_sram_0_s1_clken      (sram_clken_0),
        .onchip_sram_0_s1_chipselect (sram_chipselect_0),
        .onchip_sram_0_s1_write      (sram_write_0),
        .onchip_sram_0_s1_readdata   (sram_readdata_0),
        .onchip_sram_0_s1_writedata  (sram_writedata_0),
        .onchip_sram_0_s1_byteenable (2'b11),
        .onchip_sram_1_s1_address    (sram_address_1),
        .onchip_sram_1_s1_clken      (sram_clken_1),
        .onchip_sram_1_s1_chipselect (sram_chipselect_1),
        .onchip_sram_1_s1_write      (sram_write_1),
        .onchip_sram_1_s1_readdata   (sram_readdata_1),
        .onchip_sram_1_s1_writedata  (sram_writedata_1),
        .onchip_sram_1_s1_byteenable (2'b11),
        .clock_bridge_0_in_clk_clk   (CLOCK_50),
        .load_fc_export              (load_fc),
        .fc_start_sign_export        (fc_start_sign),
        .memory_mem_a                (HPS_DDR3_ADDR),
        .memory_mem_ba               (HPS_DDR3_BA),
        .memory_mem_ck               (HPS_DDR3_CK_P),
        .memory_mem_ck_n             (HPS_DDR3_CK_N),
        .memory_mem_cke              (HPS_DDR3_CKE),
        .memory_mem_cs_n             (HPS_DDR3_CS_N),
        .memory_mem_ras_n            (HPS_DDR3_RAS_N),
        .memory_mem_cas_n            (HPS_DDR3_CAS_N),
        .memory_mem_we_n             (HPS_DDR3_WE_N),
        .memory_mem_reset_n          (HPS_DDR3_RESET_N),
        .memory_mem_dq               (HPS_DDR3_DQ),
        .memory_mem_dqs              (HPS_DDR3_DQS_P),
        .memory_mem_dqs_n            (HPS_DDR3_DQS_N),
        .memory_mem_odt              (HPS_DDR3_ODT),
        .memory_mem_dm               (HPS_DDR3_DM),
        .memory_oct_rzqin            (HPS_DDR3_RZQ),
        .hps_io_hps_io_gpio_inst_GPIO35 (HPS_ENET_INT_N),
        .hps_io_hps_io_emac1_inst_TX_CLK(HPS_ENET_GTX_CLK),
        .hps_io_hps_io_emac1_inst_TXD0  (HPS_ENET_TX_DATA[0]),
        .hps_io_hps_io_emac1_inst_TXD1  (HPS_ENET_TX_DATA[1]),
        .hps_io_hps_io_emac1_inst_TXD2  (HPS_ENET_TX_DATA[2]),
        .hps_io_hps_io_emac1_inst_TXD3  (HPS_ENET_TX_DATA[3]),
        .hps_io_hps_io_emac1_inst_RXD0  (HPS_ENET_RX_DATA[0]),
        .hps_io_hps_io_emac1_inst_MDIO  (HPS_ENET_MDIO),
        .hps_io_hps_io_emac1_inst_MDC   (HPS_ENET_MDC),
        .hps_io_hps_io_emac1_inst_RX_CTL(HPS_ENET_RX_DV),
        .hps_io_hps_io_emac1_inst_TX_CTL(HPS_ENET_TX_EN),
        .hps_io_hps_io_emac1_inst_RX_CLK(HPS_ENET_RX_CLK),
        .hps_io_hps_io_emac1_inst_RXD1  (HPS_ENET_RX_DATA[1]),
        .hps_io_hps_io_emac1_inst_RXD2  (HPS_ENET_RX_DATA[2]),
        .hps_io_hps_io_emac1_inst_RXD3  (HPS_ENET_RX_DATA[3]),
        .hps_io_hps_io_qspi_inst_IO0 (HPS_FLASH_DATA[0]),
        .hps_io_hps_io_qspi_inst_IO1 (HPS_FLASH_DATA[1]),
        .hps_io_hps_io_qspi_inst_IO2 (HPS_FLASH_DATA[2]),
        .hps_io_hps_io_qspi_inst_IO3 (HPS_FLASH_DATA[3]),
        .hps_io_hps_io_qspi_inst_SS0 (HPS_FLASH_NCSO),
        .hps_io_hps_io_qspi_inst_CLK (HPS_FLASH_DCLK),
        .hps_io_hps_io_gpio_inst_GPIO61(HPS_GSENSOR_INT),
        .hps_io_hps_io_gpio_inst_GPIO40(HPS_GPIO[0]),
        .hps_io_hps_io_gpio_inst_GPIO41(HPS_GPIO[1]),
        .hps_io_hps_io_gpio_inst_GPIO48(HPS_I2C_CONTROL),
        .hps_io_hps_io_i2c0_inst_SDA   (HPS_I2C1_SDAT),
        .hps_io_hps_io_i2c0_inst_SCL   (HPS_I2C1_SCLK),
        .hps_io_hps_io_i2c1_inst_SDA   (HPS_I2C2_SDAT),
        .hps_io_hps_io_i2c1_inst_SCL   (HPS_I2C2_SCLK),
        .hps_io_hps_io_gpio_inst_GPIO54(HPS_KEY),
        .hps_io_hps_io_gpio_inst_GPIO53(HPS_LED),
        .hps_io_hps_io_sdio_inst_CMD   (HPS_SD_CMD),
        .hps_io_hps_io_sdio_inst_D0    (HPS_SD_DATA[0]),
        .hps_io_hps_io_sdio_inst_D1    (HPS_SD_DATA[1]),
        .hps_io_hps_io_sdio_inst_CLK   (HPS_SD_CLK),
        .hps_io_hps_io_sdio_inst_D2    (HPS_SD_DATA[2]),
        .hps_io_hps_io_sdio_inst_D3    (HPS_SD_DATA[3]),
        .hps_io_hps_io_spim1_inst_CLK  (HPS_SPIM_CLK),
        .hps_io_hps_io_spim1_inst_MOSI (HPS_SPIM_MOSI),
        .hps_io_hps_io_spim1_inst_MISO (HPS_SPIM_MISO),
        .hps_io_hps_io_spim1_inst_SS0  (HPS_SPIM_SS),
        .hps_io_hps_io_uart0_inst_RX   (HPS_UART_RX),
        .hps_io_hps_io_uart0_inst_TX   (HPS_UART_TX),
        .hps_io_hps_io_gpio_inst_GPIO09(HPS_CONV_USB_N),
        .hps_io_hps_io_usb1_inst_D0    (HPS_USB_DATA[0]),
        .hps_io_hps_io_usb1_inst_D1    (HPS_USB_DATA[1]),
        .hps_io_hps_io_usb1_inst_D2    (HPS_USB_DATA[2]),
        .hps_io_hps_io_usb1_inst_D3    (HPS_USB_DATA[3]),
        .hps_io_hps_io_usb1_inst_D4    (HPS_USB_DATA[4]),
        .hps_io_hps_io_usb1_inst_D5    (HPS_USB_DATA[5]),
        .hps_io_hps_io_usb1_inst_D6    (HPS_USB_DATA[6]),
        .hps_io_hps_io_usb1_inst_D7    (HPS_USB_DATA[7]),
        .hps_io_hps_io_usb1_inst_CLK   (HPS_USB_CLKOUT),
        .hps_io_hps_io_usb1_inst_STP   (HPS_USB_STP),
        .hps_io_hps_io_usb1_inst_DIR   (HPS_USB_DIR),
        .hps_io_hps_io_usb1_inst_NXT   (HPS_USB_NXT)
    );

endmodule
