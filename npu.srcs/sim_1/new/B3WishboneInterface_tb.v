`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: RHIT
// Engineer: Ben McDaniel
// 
// Create Date: 12/17/2024 12:38:18 PM
// Design Name: B3WishboneInterface_tb
// Module Name: B3WishboneInterface_tb
// Project Name: NPU
// Description: A testbench for the b3 interface, does not test its integration with
//              other modules and assumes single cycle read/writes
//////////////////////////////////////////////////////////////////////////////////


module B3WishboneInterface_tb;

    reg wb3_clk_i;
    reg wb3_rst_i;
    reg wbs3_stb_i;
    reg wbs3_cyc_i;
    reg wbs3_we_i;
    reg [3:0] wbs3_sel_i;
    reg [31:0] wbs3_dat_i;
    reg [31:0] wbs3_adr_i;
    
    wire wbs3_ack_o;
    wire [31:0] wbs3_dat_o;
    
    // IO for peripherals
    wire per_write;
    wire per_read;
    wire [31:0] data_from_per;
    wire [31:0] data_to_per;


    B3WishboneInterface #(
        .PERIPHERAL_ADDR_START(32'h0000),
        .PERIPHERAL_ADDR_END(32'hFFFF)
    ) uut (
        .wb3_clk_i(wb3_clk_i),
        .wb3_rst_i(wb3_rst_i),
        .wbs3_stb_i(wbs3_stb_i),
        .wbs3_cyc_i(wbs3_cyc_i),
        .wbs3_we_i(wbs3_we_i),
        .wbs3_sel_i(wbs3_sel_i),
        .wbs3_dat_i(wbs3_dat_i),
        .wbs3_adr_i(wbs3_adr_i),
        .wbs3_ack_o(wbs3_ack_o),
        .wbs3_dat_o(wbs3_dat_o),
        .per_write(per_write),
        .per_read(per_read),
        .data_from_per(data_from_per),
        .data_to_per(data_to_per)
    );


    reg [1:0] tb_currentState;
    reg [1:0] tb_nextState;
    

    // Assign the states to the testbench signals
    always @(*) begin
        tb_currentState <= uut.currentState;
        tb_nextState <= uut.nextState;
    end

    always begin
        #5 wb3_clk_i = ~wb3_clk_i;
    end

    // Peripheral behavior, this is a test of the interface not its full integration
    assign data_from_per = 32'hDEADBEEF; // Return data when read
    assign data_to_per = (per_write) ? wbs3_dat_i : 32'b0;   // Send data to peripheral when writing

    initial begin
        wb3_clk_i = 1;
        wb3_rst_i = 1;
        wbs3_stb_i = 0;
        wbs3_cyc_i = 0;
        wbs3_we_i = 0;
        wbs3_sel_i = 4'b1111;
        wbs3_dat_i = 32'b0;
        wbs3_adr_i = 32'b0;

        // stop resetting
        #10 wb3_rst_i = 0;
        // nothing happens until strobe and cycle enabled 
        #20;

        // Test Write 
        wbs3_adr_i = 32'h0004;    // Address within the peripheral range
        wbs3_dat_i = 32'hBEEFCAFE; // Data to write
        wbs3_we_i = 1;           // Write enable
        wbs3_stb_i = 1;          // Strobe signal
        wbs3_cyc_i = 1;          // Cycle signal

        // Wait for ack
        #10;


        // Disable strobe and cycle for next operation
        #10 wbs3_stb_i = 0; wbs3_cyc_i = 0;


        // Test Read operation
        wbs3_adr_i = 32'h00ff;    // Address within the peripheral range
        wbs3_we_i = 0;            // Read enable
        wbs3_stb_i = 1;           // Strobe signal
        wbs3_cyc_i = 1;           // Cycle signal

        // Wait for the acknowledgment
        #10;

        #30 wbs3_stb_i = 0; wbs3_cyc_i = 0;


        $finish;
    end

endmodule

