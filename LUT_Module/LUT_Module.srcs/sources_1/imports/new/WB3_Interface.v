`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: RHIT 24-25 Team
// Engineer: Simarjit Dhillon
// 
// Create Date: 12/08/2024
// Design Name: WB3_Interface
// Module Name: WB3_Interface
// Project Name: NPU
// Description: Default handler for B3 wb communication, to be used with all
//              modules in userspace. Currently the device must understand what
//              is being requested and handle much of the data itself, as this
//              only handles the protocol.
//////////////////////////////////////////////////////////////////////////////////


// use the following to instantiate this module
// WB3_Interface #(.PERIPHERAL_ADDR_START(start), .PERIPHERAL_ADDR_END(end) NAME (i/o definitions)
module WB3_Interface #(
    parameter PERIPHERAL_ADDR_START = 32'h6000_0000,
    parameter PERIPHERAL_ADDR_END = 32'h6000_3300
)(
    input wire wb3_clk_i,
    input wire wb3_rst_i, 
    input wire wbs3_stb_i,
    input wire wbs3_cyc_i,
    input wire wbs3_we_i,           
    input wire [3:0] wbs3_sel_i,    
    input wire [31:0] wbs3_dat_i,   
    input wire [31:0] wbs3_adr_i,   
    output reg wbs3_ack_o,     
    output reg [31:0] wbs3_dat_o,
    
    // "internal" I/O
    input wire [31:0] per3_dat_o,
    
    output reg [31:0] b3_int_address,
    output reg [31:0] b3_int_dataIn,
    output reg b3_int_write
    
    
);
    
    localparam  [2:0] IDLE = 3'd0, READ = 3'd1, READ_IN_PROCESS = 3'd2, WRITEBACK = 3'd3, WRITE = 3'd4;
    
    reg [2:0] current_state, next_state;
    reg [2:0] counter;

  // State transition logic
    always @(posedge wb3_clk_i or posedge wb3_rst_i) begin
        if (wb3_rst_i) begin
            current_state <= IDLE;
            counter <= 0;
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
                next_state = IDLE;
                if (wbs3_stb_i && wbs3_cyc_i) begin 
                    if (wbs3_we_i) begin
                        next_state = WRITE;
                    end else begin
                        next_state = READ;
                    end
                    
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
                next_state = IDLE;
            end
        endcase
    end

    // Output and peripheral control logic
    always @(posedge wb3_clk_i or posedge wb3_rst_i) begin
        if (wb3_rst_i) begin
            b3_int_address <= 32'bz ;
            b3_int_dataIn <= 32'bz ;
            b3_int_write <= 32'bz ;
            
            wbs3_ack_o <= 0;
            wbs3_dat_o <= 0;
        end else begin
            b3_int_address <= wbs3_adr_i ;
            b3_int_dataIn <= wbs3_dat_i ;
            b3_int_write <= wbs3_we_i;
            case (current_state)
                IDLE: begin
                    wbs3_ack_o <= 0;
                end
                READ: begin
                    // nothing
                end
                READ_IN_PROCESS: begin
                    // Wait state, no outputs change
                end
                WRITEBACK: begin
                    wbs3_dat_o <= per3_dat_o;
                    wbs3_ack_o <= 1;
                end
                WRITE: begin
                    wbs3_ack_o <= 1;
                end  
            endcase
        end
    end

endmodule