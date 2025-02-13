`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Simarjit Dhillon
// 
// Create Date: 02/09/2025 06:18:56 PM
// Design Name: 
// Module Name: memory_intf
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


module memory_intf #(parameter
    AddressWidth=32, 
    DataWidth=32, 
    MemBits=8,
    LUTBaseAddress=32'h60000000,
    F1Offset=32'h00001000,
    F2Offset=32'h00002000,
    F3Offset=32'h00003000,
    VOffset=32'h00000100,
    MOffset=32'h00000200,
    BOffset=32'h00000300
)(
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
    
    
    wire sel_wb = wb3_cyc_i | !wb4_cyc_i;
    
    wire [DataWidth-1:0] dataOut; //final exiting data
    
    reg [7:0] address;
    reg [DataWidth-1:0] dataIn;
    reg write;
    
    wire mem_en = wb3_stb_i | wb4_stb_i;
//    wire mem_en = 1;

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
    
    
    bram bram_wb(
        .clka(clock),
        .addra(address),
        .dina(dataIn),
        .douta(dataOut),
        .wea(write),
        .ena(mem_en)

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
        .per4_dat_o(b4_dataOut)
    );
    
    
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
        .per3_dat_o(b3_dataOut)
    );





endmodule
