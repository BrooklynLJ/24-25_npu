`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Simarjit Dhillon and Josh Schrock
// 
// Create Date: 01/29/2025 06:07:54 PM
// Design Name: 
// Module Name: WB4_Interface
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
 
 
module WB4_Interface #(
    parameter PERIPHERAL_ADDR_START = 32'h6000_0000,
    parameter PERIPHERAL_ADDR_END = 32'h6000_3300,
    parameter WAIT_TIME = 1
)(
    input wire wb4_clk_i,
    input wire wb4_rst_i, 
    input wire wbs4_stb_i,
    input wire wbs4_cyc_i,
    input wire wbs4_we_i,           
    input wire [3:0] wbs4_sel_i,    
    input wire [31:0] wbs4_dat_i,   
    input wire [31:0] wbs4_adr_i,   
    output reg wbs4_ack_o, 
    output reg wbs4_stall_o,     
    output reg [31:0] wbs4_dat_o,

     // "internal" I/O
    input wire [31:0] per4_dat_o,
    output wire [31:0] b4_int_address,
    output wire [31:0] b4_int_dataIn,
    output wire b4_int_write
);
 
    // State definitions
    localparam  [1:0] IDLE = 2'd0, READ_IN_PROCESS = 2'd1, WRITEBACK = 2'd2, WRITE = 2'd3;
    
    reg [2:0] current_state, next_state;
    reg [2:0] counter;
    wire active = wbs4_stb_i && wbs4_cyc_i;
    
    assign b4_int_address = active ? wbs4_adr_i : 32'b0;
    assign b4_int_dataIn = active ? wbs4_dat_i : 32'b0;
    assign b4_int_write = active ? wbs4_we_i : 32'b0;  
    
    //counter logic
    always @(posedge wb4_clk_i) begin
        if (current_state == READ_IN_PROCESS) begin
            counter = counter + 1;
        end else begin
            counter = 0;
        end
    end
    
    
    // State transition logic
    always @(posedge wb4_clk_i or posedge wb4_rst_i) begin
        if (wb4_rst_i) begin
            current_state <= IDLE;
        end else begin
            current_state <= next_state;    
        end
    end
 
    // Next state logic
    always @(*) begin
        if (active) begin
            case (current_state)
                IDLE: begin 
                    if (wbs4_we_i) begin
                        next_state <= WRITE;
                    end else begin
                        next_state <= READ_IN_PROCESS;
                    end
                end 
                READ_IN_PROCESS: begin
                    if (counter >= WAIT_TIME) begin
                        next_state <= WRITEBACK;
                    end else begin
                        next_state <= READ_IN_PROCESS;
                    end
                end
                WRITEBACK: begin
                    if (wbs4_we_i) begin
                        next_state <= WRITE;
                    end else begin
                        next_state <= READ_IN_PROCESS;
                    end
                end
                WRITE: begin
                    if (wbs4_we_i) begin
                        next_state <= WRITE;
                    end else begin
                        next_state <= READ_IN_PROCESS;
                    end
                end
                default: begin
                    next_state <= IDLE;
                end
            endcase
        end else begin
            next_state <= IDLE;
        end
    end
 
    // Output and peripheral control logic
    always @(current_state) begin
            case (current_state)
                IDLE: begin    
                    wbs4_ack_o <= 1'bz;
                    wbs4_dat_o <= 32'bz;
                    wbs4_stall_o <= 1'bz;
                end
                READ_IN_PROCESS: begin   
                    wbs4_ack_o <= 1'bz;
                    wbs4_dat_o <= 32'bz;
                    wbs4_stall_o <= 1'b1;
                end
                WRITEBACK: begin
                    wbs4_ack_o <= 1'b1;
                    wbs4_dat_o <= per4_dat_o;
                    wbs4_stall_o <= 1'b1;
                end    
                WRITE: begin 
                    wbs4_ack_o <= 1'b1;  // Acknowledge write
                    wbs4_dat_o <= 32'bz;  // No data to return on write
                    wbs4_stall_o <= 1'bz;
                end
                default: begin
                    wbs4_ack_o <= 1'bz;
                    wbs4_dat_o <= 32'bz;
                    wbs4_stall_o <= 1'bz;
                end
            endcase
    end
 
endmodule