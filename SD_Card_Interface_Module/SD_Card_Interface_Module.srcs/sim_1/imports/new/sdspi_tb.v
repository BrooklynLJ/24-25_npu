`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Team 08
// Engineer: Josh Schrock
// 
// Create Date: 1/22/2025 7:31:18 PM
// Module Name: sdspi_tb
// Description: Testbench for sdspi using B4 wishbone bus
//
//////////////////////////////////////////////////////////////////////////////////


module sdspi_tb();

reg i_clk, i_sd_reset;

// Wishbone interface
reg	i_wb_cyc, i_wb_stb, i_wb_we;
reg [1:0]	i_wb_addr;
reg [31:0]	i_wb_data;
reg [3:0]	i_wb_sel;
wire o_wb_stall;
wire o_wb_ack;
wire [31:0]	o_wb_data;

// SDCard interface
wire o_cs_n, o_sck, o_mosi;
reg i_miso, i_card_detect;

// Our interrupt
wire o_int;
// .. and whether or not we can use the SPI port
reg i_bus_grant;
// And some wires for debugging it all
//
wire [31:0]	o_debug;
    // }}}


sdspi #(.POWERUP_IDLE(0), .STARTUP_CLOCKS(0), .INITIAL_CLKDIV(8'h01)) UUT 
(
    i_clk, i_sd_reset,
    
    // Wishbone interface
    i_wb_cyc, i_wb_stb, i_wb_we,
    i_wb_addr,
    i_wb_data,
    i_wb_sel,
    o_wb_stall,
    o_wb_ack,
    o_wb_data,
    
    // SDCard interface
    o_cs_n, o_sck, o_mosi,
    i_miso, i_card_detect,
    
    // Our interrupt
    o_int,
    // .. and whether or not we can use the SPI port
    i_bus_grant,
    // And some wires for debugging it all
    //
    o_debug
        // }}}
	);
	
always #5 i_clk=~i_clk;

// Initial block for test stimulus
initial begin
    #0// Initialize Inputs
    //wishbone inputs
    i_clk = 0;
    i_sd_reset = 1;
    i_wb_cyc = 0;
    i_wb_stb = 0;
    i_wb_we = 0;
    i_wb_addr = 0;
    i_wb_data = 0;
    i_wb_sel = 0;
    
    //spi inputs
    i_miso = 1; //SD card keeps MISO high
    i_card_detect = 0;
    i_bus_grant = 0;
    i_wb_cyc = 1;

    // Wait for global reset
    #10;
    i_sd_reset = 0;
    i_card_detect = 1;
    i_bus_grant = 1;
    //Start configuration
    //Simulate SD_WAIT_WHILE_BUSY
    #20;
    //0x00 = CMD address, data=SD_CLEARERR=0x08000
    wb_send(8'h00, 32'h00008000);
    //Simulate SD_WAIT_WHILE_BUSY
    #20;
    
    //0x01 = DATA address, data=clock_divide=0x063 chose 0x0 for speed
    wb_send(8'h01, 32'h00090000);
    //0x00 = CMD address, data=SD_SETAUX=0x0ff
    wb_send(8'h00, 32'h000000ff);
    #20;
    
    //0x01 = DATA address, data=0
    wb_send(8'h01, 32'h00000000);
    //0x00 = CMD address, data=SD_GO_IDLE=0x48040
    wb_send(8'h00, 32'h00048040);
    //Simulate SD_WAIT_WHILE_BUSY
    #2000;
    
    //Some cards cannot accept CMD1
    //0x01 = DATA address, data=SEND_OP_COND=0x40000000
    wb_send(8'h01, 32'h40000000);
    //0x00 = CMD address, data=SD_CMD+1=0x041
    wb_send(8'h00, 32'h00000041);
    //Simulate SD_WAIT_WHILE_BUSY
    #100;
    
    //0x01 = DATA address, data=VOLTAGE=0x1a5
    wb_send(8'h01, 32'h000001a5);
    //0x00 = CMD address, data=SD_CMD+8=0x048
    wb_send(8'h00, 32'h00000048);
    //Simulate SD_WAIT_WHILE_BUSY
    #100;
            
    $finish;
end

// Sets up the config files for the DMA 
// (Control register, length register, src address, dst address)
task wb_send(input [1:0] addr, input [31:0] data);
    begin
        // Start Wishbone cycle
        //i_wb_cyc = 1;
        i_wb_stb = 1;
        i_wb_we = 1; // Write operation
        i_wb_sel = 4'b1111; // 32 bits activated 
        
        // Write to the Length Register
        i_wb_addr = addr; // Length register address
        i_wb_data = data;
        #10; // Wait for the transaction to complete

        // End Wishbone Cycle
        //i_wb_cyc = 0;
        i_wb_stb = 0;
        i_wb_we = 0;
        i_wb_sel = 4'b0000;
        #10;
    end
endtask

endmodule
