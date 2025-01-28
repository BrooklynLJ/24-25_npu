`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Team 08
// Engineer: Josh Schrock
// 
// Create Date: 1/14/2025 8:28:02 PM
// Module Name: zipdma_tb
// Description: Testbench for zipdma using B3 wishbone bus
//
//////////////////////////////////////////////////////////////////////////////////


module zipdma_tb();

// Peripheral port
reg i_clk, i_reset;
reg i_swb_cyc, i_swb_stb, i_swb_we;
reg [1:0] i_swb_addr;
reg [31:0] i_swb_data;
reg [3:0] i_swb_sel;
wire o_swb_ack;
wire [31:0] o_swb_data;

//Controller port
wire o_mwb_cyc, o_mwb_stb, o_mwb_we;
wire [27:0] o_mwb_addr;
wire [31:0] o_mwb_data;
wire [3:0] o_mwb_sel;
reg i_mwb_stall, i_mwb_ack;
reg [31:0] i_mwb_data;
reg i_mwb_err;

//interrupts 
reg [31:0] i_dev_ints;
wire o_interrupt;


zipdma UUT(
        i_clk, i_reset,
		// Slave port ***UPDATED FOR WISHBONE B3***
		// {{{
		// Slave/control wishbone inputs ***UPDATED FOR WISHBONE B3***
		i_swb_cyc, i_swb_stb, i_swb_we,
		i_swb_addr,
		i_swb_data,
		i_swb_sel,
		// Slave/control wishbone outputs ***UPDATED FOR WISHBONE B3***
		o_swb_ack,
		o_swb_data,
		// }}}
		// Master/DMA port
		// {{{
		o_mwb_cyc, o_mwb_stb, o_mwb_we,
		o_mwb_addr,
		o_mwb_data,
		o_mwb_sel,
		// Master/DMA wishbone responses from the bus
		i_mwb_stall, i_mwb_ack,
		i_mwb_data,
		i_mwb_err,
		// }}}
		// The interrupt device interrupt lines
		i_dev_ints,
		// An interrupt to be set upon completion
		o_interrupt
		// }}}
	);
	
always #5 i_clk=~i_clk;

// Initial block for test stimulus
initial begin
    #0// Initialize Inputs
    i_clk = 0;
    i_reset = 1;
    i_swb_cyc = 0;
    i_swb_stb = 0;
    i_swb_we = 0;
    i_swb_addr = 0;
    i_swb_data = 0;
    i_swb_sel = 1;
    i_mwb_stall = 0;
    i_mwb_ack = 0;
    i_mwb_data = 32'h00000000;
    i_mwb_err = 0;
    i_dev_ints = 0;

    // Wait for global reset
    #10;
    // Start the DMA Config Operation
    B3_dma_config(32'h00000000, 32'h00000010, 32'h00001000, 32'h00008000); // Example arguments
    //Start Dma response
    B4_dma_response(32'hdeadbeef, 32'hcafeface, 32'hca11ab1e, 32'hba5eba11);   
            
    $finish;
end

// Sets up the config files for the DMA 
// (Control register, length register, src address, dst address)
task B3_dma_config(input [31:0] control_value, input [31:0] length_value, input [31:0] from_value, input [31:0] to_value);
    begin
        // Ensure Wishbone cycle is not active
        i_reset = 0;
        i_swb_cyc = 0;
        i_swb_stb = 0;
        i_swb_sel = 4'b1111; // 32 bits activated 
        #10;

        // Start Wishbone cycle
        i_swb_cyc = 1;
        i_swb_stb = 1;
        i_swb_we = 1; // Write operation
        
        // Write to the Length Register
        i_swb_addr = 2'b11; // Length register address
        i_swb_data = length_value;
        #10; // Wait for the transaction to complete

        // Write to the Destination Register       
        i_swb_addr = 2'b10; // config dst reg address
        i_swb_data = to_value;  // address of dst
        #10; // Wait for the transaction to complete
        
        // Write to the Source Register
        i_swb_addr = 2'b01; //config reg src address
        i_swb_data = from_value; // src address 2
        #10; // Wait for the transaction to complete
        
        // Write to the Control Register
        i_swb_addr = 2'b00; // Control register address
        i_swb_data = control_value;
        #10; // Wait for the transaction to complete

        // End Wishbone Cycle
        i_swb_addr = 2'b00;
        i_swb_cyc = 0;
        i_swb_stb = 0;
        i_swb_we = 0;
        i_swb_sel = 4'b0000;
    end
endtask

// Starts a read task for the DMA
task B4_dma_response(input [31:0] data1, input [31:0] data2, input [31:0] data3, input [31:0] data4);
    begin
        #40; //B4 controller bus needs 4 cycles to send stb and cycle signals
        
        // simulate sending 4 32-bit words to DMA
        i_mwb_data = data1;
        i_mwb_ack = 1;
        #10;
        i_mwb_data = data2;
        i_mwb_ack = 1;
        #10;
        i_mwb_data = data3;
        i_mwb_ack = 1;
        #10;
        i_mwb_data = data4;
        i_mwb_ack = 1;
        #10;
        i_mwb_data = 32'h00000000;
        i_mwb_ack = 0;
        
        #40; // wait for data to be sent through DMA to destination address
        
        // recieve response from DMA write
        i_mwb_ack = 1;
        #40; //send 4 acks
        
        i_mwb_ack = 0;
        #30; // wait for DMA interrupt to come on
        
    end
endtask

endmodule
