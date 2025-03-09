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

//wire [31:0] Memaddress = UUT.Mem.address;
//wire [31:0] MemdataIn = UUT.Mem.dataIn;
//wire [31:0] MemdataOut = UUT.Mem.dataOut;
//wire [31:0] Memaddressb3 = UUT.Mem.b3_adr;
//wire [31:0] MemdataInb3 = UUT.Mem.b3_dataIn;
//wire [31:0] MemdataOutb3 = UUT.Mem.b3_dataOut;
//wire Memwrite = UUT.Mem.write;
//wire Memprocess = UUT.Mem.process;
//wire Memselwb = UUT.Mem.mem_arb.sel_wb;
//wire [2:0] MemB4curState = UUT.Mem.wb3_intf.current_state;
//wire [2:0] MemB4nextState = UUT.Mem.wb3_intf.next_state;
//wire [2:0] MemARBcurState = UUT.Mem.mem_arb.current_state;
//wire [2:0] MemARBnextState = UUT.Mem.mem_arb.next_state;
//wire [2:0] MemARBcounter = UUT.Mem.mem_arb.counter;

//wire [31:0] addressReg = UUT.LUT.lut_arb.address_reg;
//wire [31:0] dataInReg = UUT.LUT.lut_arb.dataIn_reg;
//wire writeReg = UUT.LUT.lut_arb.write_reg;
//wire [31:0] waitReg = UUT.LUT.lut_arb.wait_reg;
//wire [31:0] dataOutReg = UUT.LUT.lut_arb.dataOut_reg;

//wire [31:0] address = UUT.LUT.address;
//wire [31:0] dataIn = UUT.LUT.dataIn;
//wire [31:0] dataOut = UUT.LUT.dataOut;
//wire write = UUT.LUT.write;
//wire process = UUT.LUT.process;
//wire selwb = UUT.LUT.lut_arb.sel_wb;
//wire [2:0] B3curState = UUT.LUT.wb3_intf.current_state;
//wire [2:0] B3nextState = UUT.LUT.wb3_intf.next_state;
//wire [2:0] ARBcurState = UUT.LUT.lut_arb.current_state;
//wire [2:0] ARBnextState = UUT.LUT.lut_arb.next_state;
//wire [2:0] ARBcounter = UUT.LUT.lut_arb.counter;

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
    
    Initialize_Memory();
    #60

    // Start the DMA Config Operation
    B3_dma_config(32'h00000000, 32'h00000080, 32'h30000100, 32'h50001100); // Example arguments
    #1500
    
    // Start the DMA Config Operation
    B3_dma_config(32'h00000000, 32'h00000080, 32'h30000200, 32'h50001200); // Example arguments
    #1500
    
    // Start the DMA Config Operation
    B3_dma_config(32'h00000000, 32'h00000080, 32'h30000300, 32'h50001300); // Example arguments
    #1500
    
    wb_send_LUT(32'h50001000, 32'hbe9a2681);
    #30
    
    wb_send_LUT(32'h50001000, 32'h40a00000);
    #30
    
    wb_send_LUT(32'h50001000, 32'hc13773a1);
    #30
    
    wb_send_LUT(32'h50001000, 32'h40c00000);
    #30
    
    // Start the DMA Config Operation
    //Write
    B3_dma_config(32'h00000000, 32'h00000004, 32'h30000400, 32'h50001000); // Example arguments
    #100
    //Read 
    B3_dma_config(32'h00000000, 32'h00000004, 32'h50001000, 32'h30000500); // Example arguments
    #100
    
    // Start the DMA Config Operation
    //write
    B3_dma_config(32'h00000000, 32'h00000004, 32'h30000404, 32'h50001000); // Example arguments
    #100
    //Read 
    B3_dma_config(32'h00000000, 32'h00000004, 32'h50001000, 32'h30000504); // Example arguments
    #100
    
    // Start the DMA Config Operation
    //write
    B3_dma_config(32'h00000000, 32'h00000004, 32'h30000408, 32'h50001000); // Example arguments
    #100
    //Read 
    B3_dma_config(32'h00000000, 32'h00000004, 32'h50001000, 32'h30000508); // Example arguments
    #100
    
    // Start the DMA Config Operation
    //write
    B3_dma_config(32'h00000000, 32'h00000004, 32'h3000040c, 32'h50001000); // Example arguments
    #100
    //Read 
    B3_dma_config(32'h00000000, 32'h00000004, 32'h50001000, 32'h3000050c); // Example arguments
    #100
    
    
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
        #10; // Wait for the transaction to complete
        wbs_we_i = 0; // Write operation
        wbs_sel_i = 4'b1111; // 32 bits activated 
        
        // Write to the Length Register
        wbs_adr_i = addr; // Length register address
        wbs_dat_i = 32'b0;
        #50;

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

