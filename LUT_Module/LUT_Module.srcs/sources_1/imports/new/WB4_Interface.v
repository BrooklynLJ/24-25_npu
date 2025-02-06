`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Simarjit Dhillon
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
    parameter PERIPHERAL_ADDR_END = 32'h6000_3300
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
    output reg [31:0] b4_int_address,
    output reg [31:0] b4_int_dataIn,
    output reg b4_int_write
);
 
    // State definitions
    localparam  [2:0] IDLE = 3'd0, READ = 3'd1, READ_IN_PROCESS = 3'd2, WRITEBACK = 3'd3, WRITE = 3'd4;
    reg [2:0] current_state, next_state;
    reg [2:0] counter;
    
    reg [31:0] next_address;
    reg [31:0] next_dataIn;
    reg next_write;
    
    always @(negedge wb4_clk_i) begin
        next_address <= b4_int_address;
        next_dataIn <= b4_int_dataIn;
        next_write <= b4_int_write;
    end
    
    
    // State transition logic
    always @(posedge wb4_clk_i or posedge wb4_rst_i) begin
        if (wb4_rst_i) begin
            current_state <= IDLE;
        end else begin
            current_state <= next_state;
            if (current_state == READ_IN_PROCESS) begin
                counter <= counter + 1;
            end else begin
                counter <= 0;
            end       
        end
    end
 
    // Next state logic
    always @(*) begin
        case (current_state)
            IDLE: begin 
                if (wbs4_stb_i && wbs4_cyc_i) begin 
                    if (wbs4_we_i) begin
                        next_state = WRITE;
                    end else begin
                        next_state = READ;
                    end
                end else begin
                    next_state = IDLE;
                end
            end 
            READ: begin
                next_state = READ_IN_PROCESS;
            end
            READ_IN_PROCESS: begin
                if (counter == 5) begin
                    next_state = WRITEBACK;
                end
            end
            WRITEBACK: begin
                next_state = IDLE;
            end
            WRITE: begin
                next_state = IDLE; // After write, go back to idle
            end
            default: begin
                next_state = IDLE;
            end
        endcase
    end
 
    // Output and peripheral control logic
    always @(current_state) begin
            case (current_state)
                IDLE: begin    
                    b4_int_address <= 32'b0 ;
                    b4_int_dataIn <= 32'b0 ;
                    b4_int_write <= 1'b0 ;
                    wbs4_ack_o <= 1'bz;
                    wbs4_dat_o <= 32'bz;
                    wbs4_stall_o <= 1'b0;
                end
                READ: begin
                    // stall for b4
                    b4_int_address <= wbs4_adr_i ;
                    b4_int_dataIn <= wbs4_dat_i ;
                    b4_int_write <= wbs4_we_i ;
                    wbs4_ack_o <= 1'bz;
                    wbs4_dat_o <= 32'bz;
                    wbs4_stall_o <= 1;
                end
                READ_IN_PROCESS: begin
                    // stall for b4
                    b4_int_address <= next_address ;
                    b4_int_dataIn <= next_dataIn ;
                    b4_int_write <= next_write ;        
                    wbs4_ack_o <= 1'bz;
                    wbs4_dat_o <= 32'bz;
                    wbs4_stall_o <= 1;
                end
                WRITEBACK: begin
                    b4_int_address <= next_address ;
                    b4_int_dataIn <= next_dataIn ;
                    b4_int_write <= next_write; 
                    wbs4_dat_o <= per4_dat_o;
                    wbs4_ack_o <= 1;
                    wbs4_stall_o <= 0;
                end    
                WRITE: begin 
                    b4_int_address <= wbs4_adr_i ;
                    b4_int_dataIn <= wbs4_dat_i ;
                    b4_int_write <= wbs4_we_i ;
                    wbs4_ack_o <= 1;  // Acknowledge write
                    wbs4_dat_o <= 32'bz;  // No data to return on write
                    wbs4_stall_o <= 0;
                end
                default: begin
                    b4_int_address <= 32'b0 ;
                    b4_int_dataIn <= 32'b0 ;
                    b4_int_write <= 1'b0 ;
                    wbs4_ack_o <= 1'bz;
                    wbs4_dat_o <= 32'bz;
                    wbs4_stall_o <= 1'b0;
                end
            endcase
    end
 
endmodule