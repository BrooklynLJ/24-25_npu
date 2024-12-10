`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: RHIT 24-25 Team
// Engineer: Ben McDaniel
// 
// Create Date: 12/08/2024
// Design Name: WishboneDevice
// Module Name: WishboneDevice
// Project Name: NPU
// Description: Default handler for B4 wb communication, to be used with all
//              modules in userspace 
//////////////////////////////////////////////////////////////////////////////////


module WishboneDevice(

    input wb_clk_i,
    input wb_rst_i, 
    input wbs_stb_i,
    input wbs_cyc_i,
    input wbs_we_i,           
    input [3:0] wbs_sel_i,    
    input [31:0] wbs_dat_i,   
    input [31:0] wbs_adr_i,   
    output reg wbs_ack_o,     
    output reg [31:0] wbs_dat_o,
    
    
    
    //for perheripal 
    output reg [31:0] per_dat_i,
    input [31:0] per_dat_o,
    input per_ready
    
);

    // Simulated memory (256 32-bit words), replace w/ ip? zipcpu does this
    reg [31:0] memory [0:255];  

    // Internal registers for read and write operations
    reg [31:0] read_data_reg;   // Register for read data
    reg [31:0] write_data_reg;  // Register for write data
    reg req_reg;                // Registered version of the request signal
    reg ack_reg;                // Registered version of the acknowledgment signal
    reg ready_reg;              // Peripheral ready signal for waiting
    
    
    // WB protocol
    always @(posedge wb_clk_i or posedge wb_rst_i) begin
        if (wb_rst_i) begin
            // Reset all registers
            req_reg <= 0;
            ack_reg <= 0;
            read_data_reg <= 32'b0;
            write_data_reg <= 32'b0;
            ready_reg <= 1'b0; // Set ready to 0 after reset (assumes peripheral is NOT ready)
        end else begin
            // Request
            ready_reg <= per_ready;
            if (wbs_stb_i && wbs_cyc_i) begin  // Valid cycle and strobe from the master
                case (wbs_we_i)  // Write enabl
                    1'b1: begin  // Write operation
                        per_dat_i <= wbs_dat_i; // Interface outputs data to perheripal
                        // Wait for perheripal to tell interface it has completed the write
                        if (ready_reg) begin
                            ack_reg <= 1'b1;  // Acknowledge the write operation
                        end else begin
                            ack_reg <= 1'b0;  // Do not acknowledge until the peripheral is ready
                        end
                    end
                    
                    1'b0: begin  // Read operation
                        if (ready_reg) begin
                            read_data_reg <= per_dat_o;
                            ack_reg <= 1'b1;  // Acknowledge the read operation
                        end else begin
                            ack_reg <= 1'b0;  // Do not acknowledge until the peripheral is ready
                        end
                    end
                    
                    default: begin // May need more strict def of default
                        ack_reg <= 1'b0;  
                    end
                endcase
                
            end else begin
                ack_reg <= 1'b0;  // No valid request, no acknowledgment
            end
        end
    end

    // Output assignments
    always @(posedge wb_clk_i) begin
        wbs_ack_o <= ack_reg;       // Acknowledge signal to the master
        wbs_dat_o <= read_data_reg; // Read data to the master
        // Already only acks once prehiperal is ready
//        if(ready_reg) begin
//            wbs_ack_o <= ack_reg;       // Acknowledge signal to the master
//            wbs_dat_o <= read_data_reg; // Read data to the master
//        end else begin
            
//        end
    end

endmodule
