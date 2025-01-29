`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/30/2024 10:00:13 AM
// Design Name: 
// Module Name: TopLevel
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module TopLevel #(
    parameter BITS = 32
)(


//Part of Actual Userspace Def, not needed for our implementation
//`ifdef USE_POWER_PINS
//    inout vdda1,	// User area 1 3.3V supply
//    inout vdda2,	// User area 2 3.3V supply
//    inout vssa1,	// User area 1 analog ground
//    inout vssa2,	// User area 2 analog ground
//    inout vccd1,	// User area 1 1.8V supply
//    inout vccd2,	// User area 2 1.8v supply
//    inout vssd1,	// User area 1 digital ground
//    inout vssd2,	// User area 2 digital ground
//`endif

    // Wishbone Device ports (WB MI A)
    input wire wb_clk_i,
    input wire wb_rst_i,
    input wire wbs_stb_i,
    input wire wbs_cyc_i,
    input wire wbs_we_i,
    input wire [3:0] wbs_sel_i,
    input wire [31:0] wbs_dat_i,
    input wire [31:0] wbs_adr_i,
    output wire wbs_ack_o,
    output wire [31:0] wbs_dat_o,

    // Logic Analyzer Signals
    input  wire [127:0] la_data_in,
    output wire [127:0] la_data_out,
    input  wire [127:0] la_oenb,





// TODO- Understand and implement these
//    // IOs
//    input  [`MPRJ_IO_PADS-1:0] io_in,
//    output [`MPRJ_IO_PADS-1:0] io_out,
//    output [`MPRJ_IO_PADS-1:0] io_oeb,

    // Analog (direct connection to GPIO pad---use with caution)
    // Note that analog I/O is not available on the 7 lowest-numbered
    // GPIO pads, and so the analog_io indexing is offset from the
    // GPIO indexing by 7 (also upper 2 GPIOs do not have analog_io).
//    inout [`MPRJ_IO_PADS-10:0] analog_io,


//Temp def of IOs, REPLACE WITH ABOVE
    //TODO

    // Independent clock (on independent integer divider)
    input wire user_clock2,

    // User maskable interrupt signals
    output wire [2:0] user_irq
);

//Assign Address Space
//this will be the top 8 bits of the address
localparam [7:0] ADDR_MEMORY = 8'h30,
                 ADDR_DMA = 8'h40,
                 ADDR_LUT = 8'h50,
                 ADDR_SD = 8'h60,
                 ADDR_SYNAPTIC = 8'h70;

//Assign Strobes for Wishbone
//Management Strobes (B3, from CORE)
wire memory_stb = (wbs_stb_i)&&(wbs_adr_i[31:24]==ADDR_MEMORY);
wire dma_stb = (wbs_stb_i)&&(wbs_adr_i[31:24]==ADDR_DMA);
wire lut_stb = (wbs_stb_i)&&(wbs_adr_i[31:24]==ADDR_LUT);
//Userspace Strobes (B4, from DMA)
wire sd_stb = (usr_wb_stb)&&(wbs_adr_i[31:24]==ADDR_SD);
wire synaptic_stb = (usr_wb_stb)&&(wbs_adr_i[31:24]==ADDR_SYNAPTIC);

//Userspace Wishbone wires (B4 wishbone, DMA controlled)
   wire usr_wb_clk = wb_clk_i; //same clock for now
   wire usr_wb_rst = wb_rst_i; //same reset for now
   wire usr_wb_cyc;
   wire usr_wb_stb;
   wire usr_wb_we;
   wire usr_wb_ack;  
   wire usr_wb_stall; 
   wire [31:0] usr_wb_adr;
   wire [31:0] usr_wb_dat_mi;
   wire [31:0] usr_wb_dat_mo;
   wire [3:0] usr_wb_sel;
   wire usr_wb_err;
   
   //DMA interrupts
   wire usr_dma_ints_i;
   wire usr_dma_int_o;
   
   //SD wires
    wire sd_cs_n_o, sd_sck_o, sd_mosi_o;
    wire sd_miso_i, sd_card_detect_i;
    wire sd_int_o;
	wire sd_bus_grant_i; // whether or not we can use the SPI port
	wire [31:0] sd_debug_o; // wires for debugging sd
    


//Internal Module Defs


UserSpaceWBSYSCON SYSCON(
    .CLK_IN(user_clock2),
    .Reset(usr_wb_rst),
    .WB_CLK(usr_wb_clk)
);


