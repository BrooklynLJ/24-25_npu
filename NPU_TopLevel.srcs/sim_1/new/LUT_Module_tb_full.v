`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Team 08
// Engineer: Josh Schrock
// 
// Create Date: 12/11/2024 1:27:02 PM
// Module Name: LUT_Module_tb_full
// Description: Testbench for LUT functionality fully
//
//////////////////////////////////////////////////////////////////////////////////


module LUT_Module_tb_full();

reg clock, reset, write;
reg [31:0] address;
reg [31:0] dataIn;
wire Invalid, Exception, Overflow, Underflow;

LUT_Module UUT(clock, reset,,,,, write, address,, dataIn,,,,,,,,,,,,,,,Invalid,Exception,Overflow,Underflow);

wire [31:0] dataOut = UUT.dataOut;
wire [7:0] MemAddress = UUT.MemAddress;
wire [31:0] M = UUT.Mout;
wire [31:0] B = UUT.Bout;
wire [31:0] x = UUT.indexing_unit.I;

always #5 clock=~clock;

initial begin
clock=0; reset=1; write=0; #10
reset=0; 
//initialize V table fully (required for correct operation)
address=32'h60001100; write=1; dataIn=32'hc1400000; #10
address=32'h60001101; write=1; dataIn=32'hc1339ce7; #10
address=32'h60001102; write=1; dataIn=32'hc12739ce; #10
address=32'h60001103; write=1; dataIn=32'hc11ad6b6; #10
address=32'h60001104; write=1; dataIn=32'hc10e739d; #10
address=32'h60001105; write=1; dataIn=32'hc1021084; #10
address=32'h60001106; write=1; dataIn=32'hc0eb5ad7; #10
address=32'h60001107; write=1; dataIn=32'hc0d294a5; #10
address=32'h60001108; write=1; dataIn=32'hc0b9ce74; #10
address=32'h60001109; write=1; dataIn=32'hc0a10842; #10
address=32'h6000110a; write=1; dataIn=32'hc0884211; #10
address=32'h6000110b; write=1; dataIn=32'hc05ef7be; #10
address=32'h6000110c; write=1; dataIn=32'hc02d6b5b; #10
address=32'h6000110d; write=1; dataIn=32'hbff7bdef; #10
address=32'h6000110e; write=1; dataIn=32'hbf94a529; #10
address=32'h6000110f; write=1; dataIn=32'hbec6318c; #10
address=32'h60001110; write=1; dataIn=32'h3ec6318c; #10
address=32'h60001111; write=1; dataIn=32'h3f94a529; #10
address=32'h60001112; write=1; dataIn=32'h3ff7bdef; #10
address=32'h60001113; write=1; dataIn=32'h402d6b5b; #10
address=32'h60001114; write=1; dataIn=32'h405ef7be; #10
address=32'h60001115; write=1; dataIn=32'h40884211; #10
address=32'h60001116; write=1; dataIn=32'h40a10842; #10
address=32'h60001117; write=1; dataIn=32'h40b9ce74; #10
address=32'h60001118; write=1; dataIn=32'h40d294a5; #10
address=32'h60001119; write=1; dataIn=32'h40eb5ad7; #10
address=32'h6000111a; write=1; dataIn=32'h41021084; #10
address=32'h6000111b; write=1; dataIn=32'h410e739d; #10
address=32'h6000111c; write=1; dataIn=32'h411ad6b6; #10
address=32'h6000111d; write=1; dataIn=32'h412739ce; #10
address=32'h6000111e; write=1; dataIn=32'h41339ce7; #10
address=32'h6000111f; write=1; dataIn=32'h41400000; #10
//initialize m table
address=32'h60001200; write=1; dataIn=32'h2d0300f8; #10
address=32'h60001201; write=1; dataIn=32'h2d4060f1; #10
address=32'h60001202; write=1; dataIn=32'h2d8d106e; #10
address=32'h60001203; write=1; dataIn=32'h2dce77a8; #10
address=32'h60001204; write=1; dataIn=32'h2e16a99c; #10
address=32'h60001205; write=1; dataIn=32'h2e5af5bd; #10
address=32'h60001206; write=1; dataIn=32'h2e9e2423; #10
address=32'h60001207; write=1; dataIn=32'h2ee26e13; #10
address=32'h60001208; write=1; dataIn=32'h2f2013fd; #10
address=32'h60001209; write=1; dataIn=32'h2f5e5c5d; #10
address=32'h6000120a; write=1; dataIn=32'h2f96b166; #10
address=32'h6000120b; write=1; dataIn=32'h2fc5978a; #10
address=32'h6000120c; write=1; dataIn=32'h2ff82098; #10
address=32'h6000120d; write=1; dataIn=32'h30139b48; #10
address=32'h6000120e; write=1; dataIn=32'h3024bece; #10
address=32'h6000120f; write=1; dataIn=32'h302b4298; #10
address=32'h60001210; write=1; dataIn=32'h30255ee9; #10
address=32'h60001211; write=1; dataIn=32'h3014b0d0; #10
address=32'h60001212; write=1; dataIn=32'h2ffab81f; #10
address=32'h60001213; write=1; dataIn=32'h2fc8292a; #10
address=32'h60001214; write=1; dataIn=32'h2f98f436; #10
address=32'h60001215; write=1; dataIn=32'h2f62086a; #10
address=32'h60001216; write=1; dataIn=32'h2f22e602; #10
address=32'h60001217; write=1; dataIn=32'h2ee69932; #10
address=32'h60001218; write=1; dataIn=32'h2ea123f7; #10
address=32'h60001219; write=1; dataIn=32'h2e5f329a; #10
address=32'h6000121a; write=1; dataIn=32'h2e199e6b; #10
address=32'h6000121b; write=1; dataIn=32'h2dd28e83; #10
address=32'h6000121c; write=1; dataIn=32'h2d8fe039; #10
address=32'h6000121d; write=1; dataIn=32'h2d443acf; #10
address=32'h6000121e; write=1; dataIn=32'h2d05a248; #10
address=32'h6000121f; write=1; dataIn=32'h2cb5d776; #10
//initialize b table
address=32'h60001300; write=1; dataIn=32'h2edf6c30; #10
address=32'h60001301; write=1; dataIn=32'h2f1ac5d1; #10
address=32'h60001302; write=1; dataIn=32'h2f556648; #10
address=32'h60001303; write=1; dataIn=32'h2f924217; #10
address=32'h60001304; write=1; dataIn=32'h2fc70ab8; #10
address=32'h60001305; write=1; dataIn=32'h3006386d; #10
address=32'h60001306; write=1; dataIn=32'h3032f513; #10
address=32'h60001307; write=1; dataIn=32'h306b2160; #10
address=32'h60001308; write=1; dataIn=32'h30979427; #10
address=32'h60001309; write=1; dataIn=32'h30bec1ae; #10
address=32'h6000130a; write=1; dataIn=32'h30e8d17e; #10
address=32'h6000130b; write=1; dataIn=32'h3108d53a; #10
address=32'h6000130c; write=1; dataIn=32'h3119f322; #10
address=32'h6000130d; write=1; dataIn=32'h3125576a; #10
address=32'h6000130e; write=1; dataIn=32'h312a5136; #10
address=32'h6000130f; write=1; dataIn=32'h312af29c; #10
address=32'h60001310; write=1; dataIn=32'h312b8484; #10
address=32'h60001311; write=1; dataIn=32'h31305c39; #10
address=32'h60001312; write=1; dataIn=32'h313ba643; #10
address=32'h60001313; write=1; dataIn=32'h314cc62b; #10
address=32'h60001314; write=1; dataIn=32'h316154f8; #10
address=32'h60001315; write=1; dataIn=32'h317696c7; #10
address=32'h60001316; write=1; dataIn=32'h3185390f; #10
address=32'h60001317; write=1; dataIn=32'h318ddc1f; #10
address=32'h60001318; write=1; dataIn=32'h3195006f; #10
address=32'h60001319; write=1; dataIn=32'h319ab1ea; #10
address=32'h6000131a; write=1; dataIn=32'h319f1d22; #10
address=32'h6000131b; write=1; dataIn=32'h31a279e8; #10
address=32'h6000131c; write=1; dataIn=32'h31a4ff34; #10
address=32'h6000131d; write=1; dataIn=32'h31a6dd7b; #10
address=32'h6000131e; write=1; dataIn=32'h31a83cd3; #10
address=32'h6000131f; write=1; dataIn=32'h31a93d1a; #10

//Testing Valid inputs
//calculate using x = -0.301075=be9a2681, y should be 2.3000344e-9=311e0ea2
address=32'h60001000; write=0; dataIn=32'hbe9a2681; #10
//calculate using x = 5=40a00000, y should be 4.6162203e-9=319e9cb4
address=32'h60001000; write=0; dataIn=32'h40a00000; #10
//calculate using x = -11.46573=c13773a1, y should be 1.6218957e-11=2d8ea9d8
address=32'h60001000; write=0; dataIn=32'hc13773a1; #10
//calculate using x = 6=40c00000, y should be 4.7578492e-9=31a37a7c
address=32'h60001000; write=0; dataIn=32'h40c00000; #10

//Testing Invalid inputs
//calculate using x = -12.5=c1480000, should produce invalid bit (range [-12, 12))
address=32'h60001000; write=0; dataIn=32'hc1480000; #10
//calculate using x = 12.5=41480000, should produce invalid bit (range [-12, 12))
address=32'h60001000; write=0; dataIn=32'h41480000; #10

//Testing Exceptions
//calculate using x = inf=7f800000, should produce exception (and invalid)
address=32'h60001000; write=0; dataIn=32'h7f800000; #10
//calculate using x = -inf=ff800000, should produce exception (and invalid)
address=32'h60001000; write=0; dataIn=32'hff800000; #10

//Testing Underflow
//calculate using x = 5.877472e-39=00400000, should produce underflow
address=32'h60001000; write=0; dataIn=32'h00400000; #10
//calculate using x = -1e-45=00000001, should produce underflow
address=32'h60001000; write=0; dataIn=32'h80000001; #10

//Testing Overflow
//need large number in table (2.5521178e38=7f400000)
address=32'h60001200; write=1; dataIn=32'h7f400000; #10
//calculate using x = -12=c1400000, should produce overflow
address=32'h60001000; write=0; dataIn=32'hc1400000; #10


$stop;
end

endmodule
