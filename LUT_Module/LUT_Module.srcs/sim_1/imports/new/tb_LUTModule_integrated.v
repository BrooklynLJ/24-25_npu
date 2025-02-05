`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/29/2025 07:29:40 PM
// Design Name: 
// Module Name: tb_LUTModule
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


module tb_LUTModule_integrated; 
    reg clk;
    reg rst;

    // Wishbone B3 signals
    reg stb;
    reg cyc;
    reg we;
    reg [3:0] sel;
    reg [31:0] adr;
    reg [31:0] data;
    
    
    reg wb3_stb;
    reg wb3_cyc;
    reg wb3_we;
    reg [31:0] wb3_adr;
    reg [31:0] wb3_data;



    // Instantiate the LUT module which instantiates both B3 and B4 interfaces
    LUT_Module uut (
        .clock(clk),
        .reset(rst),

        // B3 Interface
        .wb3_stb_i(wb3_stb),
        .wb3_cyc_i(wb3_cyc),
        .wb3_we_i(wb3_we),
        .wb3_adr_i(wb3_adr),
        .wb3_dat_i(wb3_data),
        
         // B4 Interface
        .wb4_stb_i(stb),
        .wb4_cyc_i(cyc),
        .wb4_we_i(we),
        .wb4_adr_i(adr),
        .wb4_dat_i(data)
    );
    
    
    wire selected_bus = uut.sel_wb;
    
    wire wb3_write_en = uut.wb3_we_i;
    wire wb3_ack = uut.wb3_ack_o;

    wire write_en = uut.wb4_we_i;
    wire wb_ack = uut.wb4_ack_o;
    
    wire [31:0] output_data = uut.dataOut;
    wire [7:0] MemAddress = uut.MemAddress;
    
    wire [31:0] LUT_address = uut.address;
    wire [31:0] LUT_dataIn = uut.dataIn;
    wire [31:0] LUT_write = uut.write;
    wire stall = uut.wb4_stall_o;
    
    
    wire [2:0] b3_state = uut.wb3_intf.current_state;
    wire [2:0] b3_next = uut.wb3_intf.next_state;
    
    wire [2:0] state = uut.wb4_intf.current_state;
    wire [2:0] next = uut.wb4_intf.next_state;
   
    
    // Clock generation
    always #5 clk = ~clk;

    // Test procedure
    initial begin
    
    clk = 0; rst = 1; we = 0 ; #10
    wb3_stb = 0; wb3_cyc = 0;
//    wb3_adr = 32'b0; wb3_data = 32'b0; wb3_we = 0;
    sel = 0;
    rst = 0;
    
    
    // V table with both test
   
    // interweave b3 and b4 (b4 first) read
    stb = 1; cyc = 1; adr = 32'h60001100; we = 1; data = 32'hc1400000; #10
    stb = 0; cyc = 1; #10
    
    wb3_stb = 1; wb3_cyc = 1; wb3_adr = 32'h60001101; wb3_we = 1; wb3_data = 32'hc1339ce7; #10
    wb3_stb = 0; wb3_cyc = 0; #10

    stb = 1; cyc = 1; adr = 32'h60001103; we = 1; data = 32'hc11ad6b6; #10
    stb = 0; cyc = 1; #10
    
    wb3_stb = 1; wb3_cyc = 1; wb3_adr = 32'h60001102; wb3_we = 1; wb3_data = 32'hc12739ce; #10
    wb3_stb = 0; wb3_cyc = 1; #10

    // double then switch (b3 first)
    
    wb3_stb = 1; wb3_cyc = 1; wb3_adr = 32'h60001104; wb3_we = 1; wb3_data = 32'hc10e739d; #10
    wb3_stb = 0; wb3_cyc = 1; #10
    

    wb3_stb = 1; wb3_cyc = 1; wb3_adr = 32'h60001105; wb3_we = 1; wb3_data = 32'hc1021084; #10
    wb3_stb = 0; wb3_cyc = 0; #10
    

    stb = 1; cyc = 1; adr = 32'h60001106; we = 1; data = 32'hc0eb5ad7; #10
    stb = 0; cyc = 1; #10
    
    
    stb = 1; cyc = 1; adr = 32'h60001107; we = 1; data = 32'hc0d294a5; #10
    stb = 0; cyc = 1; #10
    
    // b4 from here: 
    
    stb = 1; cyc = 1; adr = 32'h60001108; we = 1; data = 32'hc0b9ce74; #10
    stb = 0; cyc = 1; #10  
    stb = 1; cyc = 1; adr = 32'h60001109; we = 1; data = 32'hc0a10842; #10
    stb = 0; cyc = 1; #10  
    stb = 1; cyc = 1; adr = 32'h6000110a; we = 1; data = 32'hc0884211; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000110b; we = 1; data = 32'hc05ef7be; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000110c; we = 1; data = 32'hc02d6b5b; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000110d; we = 1; data = 32'hbff7bdef; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000110e; we = 1; data = 32'hbf94a529; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000110f; we = 1; data = 32'hbec6318c; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001110; we = 1; data = 32'h3ec6318c; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001111; we = 1; data = 32'h3f94a529; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001112; we = 1; data = 32'h3ff7bdef; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001113; we = 1; data = 32'h402d6b5b; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001114; we = 1; data = 32'h405ef7be; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001115; we = 1; data = 32'h40884211; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001116; we = 1; data = 32'h40a10842; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001117; we = 1; data = 32'h40b9ce74; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001118; we = 1; data = 32'h40d294a5; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001119; we = 1; data = 32'h40eb5ad7; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000111a; we = 1; data = 32'h41021084; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000111b; we = 1; data = 32'h410e739d; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000111c; we = 1; data = 32'h411ad6b6; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000111d; we = 1; data = 32'h412739ce; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000111e; we = 1; data = 32'h41339ce7; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000111f; we = 1; data = 32'h41400000; #10
    stb = 0; cyc = 1; #10
    
    //initialize m table
    stb = 1; cyc = 1; adr = 32'h60001200; we = 1; data = 32'h2d0300f8; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001201; we = 1; data = 32'h2d4060f1; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001202; we = 1; data = 32'h2d8d106e; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001203; we = 1; data = 32'h2dce77a8; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001204; we = 1; data = 32'h2e16a99c; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001205; we = 1; data = 32'h2e5af5bd; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001206; we = 1; data = 32'h2e9e2423; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001207; we = 1; data = 32'h2ee26e13; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001208; we = 1; data = 32'h2f2013fd; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001209; we = 1; data = 32'h2f5e5c5d; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000120a; we = 1; data = 32'h2f96b166; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000120b; we = 1; data = 32'h2fc5978a; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000120c; we = 1; data = 32'h2ff82098; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000120d; we = 1; data = 32'h30139b48; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000120e; we = 1; data = 32'h3024bece; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000120f; we = 1; data = 32'h302b4298; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001210; we = 1; data = 32'h30255ee9; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001211; we = 1; data = 32'h3014b0d0; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001212; we = 1; data = 32'h2ffab81f; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001213; we = 1; data = 32'h2fc8292a; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001214; we = 1; data = 32'h2f98f436; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001215; we = 1; data = 32'h2f62086a; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001216; we = 1; data = 32'h2f22e602; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001217; we = 1; data = 32'h2ee69932; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001218; we = 1; data = 32'h2ea123f7; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001219; we = 1; data = 32'h2e5f329a; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000121a; we = 1; data = 32'h2e199e6b; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000121b; we = 1; data = 32'h2dd28e83; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000121c; we = 1; data = 32'h2d8fe039; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000121d; we = 1; data = 32'h2d443acf; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000121e; we = 1; data = 32'h2d05a248; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000121f; we = 1; data = 32'h2cb5d776; #10
    stb = 0; cyc = 1; #10
    
    //initialize b table
    stb = 1; cyc = 1; adr = 32'h60001300; we = 1; data = 32'h2edf6c30; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001301; we = 1; data = 32'h2f1ac5d1; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001302; we = 1; data = 32'h2f556648; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001303; we = 1; data = 32'h2f924217; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001304; we = 1; data = 32'h2fc70ab8; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001305; we = 1; data = 32'h3006386d; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001306; we = 1; data = 32'h3032f513; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001307; we = 1; data = 32'h306b2160; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001308; we = 1; data = 32'h30979427; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001309; we = 1; data = 32'h30bec1ae; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000130a; we = 1; data = 32'h30e8d17e; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000130b; we = 1; data = 32'h3108d53a; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000130c; we = 1; data = 32'h3119f322; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000130d; we = 1; data = 32'h3125576a; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000130e; we = 1; data = 32'h312a5136; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000130f; we = 1; data = 32'h312af29c; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001310; we = 1; data = 32'h312b8484; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001311; we = 1; data = 32'h31305c39; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001312; we = 1; data = 32'h313ba643; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001313; we = 1; data = 32'h314cc62b; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001314; we = 1; data = 32'h316154f8; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001315; we = 1; data = 32'h317696c7; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001316; we = 1; data = 32'h3185390f; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001317; we = 1; data = 32'h318ddc1f; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001318; we = 1; data = 32'h3195006f; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h60001319; we = 1; data = 32'h319ab1ea; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000131a; we = 1; data = 32'h319f1d22; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000131b; we = 1; data = 32'h31a279e8; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000131c; we = 1; data = 32'h31a4ff34; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000131d; we = 1; data = 32'h31a6dd7b; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000131e; we = 1; data = 32'h31a83cd3; #10
    stb = 0; cyc = 1; #10
    stb = 1; cyc = 1; adr = 32'h6000131f; we = 1; data = 32'h31a93d1a; #10
    stb = 0; cyc = 1; #10
    
    
//    calculate using x = -0.301075=be9a2681, y should be 2.3000344e-9=311e0ea2
    stb = 1; cyc = 1; adr = 32'h60001000; we = 0; data = 32'hbe9a2681; #10
    stb = 0; cyc = 1; #10
    
    stb = 1; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    ////calculate using x = 5=40a00000, y should be 4.6162203e-9=319e9cb4
    stb = 1; cyc = 1; adr = 32'h60001000; we = 0; data = 32'h40a00000; #10
    stb = 0; cyc = 1; #10
    
    stb = 1; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    ////calculate using x = -11.46573=c13773a1, y should be 1.6218957e-11=2d8ea9d8
    stb = 1; cyc = 1; adr = 32'h60001000; we = 0; data = 32'hc13773a1; #10
    stb = 0; cyc = 1; #10
    
    stb = 1; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    ////calculate using x = 6=40c00000, y should be 4.7578492e-9=31a37a7c
    stb = 1; cyc = 1; adr = 32'h60001000; we = 0; data = 32'h40c00000; #10
    stb = 0; cyc = 1; #10
    
    stb = 1; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10
    stb = 0; cyc = 1; #10

    $stop;
    end



endmodule
        
        
        
    
