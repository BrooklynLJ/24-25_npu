`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Team 8
// Engineer: Josh Schrock
// Create Date: 11/04/2024 05:25:57 PM
// Module Name: LUT_DataModule
// Description: This module provides access to memory block (M and B) as well as
// the floating point calculation of M*v + B
//////////////////////////////////////////////////////////////////////////////////


module LUT_DataModule 
#(parameter AddressWidth=32, 
DataWidth=32, 
MemBits=8,
LUTBaseAddress=32'h60000000,
MBaseAddress=LUTBaseAddress + 32'h00000100,
BBaseAddress=LUTBaseAddress + 32'h00000200)
(
input reset, clock, write,
input [AddressWidth-1:0] address,
input [DataWidth-1:0] dataIn,
output reg [DataWidth-1:0] dataOut
);

wire [DataWidth-1:0] mData, bData, multResult, addResult;
wire [AddressWidth-1:0] mAddress, bAddress;
reg mWrite, bWrite;

M_Unit #(.BaseAddress(MBaseAddress), .AddressWidth(MemBits)) M_Unit(reset, clock, mWrite, address[MemBits-1:0], dataIn, mData);
B_Unit #(.BaseAddress(BBaseAddress), .AddressWidth(MemBits)) B_Unit(reset, clock, bWrite, address[MemBits-1:0], dataIn, bData);

FloatingMultiplication multiplier(dataIn, mData, multResult);
FloatingAddition adder(multResult, bData, addResult);

always @(*)
    case(address[AddressWidth-1:MemBits])
        LUTBaseAddress[AddressWidth-1:MemBits]: begin dataOut <= addResult; mWrite <= 0; bWrite <= 0; end
        MBaseAddress[AddressWidth-1:MemBits]: begin dataOut <= mData; mWrite <= write; bWrite <= 0; end
        BBaseAddress[AddressWidth-1:MemBits]: begin dataOut <= bData; mWrite <= 0; bWrite <= write; end
        default: begin dataOut <= 0; mWrite <= 0; bWrite <= 0; end
    endcase

endmodule
