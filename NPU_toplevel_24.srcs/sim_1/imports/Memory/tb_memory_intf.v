`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/09/2025 06:28:31 PM
// Design Name: 
// Module Name: tb_memory_intf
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


module tb_memory_intf;
        
    reg clk;
    reg rst;
    
    // Wishbone B4 signals
    reg stb;
    reg cyc;
    reg we;
    reg [3:0] sel;
    reg [31:0] adr;
    reg [31:0] data;
    
    // Wishbone B3 signals
    reg wb3_stb;
    reg wb3_cyc;
    reg wb3_we;
    reg [31:0] wb3_adr;
    reg [31:0] wb3_data;
    
    
        // Instantiate the LUT module which instantiates both B3 and B4 interfaces
    memory_intf uut (
        .clock(clk),
        .reset(rst),

        // B3 Interface
        .wb3_stb_i(wb3_stb),
        .wb3_cyc_i(wb3_cyc),
        .wb3_we_i(wb3_we),
        .wb3_adr_i(wb3_adr),
        .wb3_dat_i(wb3_data),
        .wb3_sel_i(sel),
        
         // B4 Interface
        .wb4_stb_i(stb),
        .wb4_cyc_i(cyc),
        .wb4_we_i(we),
        .wb4_adr_i(adr),
        .wb4_sel_i(sel),
        .wb4_dat_i(data)
    );
    
    
    wire selected_bus = uut.sel_wb;
    
    wire wb3_write_en = uut.wb3_we_i;
    wire wb3_ack = uut.wb3_ack_o;

    wire write_en = uut.wb4_we_i;
    wire wb_ack = uut.wb4_ack_o;
    
//    wire [31:0] output_data = uut.dataOut;
    wire [31:0] wb4_output = uut.wb4_dat_o;
    wire [31:0] wb3_output = uut.wb3_dat_o;
    
    
    wire mem_clk = uut.bram_wb.clka;
    wire mem_enable = uut.bram_wb.ena;
    wire [7:0] mem_adr = uut.bram_wb.addra;
    wire mem_we = uut.bram_wb.wea;
    wire [31:0] mem_in = uut.bram_wb.dina;
    wire [31:0] mem_out = uut.bram_wb.douta;
    

    wire stall = uut.wb4_stall_o;
    
    
    wire [2:0] b3_state = uut.wb3_intf.current_state;
    wire [2:0] b3_next = uut.wb3_intf.next_state;
    
    wire [2:0] state = uut.wb4_intf.current_state;
    wire [2:0] next = uut.wb4_intf.next_state;
    
    wire [2:0] counter = uut.wb4_intf.counter;
    
    
    // Clock generation
    always #5 clk = ~clk;

    // Test procedure
    initial begin
        
        clk = 0; rst = 1; we = 0 ; #10
        wb3_stb = 0; wb3_cyc = 0; sel = 0; rst = 0;

       
        stb = 1; cyc = 1; adr = 8'h01; we = 1; data = 32'h0000000a; #10
        stb = 1; cyc = 1; adr = 8'h01; we = 0; data = 32'h0000000a; #10
        stb = 0; cyc = 0; adr = 8'h00; we = 0; data = 32'h00000000; #10
        
         
        wb3_stb = 1; wb3_cyc = 1; wb3_adr = 8'h03; wb3_we = 1; wb3_data = 32'h0000000b; #10
        wb3_stb = 1; wb3_cyc = 1; wb3_adr = 8'h03; wb3_we = 1; wb3_data = 32'h0000000b; #10
        wb3_stb = 0; wb3_cyc = 0; wb3_adr = 8'h00; wb3_we = 1; wb3_data = 32'h00000000; #10

        stb = 1; cyc = 1; adr = 8'h02; we = 1; data = 32'h0000000c; #10
        stb = 1; cyc = 1; adr = 8'h02; we = 0; data = 32'h0000000c; #10
        stb = 0; cyc = 0; adr = 8'h00; we = 0; data = 32'h00000000; #10
        
        wb3_stb = 1; wb3_cyc = 1; wb3_adr = 8'h04; wb3_we = 1; wb3_data = 32'h0000000d; #10
        wb3_stb = 1; wb3_cyc = 1; wb3_adr = 8'h04; wb3_we = 1; wb3_data = 32'h0000000d; #10
        wb3_stb = 0; wb3_cyc = 0; wb3_adr = 8'h00; wb3_we = 1; wb3_data = 32'h00000000; #10

        stb = 1; cyc = 1; adr = 8'h03; we = 0; #40
        stb = 0; cyc = 0; adr = 8'h00; we = 0; #20
        
        wb3_stb = 1; wb3_cyc = 1; wb3_adr = 8'h01; wb3_we = 0; #40
        wb3_stb = 0; wb3_cyc = 0; wb3_adr = 8'h00; wb3_we = 0; #20
        # 50
        $stop;
    end

endmodule
