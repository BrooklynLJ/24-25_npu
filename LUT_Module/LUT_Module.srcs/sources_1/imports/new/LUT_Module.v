`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Team 08 - Neuroprocessor
// Engineer: Josh Schrock and Simarjit Dhillon
// 
// Create Date: 11/22/2024 01:19:36 PM
// Module Name: LUT_Module
// Description: Toplevel module for lookup table accelerator.
// 
//////////////////////////////////////////////////////////////////////////////////


module LUT_Module #(parameter 
AddressWidth=32, 
DataWidth=32, 
MemBits=8,
LUTBaseAddress=32'h60000000,
F1Offset=32'h00001000,
F2Offset=32'h00002000,
F3Offset=32'h00003000,
VOffset=32'h00000100,
MOffset=32'h00000200,
BOffset=32'h00000300)(
//universal
input wire clock, reset,

////wishbone B3 peripheral - processor
//input wire wb3_clk_i, wb3_rst_i,
input wire wb3_cyc_i, wb3_stb_i, wb3_we_i,
input wire [AddressWidth-1:0] wb3_adr_i,
input wire [(DataWidth/8)-1:0] wb3_sel_i,
input wire [DataWidth-1:0] wb3_dat_i,
output wire [DataWidth-1:0] wb3_dat_o,
output wire wb3_ack_o,

//wishbone B4 peripheral - DMA
//input wire wb4_clk_i, wb4_rst_i,
input wire wb4_cyc_i, wb4_stb_i, wb4_we_i,
input wire [AddressWidth-1:0] wb4_adr_i,
input wire [(DataWidth/8)-1:0] wb4_sel_i,
input wire [DataWidth-1:0] wb4_dat_i,
output wire [DataWidth-1:0] wb4_dat_o,
output wire wb4_ack_o, wb4_stall_o, wb4_err_o

 );
 
     
    //V unit data
    reg V1write, V2write, V3write;  //v data individual write signals
    wire [DataWidth-1:0] V1outSingle, V2outSingle, V3outSingle;   //v data from individual memory blocks
    wire [DataWidth*DataWidth-1:0] V1out, V2out, V3out;   //v data from individual memory blocks
    reg [DataWidth*DataWidth-1:0] Vout;   //V data for indexing
    
    //Index unit data
    wire [MemBits-1:0] Index;
    reg [MemBits-1:0] MemAddress;
    
    //M unit data
    reg M1write, M2write, M3write;  //m data individual write signals
    wire [DataWidth-1:0] M1out, M2out, M3out;   //m data from individual memory blocks
    reg [DataWidth-1:0] Mout;   //m data for caluclation
    
    //B unit data
    reg B1write, B2write, B3write;  //b data individual write signals
    wire [DataWidth-1:0] B1out, B2out, B3out;   //b data from individual memory blocks
    reg [DataWidth-1:0] Bout;   //b data for calculation
    
    //MAC unit data
    wire [DataWidth-1:0] MACresult; //result from MAC block
    
    //Output data
    reg [DataWidth-1:0] dataOut; //final exiting data
 
    // b3 wires
    wire [31:0] b3_adr;
    wire [31:0] b3_data;
    wire b3_write;
    
    reg [31:0] b3_dataOut;
    
    // b4 wires
    wire [31:0] b4_adr;
    wire [31:0] b4_data;
    wire b4_write;
    
    reg [31:0] b4_dataOut;


 // Local registers for address and data
    reg [AddressWidth-1:0] address;
    reg [DataWidth-1:0] dataIn;
    reg write;
    
    reg [DataWidth-1:0] per_dat_o;
    
    wire sel_wb = wb3_cyc_i | !wb4_cyc_i;

    // Determine which Wishbone interface is active and assign address and data
    always @(*) begin
        case (sel_wb) 
            0: begin 
                // If B4 is active, use B4 address and data
                address <= b4_adr;
                dataIn <= b4_data;
                write <= b4_write;
                b4_dataOut <= dataOut;
            end 
            1: begin    
                // If B3 is active, use B3 address and data
                address <= b3_adr;
                dataIn <= b3_data;
                write <= b3_write;
                b3_dataOut <= dataOut;
             end
            default : begin
                // Default: No active Wishbone interface
                address <= b3_adr;
                dataIn <= b3_data;
                write <= b3_write;
                b3_dataOut <= dataOut;
            end
        endcase
    end 

always @(*)
    case(address[AddressWidth-1:MemBits])
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F1Offset[AddressWidth-1:MemBits]: begin //60001000 
            dataOut <= MACresult;
            MemAddress <= Index;
            Vout <= V1out;
            Mout <= M1out;
            Bout <= B1out;
            V1write <= 0; V2write <= 0; V3write <= 0;
            M1write <= 0; M2write <= 0; M3write <= 0;
            B1write <= 0; B2write <= 0; B3write <= 0;
            end
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F1Offset[AddressWidth-1:MemBits] + 
        VOffset[AddressWidth-1:MemBits]: begin //60001100
            per_dat_o <= V1outSingle;
            MemAddress <= address[MemBits-1:0];
            Vout <= 0;
            Mout <= 0;
            Bout <= 0;
            V1write <= write; V2write <= 0; V3write <= 0;
            M1write <= 0; M2write <= 0; M3write <= 0;
            B1write <= 0; B2write <= 0; B3write <= 0;
            end
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F1Offset[AddressWidth-1:MemBits] + 
        MOffset[AddressWidth-1:MemBits]: begin //60001200
            per_dat_o <= M1out;
            MemAddress <= address[MemBits-1:0];
            Vout <= 0;
            Mout <= 0;
            Bout <= 0;
            V1write <= 0; V2write <= 0; V3write <= 0;
            M1write <= write; M2write <= 0; M3write <= 0;
            B1write <= 0; B2write <= 0; B3write <= 0;
            end
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F1Offset[AddressWidth-1:MemBits] + 
        BOffset[AddressWidth-1:MemBits]: begin //60001300
            per_dat_o <= B1out;
            MemAddress <= address[MemBits-1:0]; 
            Vout <= 0;
            Mout <= 0;
            Bout <= 0;
            V1write <= 0; V2write <= 0; V3write <= 0;
            M1write <= 0; M2write <= 0; M3write <= 0;
            B1write <= write; B2write <= 0; B3write <= 0;
            end
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F2Offset[AddressWidth-1:MemBits]: begin //60002000
            per_dat_o <= MACresult;
            MemAddress <= Index;
            Vout <= V2out;
            Mout <= M2out;
            Bout <= B2out;
            V1write <= 0; V2write <= 0; V3write <= 0;
            M1write <= 0; M2write <= 0; M3write <= 0;
            B1write <= 0; B2write <= 0; B3write <= 0;
            end
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F2Offset[AddressWidth-1:MemBits] + 
        VOffset[AddressWidth-1:MemBits]: begin //60002100
            per_dat_o <= V2outSingle;
            MemAddress <= address[MemBits-1:0]; 
            Vout <= 0;
            Mout <= 0;
            Bout <= 0;
            V1write <= 0; V2write <= write; V3write <= 0;
            M1write <= 0; M2write <= 0; M3write <= 0;
            B1write <= 0; B2write <= 0; B3write <= 0;
            end
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F2Offset[AddressWidth-1:MemBits] + 
        MOffset[AddressWidth-1:MemBits]: begin //60002200
            per_dat_o <= M2out;
            MemAddress <= address[MemBits-1:0]; 
            Vout <= 0;
            Mout <= 0;
            Bout <= 0;
            V1write <= 0; V2write <= 0; V3write <= 0;
            M1write <= 0; M2write <= write; M3write <= 0;
            B1write <= 0; B2write <= 0; B3write <= 0;
            end
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F2Offset[AddressWidth-1:MemBits] + 
        BOffset[AddressWidth-1:MemBits]: begin //60002300
            per_dat_o <= B2out;
            MemAddress <= address[MemBits-1:0];
            Vout <= 0;
            Mout <= 0;
            Bout <= 0; 
            V1write <= 0; V2write <= 0; V3write <= 0;
            M1write <= 0; M2write <= 0; M3write <= 0;
            B1write <= 0; B2write <= write; B3write <= 0;
            end
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F3Offset[AddressWidth-1:MemBits]: begin //60003000
            per_dat_o <= MACresult;
            MemAddress <= Index;
            Vout <= V3out;
            Mout <= M3out;
            Bout <= B3out;
            V1write <= 0; V2write <= 0; V3write <= 0;
            M1write <= 0; M2write <= 0; M3write <= 0;
            B1write <= 0; B2write <= 0; B3write <= 0;
            end
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F3Offset[AddressWidth-1:MemBits] + 
        VOffset[AddressWidth-1:MemBits]: begin //60003100
            per_dat_o <= V3outSingle;
            MemAddress <= address[MemBits-1:0];
            Vout <= 0;
            Mout <= 0;
            Bout <= 0; 
            V1write <= 0; V2write <= 0; V3write <= write;
            M1write <= 0; M2write <= 0; M3write <= 0;
            B1write <= 0; B2write <= 0; B3write <= 0;
            end
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F3Offset[AddressWidth-1:MemBits] + 
        MOffset[AddressWidth-1:MemBits]: begin //60003200
            per_dat_o <= M3out;
            MemAddress <= address[MemBits-1:0];
            Vout <= 0;
            Mout <= 0;
            Bout <= 0; 
            V1write <= 0; V2write <= 0; V3write <= 0;
            M1write <= 0; M2write <= 0; M3write <= write;
            B1write <= 0; B2write <= 0; B3write <= 0;
            end
        LUTBaseAddress[AddressWidth-1:MemBits] + 
        F3Offset[AddressWidth-1:MemBits] + 
        BOffset[AddressWidth-1:MemBits]: begin //60003300
            per_dat_o <= B3out;
            MemAddress <= address[MemBits-1:0];
            Vout <= 0;
            Mout <= 0;
            Bout <= 0;
            V1write <= 0; V2write <= 0; V3write <= 0;
            M1write <= 0; M2write <= 0; M3write <= 0;
            B1write <= 0; B2write <= 0; B3write <= write;
            end
        default: begin 
            per_dat_o <= 0;
            MemAddress <= 0;
            Vout <= 0;
            Mout <= 0;
            Bout <= 0; 
            V1write <= 0; V2write <= 0; V3write <= 0;
            M1write <= 0; M2write <= 0; M3write <= 0;
            B1write <= 0; B2write <= 0; B3write <= 0; 
            end
    endcase

// V units
Parallel_Memory_Unit #(.AddressWidth(MemBits)) 
V_Unit_1 (reset, clock, V1write, MemAddress, dataIn, V1out, V1outSingle);

Parallel_Memory_Unit #(.AddressWidth(MemBits)) 
V_Unit_2 (reset, clock, V2write, MemAddress, dataIn, V2out, V2outSingle);
 
Parallel_Memory_Unit #(.AddressWidth(MemBits)) 
V_Unit_3 (reset, clock, V3write, MemAddress, dataIn, V3out, V3outSingle);

//Indexing Unit
Indexing_Unit indexing_unit (dataIn, Vout, Index);

// M units
Memory_Unit #(.AddressWidth(MemBits)) 
M_Unit_1 (reset, clock, M1write, MemAddress, dataIn, M1out);

Memory_Unit #(.AddressWidth(MemBits)) 
M_Unit_2 (reset, clock, M2write, MemAddress, dataIn, M2out);
 
Memory_Unit #(.AddressWidth(MemBits)) 
M_Unit_3 (reset, clock, M3write, MemAddress, dataIn, M3out);


// B units
Memory_Unit #(.AddressWidth(MemBits)) 
B_Unit_1 (reset, clock, B1write, MemAddress, dataIn, B1out);

Memory_Unit #(.AddressWidth(MemBits)) 
B_Unit_2 (reset, clock, B2write, MemAddress, dataIn, B2out);

Memory_Unit #(.AddressWidth(MemBits)) 
B_Unit_3 (reset, clock, B3write, MemAddress, dataIn, B3out);

//MAC unit
LUT_MAC_Module MAC_Unit (Mout, Bout, dataIn, MACresult);


  // Instantiate WB3_Interface
    WB3_Interface #(
        .PERIPHERAL_ADDR_START(LUTBaseAddress), 
        .PERIPHERAL_ADDR_END(32'h6003300) 
    ) wb3_intf (
        .wb3_clk_i(clock),
        .wb3_rst_i(reset),
        .wbs3_stb_i(wb3_stb_i),
        .wbs3_cyc_i(wb3_cyc_i),
        .wbs3_we_i(wb3_we_i),
        .wbs3_sel_i(wb3_sel_i),
        .wbs3_dat_i(wb3_dat_i),
        .wbs3_adr_i(wb3_adr_i),
        .wbs3_ack_o(wb3_ack_o),
        .wbs3_dat_o(wb3_dat_o),
        
        .b3_int_address(b3_adr),
        .b3_int_dataIn(b3_data),
        .b3_int_write(b3_write),
        .per3_dat_o(dataOut)
    );

    // Instantiate WB4_Interface
    WB4_Interface #(
        .PERIPHERAL_ADDR_START(LUTBaseAddress),
        .PERIPHERAL_ADDR_END(32'h60003300)
    ) wb4_intf (
        .wb4_clk_i(clock),
        .wb4_rst_i(reset),
        .wbs4_stb_i(wb4_stb_i),
        .wbs4_cyc_i(wb4_cyc_i),
        .wbs4_we_i(wb4_we_i),
        .wbs4_sel_i(wb4_sel_i),
        .wbs4_dat_i(wb4_dat_i),
        .wbs4_adr_i(wb4_adr_i),
        .wbs4_ack_o(wb4_ack_o),
        .wbs4_stall_o(wb4_stall_o),
        .wbs4_dat_o(wb4_dat_o),
        
        .b4_int_address(b4_adr),
        .b4_int_dataIn(b4_data),
        .b4_int_write(b4_write),
        .per4_dat_o(dataOut)
    );


endmodule
