`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Team 08
// Engineer: Josh Schrock
// 
// Create Date: 02/13/2025 12:26:29 AM
// Module Name: DMA_LUT_tb.v
// Description: Testbench for TopLevel userspace with DMA and LUT exchanges.
//
//////////////////////////////////////////////////////////////////////////////////


module small_Mem_tb();

reg wb_clk_i, wb_rst_i;

reg wbs_stb_i, wbs_cyc_i, wbs_we_i;
reg [3:0] wbs_sel_i;
reg [31:0] wbs_dat_i;
reg [31:0] wbs_adr_i;
wire wbs_ack_o;
wire [31:0] wbs_dat_o;
reg [127:0] la_data_in;
wire [127:0] la_data_out;
reg [127:0] la_oenb;
reg user_clock2;
wire [2:0] user_irq;
reg sd_miso_i, sd_card_detect_i, sd_bus_grant_i;
reg [31:0] usr_dma_ints_i;

TopLevel UUT(
    wb_clk_i,
    wb_rst_i,
    wbs_stb_i,
    wbs_cyc_i,
    wbs_we_i,
    wbs_sel_i,
    wbs_dat_i,
    wbs_adr_i,
    wbs_ack_o,
    wbs_dat_o,
    la_data_in,
    la_data_out,
    la_oenb,
    user_clock2,
    user_irq,
    sd_miso_i, 
    sd_card_detect_i, 
    sd_bus_grant_i,
    usr_dma_ints_i
);

wire [31:0] address = UUT.Mem.address;
wire [31:0] dataIn = UUT.Mem.dataIn;
wire [31:0] dataOut = UUT.Mem.dataOut;
wire write = UUT.Mem.write;

wire Mcyc = UUT.usr_wb_cyc;
wire Mstb = UUT.usr_wb_stb;
wire Mwe = UUT.usr_wb_we;
wire Mack = UUT.usr_wb_ack;  
wire Mstall = UUT.usr_wb_stall; 
wire [31:0] Madr = UUT.usr_wb_adr;
wire [31:0] Mdati = UUT.usr_wb_dat_mi;
wire [31:0] Mdato = UUT.usr_wb_dat_mo;
wire [3:0] Msel = UUT.usr_wb_sel;
wire Merr = UUT.usr_wb_err;
wire Mint = UUT.usr_dma_int_o;

//wire LUTselwb = UUT.LUT.sel_wb;
//wire [31:0] LUTadri = UUT.LUT.wb4_adr_i;
//wire [31:0] LUTadr = UUT.LUT.address;
//wire [31:0] LUTout = UUT.LUT.dataOut;
//wire [31:0] LUTout2 = UUT.LUT.wb3_intf.per3_dat_o;
//wire [31:0] state3 = UUT.LUT.wb3_intf.current_state;

//wire SDcs = UUT.sd_cs_n_o;
//wire SDack = UUT.sd_sck_o;
//wire SDmosi = UUT.sd_mosi_o;
////wire sd_miso_i, sd_card_detect_i;
//wire SDint = UUT.sd_int_o;
////wire sd_bus_grant_i; // whether or not we can use the SPI port
//wire [31:0] SDdebug = UUT.sd_debug_o; // wires for debugging sd

always #5 wb_clk_i=~wb_clk_i;

initial begin
    #0// Initialize Inputs
    wb_clk_i = 0;
    wb_rst_i = 1;
    wbs_cyc_i = 0;
    wbs_stb_i = 0;
    wbs_we_i = 0;
    wbs_adr_i = 0;
    wbs_dat_i = 0;
    wbs_sel_i = 0;
    usr_dma_ints_i = 0;
    
//    //spi inputs
//    sd_miso_i = 1; //SD card keeps MISO high
//    sd_card_detect_i = 0;
//    sd_bus_grant_i = 0;
    
    #10
    wb_rst_i = 0;
//    sd_card_detect_i = 1;
//    sd_bus_grant_i = 1;
    #10
    wbs_cyc_i = 1;
    
    wbs_stb_i = 1; wbs_adr_i = 32'h30000100;wbs_we_i= 1; wbs_dat_i = 32'hc1400000; #20
    wbs_stb_i = 0; #10
    
    wbs_stb_i = 1; wbs_adr_i = 32'h30000100;wbs_we_i= 0; wbs_dat_i = 32'h00000000; #40
    wbs_stb_i = 0; #10
    
    
    
    
    $stop;
    end
    
 endmodule