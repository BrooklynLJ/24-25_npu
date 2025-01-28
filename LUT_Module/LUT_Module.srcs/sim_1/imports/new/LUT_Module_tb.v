`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Team 08
// Engineer: Josh Schrock
// 
// Create Date: 12/09/2024 12:53:02 AM
// Module Name: LUT_Module_tb
// Description: Testbench for LUT functionality
//
//////////////////////////////////////////////////////////////////////////////////


module LUT_Module_tb();

reg clock, reset, write;
reg [31:0] address;
reg [31:0] dataIn;

LUT_Module UUT(clock, reset,,,,, write, address,, dataIn,,,,,,,,,,,,,,);

wire [31:0] dataOut = UUT.dataOut;
wire [7:0] MemAddress = UUT.MemAddress;

always #5 clock=~clock;

initial begin
clock=0; reset=1; write=0; #10
reset=0; 
//initialize V table fully (required for correct operation)
address=32'h60001100; write=1; dataIn=32'h3f800000; #10
address=32'h60001101; write=1; dataIn=32'h40000000; #10
address=32'h60001102; write=1; dataIn=32'h40400000; #10
address=32'h60001103; write=1; dataIn=32'h40800000; #10
address=32'h60001104; write=1; dataIn=32'h40a00000; #10
address=32'h60001105; write=1; dataIn=32'h40c00000; #10
address=32'h60001106; write=1; dataIn=32'h40e00000; #10
address=32'h60001107; write=1; dataIn=32'h41000000; #10
address=32'h60001108; write=1; dataIn=32'h41100000; #10
address=32'h60001109; write=1; dataIn=32'h41200000; #10
address=32'h6000110a; write=1; dataIn=32'h41200000; #10
address=32'h6000110b; write=1; dataIn=32'h41200000; #10
address=32'h6000110c; write=1; dataIn=32'h41200000; #10
address=32'h6000110d; write=1; dataIn=32'h41200000; #10
address=32'h6000110e; write=1; dataIn=32'h41200000; #10
address=32'h6000110f; write=1; dataIn=32'h41200000; #10
address=32'h60001110; write=1; dataIn=32'h41200000; #10
address=32'h60001111; write=1; dataIn=32'h41200000; #10
address=32'h60001112; write=1; dataIn=32'h41200000; #10
address=32'h60001113; write=1; dataIn=32'h41200000; #10
address=32'h60001114; write=1; dataIn=32'h41200000; #10
address=32'h60001115; write=1; dataIn=32'h41200000; #10
address=32'h60001116; write=1; dataIn=32'h41200000; #10
address=32'h60001117; write=1; dataIn=32'h41200000; #10
address=32'h60001118; write=1; dataIn=32'h41200000; #10
address=32'h60001119; write=1; dataIn=32'h41200000; #10
address=32'h6000111a; write=1; dataIn=32'h41200000; #10
address=32'h6000111b; write=1; dataIn=32'h41200000; #10
address=32'h6000111c; write=1; dataIn=32'h41200000; #10
address=32'h6000111d; write=1; dataIn=32'h41200000; #10
address=32'h6000111e; write=1; dataIn=32'h41200000; #10
address=32'h6000111f; write=1; dataIn=32'h41200000; #10
//initialize m table (only need the one selected)
address=32'h60001204; write=1; dataIn=32'h3f800000; #10
//initialize b table (only need the one selected)
address=32'h60001304; write=1; dataIn=32'h40000000; #10
//calculate using index 4: 1*6+2 = 8 (3f800000*40c00000+40000000=41000000)
address=32'h60001000; write=0; dataIn=32'h40c00000; #10


$stop;
end

endmodule