// Initialized RAM
task Initialize_Memory();
    begin

    wbs_stb_i = 1; wbs_adr_i = 32'h30000100;wbs_we_i= 1; wbs_dat_i = 32'hc1400000; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000104;wbs_we_i= 1; wbs_dat_i = 32'hc1339ce7; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000108;wbs_we_i= 1; wbs_dat_i = 32'hc12739ce; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000010c;wbs_we_i= 1; wbs_dat_i = 32'hc11ad6b6; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000110;wbs_we_i= 1; wbs_dat_i = 32'hc10e739d; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000114;wbs_we_i= 1; wbs_dat_i = 32'hc1021084; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000118;wbs_we_i= 1; wbs_dat_i = 32'hc0eb5ad7; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000011c;wbs_we_i= 1; wbs_dat_i = 32'hc0d294a5; #20
    wbs_stb_i = 0; #10    
    wbs_stb_i = 1; wbs_adr_i = 32'h30000120;wbs_we_i= 1; wbs_dat_i = 32'hc0b9ce74; #20
    wbs_stb_i = 0; #10  
    wbs_stb_i = 1; wbs_adr_i = 32'h30000124;wbs_we_i= 1; wbs_dat_i = 32'hc0a10842; #20
    wbs_stb_i = 0; #10  
    wbs_stb_i = 1; wbs_adr_i = 32'h30000128;wbs_we_i= 1; wbs_dat_i = 32'hc0884211; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000012c;wbs_we_i= 1; wbs_dat_i = 32'hc05ef7be; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000130;wbs_we_i= 1; wbs_dat_i = 32'hc02d6b5b; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000134;wbs_we_i= 1; wbs_dat_i = 32'hbff7bdef; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000138;wbs_we_i= 1; wbs_dat_i = 32'hbf94a529; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000013c;wbs_we_i= 1; wbs_dat_i = 32'hbec6318c; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000140;wbs_we_i= 1; wbs_dat_i = 32'h3ec6318c; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000144;wbs_we_i= 1; wbs_dat_i = 32'h3f94a529; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000148;wbs_we_i= 1; wbs_dat_i = 32'h3ff7bdef; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000014c;wbs_we_i= 1; wbs_dat_i = 32'h402d6b5b; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000150;wbs_we_i= 1; wbs_dat_i = 32'h405ef7be; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000154;wbs_we_i= 1; wbs_dat_i = 32'h40884211; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000158;wbs_we_i= 1; wbs_dat_i = 32'h40a10842; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000015c;wbs_we_i= 1; wbs_dat_i = 32'h40b9ce74; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000160;wbs_we_i= 1; wbs_dat_i = 32'h40d294a5; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000164;wbs_we_i= 1; wbs_dat_i = 32'h40eb5ad7; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000168;wbs_we_i= 1; wbs_dat_i = 32'h41021084; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000016c;wbs_we_i= 1; wbs_dat_i = 32'h410e739d; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000170;wbs_we_i= 1; wbs_dat_i = 32'h411ad6b6; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000174;wbs_we_i= 1; wbs_dat_i = 32'h412739ce; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000178;wbs_we_i= 1; wbs_dat_i = 32'h41339ce7; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000017c;wbs_we_i= 1; wbs_dat_i = 32'h41400000; #20
    wbs_stb_i = 0; #10
    
    //initialize m table
    wbs_stb_i = 1; wbs_adr_i = 32'h30000200;wbs_we_i= 1; wbs_dat_i = 32'h2d0300f8; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000204;wbs_we_i= 1; wbs_dat_i = 32'h2d4060f1; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000208;wbs_we_i= 1; wbs_dat_i = 32'h2d8d106e; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000020c;wbs_we_i= 1; wbs_dat_i = 32'h2dce77a8; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000210;wbs_we_i= 1; wbs_dat_i = 32'h2e16a99c; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000214;wbs_we_i= 1; wbs_dat_i = 32'h2e5af5bd; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000218;wbs_we_i= 1; wbs_dat_i = 32'h2e9e2423; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000021c;wbs_we_i= 1; wbs_dat_i = 32'h2ee26e13; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000220;wbs_we_i= 1; wbs_dat_i = 32'h2f2013fd; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000224;wbs_we_i= 1; wbs_dat_i = 32'h2f5e5c5d; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000228;wbs_we_i= 1; wbs_dat_i = 32'h2f96b166; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000022c;wbs_we_i= 1; wbs_dat_i = 32'h2fc5978a; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000230;wbs_we_i= 1; wbs_dat_i = 32'h2ff82098; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000234;wbs_we_i= 1; wbs_dat_i = 32'h30139b48; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000238;wbs_we_i= 1; wbs_dat_i = 32'h3024bece; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000023c;wbs_we_i= 1; wbs_dat_i = 32'h302b4298; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000240;wbs_we_i= 1; wbs_dat_i = 32'h30255ee9; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000244;wbs_we_i= 1; wbs_dat_i = 32'h3014b0d0; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000248;wbs_we_i= 1; wbs_dat_i = 32'h2ffab81f; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000024c;wbs_we_i= 1; wbs_dat_i = 32'h2fc8292a; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000250;wbs_we_i= 1; wbs_dat_i = 32'h2f98f436; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000254;wbs_we_i= 1; wbs_dat_i = 32'h2f62086a; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000258;wbs_we_i= 1; wbs_dat_i = 32'h2f22e602; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000025c;wbs_we_i= 1; wbs_dat_i = 32'h2ee69932; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000260;wbs_we_i= 1; wbs_dat_i = 32'h2ea123f7; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000264;wbs_we_i= 1; wbs_dat_i = 32'h2e5f329a; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000268;wbs_we_i= 1; wbs_dat_i = 32'h2e199e6b; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000026c;wbs_we_i= 1; wbs_dat_i = 32'h2dd28e83; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000270;wbs_we_i= 1; wbs_dat_i = 32'h2d8fe039; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000274;wbs_we_i= 1; wbs_dat_i = 32'h2d443acf; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000278;wbs_we_i= 1; wbs_dat_i = 32'h2d05a248; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000027c;wbs_we_i= 1; wbs_dat_i = 32'h2cb5d776; #20
    wbs_stb_i = 0; #10
   
    //initialize b table
    wbs_stb_i = 1; wbs_adr_i = 32'h30000300;wbs_we_i= 1; wbs_dat_i = 32'h2edf6c30; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000304;wbs_we_i= 1; wbs_dat_i = 32'h2f1ac5d1; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000308;wbs_we_i= 1; wbs_dat_i = 32'h2f556648; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000030c;wbs_we_i= 1; wbs_dat_i = 32'h2f924217; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000310;wbs_we_i= 1; wbs_dat_i = 32'h2fc70ab8; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000314;wbs_we_i= 1; wbs_dat_i = 32'h3006386d; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000318;wbs_we_i= 1; wbs_dat_i = 32'h3032f513; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000031c;wbs_we_i= 1; wbs_dat_i = 32'h306b2160; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000320;wbs_we_i= 1; wbs_dat_i = 32'h30979427; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000324;wbs_we_i= 1; wbs_dat_i = 32'h30bec1ae; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000328;wbs_we_i= 1; wbs_dat_i = 32'h30e8d17e; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000032c;wbs_we_i= 1; wbs_dat_i = 32'h3108d53a; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000330;wbs_we_i= 1; wbs_dat_i = 32'h3119f322; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000334;wbs_we_i= 1; wbs_dat_i = 32'h3125576a; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000338;wbs_we_i= 1; wbs_dat_i = 32'h312a5136; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000033c;wbs_we_i= 1; wbs_dat_i = 32'h312af29c; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000340;wbs_we_i= 1; wbs_dat_i = 32'h312b8484; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000344;wbs_we_i= 1; wbs_dat_i = 32'h31305c39; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000348;wbs_we_i= 1; wbs_dat_i = 32'h313ba643; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000034c;wbs_we_i= 1; wbs_dat_i = 32'h314cc62b; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000350;wbs_we_i= 1; wbs_dat_i = 32'h316154f8; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000354;wbs_we_i= 1; wbs_dat_i = 32'h317696c7; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000358;wbs_we_i= 1; wbs_dat_i = 32'h3185390f; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000035c;wbs_we_i= 1; wbs_dat_i = 32'h318ddc1f; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000360;wbs_we_i= 1; wbs_dat_i = 32'h3195006f; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000364;wbs_we_i= 1; wbs_dat_i = 32'h319ab1ea; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000368;wbs_we_i= 1; wbs_dat_i = 32'h319f1d22; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000036c;wbs_we_i= 1; wbs_dat_i = 32'h31a279e8; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000370;wbs_we_i= 1; wbs_dat_i = 32'h31a4ff34; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000374;wbs_we_i= 1; wbs_dat_i = 32'h31a6dd7b; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000378;wbs_we_i= 1; wbs_dat_i = 32'h31a83cd3; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000037c;wbs_we_i= 1; wbs_dat_i = 32'h31a93d1a; #20
    wbs_stb_i = 0; #10
    
    //initialize check variables
    wbs_stb_i = 1; wbs_adr_i = 32'h30000400;wbs_we_i= 1; wbs_dat_i = 32'hbe9a2681; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000404;wbs_we_i= 1; wbs_dat_i = 32'h40a00000; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h30000408;wbs_we_i= 1; wbs_dat_i = 32'hc13773a1; #20
    wbs_stb_i = 0; #10
    wbs_stb_i = 1; wbs_adr_i = 32'h3000040c;wbs_we_i= 1; wbs_dat_i = 32'h40c00000; #20
    wbs_stb_i = 0;
        
    end
endtask

endmodule
