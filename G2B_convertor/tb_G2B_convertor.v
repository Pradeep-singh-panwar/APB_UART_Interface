`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2025 16:04:21
// Design Name: 
// Module Name: tb_G2B_convertor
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

module tb_G2B_convertor#( parameter depth = 16,
                          parameter ptr_width = 4,//$clog2(depth),
                          parameter width = 8)();

//reg clock,reset;
reg  [(ptr_width-1):0] sync_2_g_rd_ptr,sync_2_g_wr_ptr;
wire [(ptr_width-1):0] b_sync_rd_ptr,b_sync_wr_ptr;
//wire rd_ptr_y =inst.rd_ptr_x;
// instantiate 
G2B_convertor inst (.sync_2_g_rd_ptr(sync_2_g_rd_ptr),
                    .sync_2_g_wr_ptr(sync_2_g_wr_ptr),
                    .b_sync_rd_ptr(b_sync_rd_ptr),
                    .b_sync_wr_ptr(b_sync_wr_ptr)
                    );

// clcok
//initial begin 
//clock =1'b0;
//forever #5 clock = ~clock;
//end 
//// reset 
//initial begin
//reset = 1'b0;
//#3 reset = 1'b0;
//end
// monitor
// stimulus
initial begin 
#0 sync_2_g_rd_ptr = 4'b0000;
#0 sync_2_g_wr_ptr =4'b0000;
////
#10 sync_2_g_rd_ptr = 4'b1111;
#100 sync_2_g_wr_ptr =4'b1011;

#900 $finish;
end 
endmodule




