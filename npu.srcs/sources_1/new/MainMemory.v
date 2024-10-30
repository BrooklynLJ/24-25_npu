`timescale 1ns / 1ps


module MainMemory#(parameter DataWidth=7, MemorySize=100, AddressBits=7)
(
    input Reset, Clock, WriteOrRead,
    
    
    //Management Space WB
    input wb_clk_i,
    input wb_rst_i,
    input wbs_stb_i,
    input wbs_cyc_i,
    input wbs_we_i,
    input [3:0] wbs_sel_i,
    input [31:0] wbs_dat_i,
    input [31:0] wbs_adr_i,
    output wbs_ack_o,
    output [31:0] wbs_dat_o,
    
    
    inout[31:0] wishboneInterconnect
    );
    
    
    
endmodule