zipdma DMA(

//Management Space WB (B3 peripheral)
.i_clk(wb_clk_i), .i_reset(wb_rst_i), .i_swb_cyc(wbs_cyc_i), .i_swb_stb(dma_stb), 
.i_swb_we(wbs_we_i), .i_swb_addr(wbs_adr_i[4:3]), .i_swb_data(wbs_dat_i), .i_swb_sel(wbs_sel_i), 
.o_swb_ack(wbs_ack_o), .o_swb_data(wbs_dat_o),

//User Space WB (B4 Controller)
   .o_mwb_cyc(usr_wb_cyc),
   .o_mwb_stb(usr_wb_stb),
   .o_mwb_we(usr_wb_we),
   .o_mwb_addr(usr_wb_adr),
   .o_mwb_data(usr_wb_dat_mo),
   .o_mwb_sel(usr_wb_sel),
   .i_mwb_stall(usr_wb_stall),
   .i_mwb_ack(usr_wb_ack),
   .i_mwb_data(usr_wb_dat_mi),
   .i_mwb_err(usr_wb_err),
   .i_dev_ints(usr_dma_ints_i),
   .o_interrupt(usr_dma_int_o)
);


MainMemory Mem(.Clock(user_clock2), 

//Management Space WB
.wb_clk_i(wb_clk_i), .wb_rst_i(wb_rst_i), .wbs_stb_i(wbs_stb_i), .wbs_cyc_i(wbs_cyc_i), 
.wbs_we_i(wbs_we_i), .wbs_dat_i(wbs_dat_i), .wbs_adr_i(wbs_adr_i), .wbs_ack_o(wbs_ack_o),
.wbs_dat_o(wbs_dat_o), .wbs_sel_i(wbs_sel_i),


//User Space WB
    .ADR_I(usr_wb_adr),
    .DAT_I(usr_wb_dat_mo),
    .DAT_O(usr_wb_dat_mi),
    .WE_I(usr_wb_we),
    .SEL_I(usr_wb_sel),
    .STB_I(usr_wb_stb),
    .ACK_O(usr_wb_ack),
    .CYC_I(usr_wb_cyc),
   .RST_I(usr_wb_rst),
   .CLK_I(usr_wb_clk)
);


sdspi SD(

//User Space WB
   .i_clk(usr_wb_clk),
   .i_sd_reset(usr_wb_rst),
   .i_wb_cyc(usr_wb_cyc),
   .i_wb_stb(sd_stb),
   .i_wb_we(usr_wb_we),
   .i_wb_addr(usr_wb_adr[4:3]),
   .i_wb_data(usr_wb_dat_mo),
   .i_wb_sel(usr_wb_sel),
   .o_wb_stall(usr_wb_stall),
   .o_wb_ack(usr_wb_ack),
   .o_wb_data(usr_wb_dat_mi),
   
//SD etc
    .o_cs_n(sd_cs_n_o),
    .o_sck(sd_sck_o), 
    .o_mosi(sd_mosi_o),
    .i_miso(sd_miso_i), 
    .i_card_detect(sd_card_detect_i),
    .o_int(sd_int_o),
	.i_bus_grant(sd_bus_grant_i),
	.o_debug(sd_debug_o)
);


SynapticModule SynMod(.Clock(user_clock2),  .irq(user_irq[1]),



//User Space WB
    .ADR_I(usr_wb_adr),
    .DAT_I(usr_wb_dat_mo),
    .DAT_O(usr_wb_dat_mi),
    .WE_I(usr_wb_we),
    .SEL_I(usr_wb_sel),
    .STB_I(usr_wb_stb),
    .ACK_O(usr_wb_ack),
    .CYC_I(usr_wb_cyc),
   .RST_I(usr_wb_rst),
   .CLK_I(usr_wb_clk)
);


LUT LUTAccel(.Clock(user_clock2),

//Management Space WB
.wb_clk_i(wb_clk_i), .wb_rst_i(wb_rst_i), .wbs_stb_i(wbs_stb_i), .wbs_cyc_i(wbs_cyc_i), 
.wbs_we_i(wbs_we_i), .wbs_dat_i(wbs_dat_i), .wbs_adr_i(wbs_adr_i), .wbs_ack_o(wbs_ack_o),
.wbs_dat_o(wbs_dat_o), .wbs_sel_i(wbs_sel_i),



//User Space WB
    .ADR_I(usr_wb_adr),
    .DAT_I(usr_wb_dat_mo),
    .DAT_O(usr_wb_dat_mi),
    .WE_I(usr_wb_we),
    .SEL_I(usr_wb_sel),
    .STB_I(usr_wb_stb),
    .ACK_O(usr_wb_ack),
    .CYC_I(usr_wb_cyc),
   .RST_I(usr_wb_rst),
   .CLK_I(usr_wb_clk)
);







endmodule
