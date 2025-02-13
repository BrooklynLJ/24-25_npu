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


module DMA_LUT_tb();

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

wire LUTselwb = UUT.LUT.sel_wb;
wire [31:0] LUTadri = UUT.LUT.wb4_adr_i;
wire [31:0] LUTadr = UUT.LUT.address;
wire [31:0] LUTout = UUT.LUT.dataOut;
wire [31:0] LUTout2 = UUT.LUT.wb3_intf.per3_dat_o;
wire [31:0] state3 = UUT.LUT.wb3_intf.current_state;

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

    // Start the DMA Config Operation
    B3_dma_config(32'h00000000, 32'h00000080, 32'h30000080, 32'h50001100); // Example arguments
    #750
    
    // Start the DMA Config Operation
    B3_dma_config(32'h00000000, 32'h00000080, 32'h30000100, 32'h50001200); // Example arguments
    #750
    
    // Start the DMA Config Operation
    B3_dma_config(32'h00000000, 32'h00000080, 32'h30000180, 32'h50001300); // Example arguments
    #750
    
    wb_send_LUT(32'h50001000, 32'hbe9a2681);
    #30
    
    wb_send_LUT(32'h50001000, 32'h40a00000);
    #30
    
    wb_send_LUT(32'h50001000, 32'hc13773a1);
    #30
    
    wb_send_LUT(32'h50001000, 32'h40c00000);
    #30
    
    // Start the DMA Config Operation
    B3_dma_config(32'h00000000, 32'h00000004, 32'h30000028, 32'h50001000); // Example arguments
    #120
    
    // Start the DMA Config Operation
    B3_dma_config(32'h00000000, 32'h00000004, 32'h3000002c, 32'h50001000); // Example arguments
    #120
    
    // Start the DMA Config Operation
    B3_dma_config(32'h00000000, 32'h00000004, 32'h30000030, 32'h50001000); // Example arguments
    #120
    
    // Start the DMA Config Operation
    B3_dma_config(32'h00000000, 32'h00000004, 32'h30000034, 32'h50001000); // Example arguments
    #120
    
    
    $stop;
    
end

// Sets up the config files for the DMA 
// (Control register, length register, src address, dst address)
task wb_send(input [31:0] addr, input [31:0] data);
    begin
        // Start Wishbone cycle
        //i_wb_cyc = 1;
        wbs_stb_i = 1;
        wbs_we_i = 1; // Write operation
        wbs_sel_i = 4'b1111; // 32 bits activated 
        
        // Write to the Length Register
        wbs_adr_i = addr; // Length register address
        wbs_dat_i = data;
        #10; // Wait for the transaction to complete

        // End Wishbone Cycle
        //i_wb_cyc = 0;
        wbs_stb_i = 0;
        wbs_we_i = 0;
        wbs_sel_i = 4'b0000;
        #10;
    end
endtask

task wb_send_LUT(input [31:0] addr, input [31:0] data);
    begin
        // Start Wishbone cycle
        //i_wb_cyc = 1;
        wbs_stb_i = 1;
        wbs_we_i = 1; // Write operation
        wbs_sel_i = 4'b1111; // 32 bits activated 
        
        // Write to the Length Register
        wbs_adr_i = addr; // Length register address
        wbs_dat_i = data;
        #70; // Wait for the transaction to complete

        // End Wishbone Cycle
        //i_wb_cyc = 0;
        wbs_stb_i = 0;
        wbs_we_i = 0;
        wbs_sel_i = 4'b0000;
        #10;
    end
endtask

// Sets up the config files for the DMA 
// (Control register, length register, src address, dst address)
task B3_dma_config(input [31:0] control_value, input [31:0] length_value, input [31:0] from_value, input [31:0] to_value);
    begin

        // Write to the Length Register
        wb_send(32'h4000000c, length_value);

        // Write to the Destination Register    
        wb_send(32'h40000008, to_value);   
        
        // Write to the Source Register
        wb_send(32'h40000004, from_value); 
        
        // Write to the Control Register
        wb_send(32'h40000000, control_value);
        
    end
endtask

endmodule
