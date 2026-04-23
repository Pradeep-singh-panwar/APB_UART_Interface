`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.04.2025 15:12:33
// Design Name: 
// Module Name: B2G_convertor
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


module B2G_convertor #( parameter depth = 16,
                        parameter ptr_width = 4,//$clog2(depth),
                        parameter width =8,
                        parameter ptr_1up = ptr_width+1)
                        (
                        input [(ptr_1up-1):0] b_rd_ptr,b_wr_ptr,
                        output  [(ptr_1up-1):0] g_2_sync_rd_ptr,g_2_sync_wr_ptr
);

//m1///////////////// for loop 
 assign g_2_sync_rd_ptr[ptr_1up -1] = b_rd_ptr[ptr_1up -1]; /// mast of gray code convertor remains same a binary msb 
assign g_2_sync_wr_ptr[ptr_1up-1] = b_wr_ptr[ptr_1up-1];
genvar i;
genvar j;
//m1/3////////////////////// for_loop 
////////////////////////////////////////////
 for (i=ptr_1up-2; i>=0; i=i-1) begin 
  assign g_2_sync_rd_ptr[i] = b_rd_ptr[i] ^ b_rd_ptr[i+1];
 end 
 ///////////////////////////////////////////
  for (j=ptr_1up-2; j>=0; j=j-1) begin 
  assign g_2_sync_wr_ptr[j] = b_wr_ptr[j] ^ b_wr_ptr[j+1];
 end
 endmodule
 // m2,m3 below
 /*
//m2/3/////////////////////// manual ways 
// assign g_2_sync_rd_ptr[ptr_width -1] = b_rd_ptr[ptr_width -1]; 
// assign g_2_sync_rd_ptr[ptr_width -2] = b_rd_ptr[ptr_width -2]^b_rd_ptr[ptr_width -1];
// assign g_2_sync_rd_ptr[ptr_width -3] = b_rd_ptr[ptr_width -3]^b_rd_ptr[ptr_width -2];
// assign g_2_sync_rd_ptr[ptr_width -4] = b_rd_ptr[ptr_width -4]^b_rd_ptr[ptr_width -3];
 
// // 
// assign g_2_sync_wr_ptr[ptr_width-1] = b_wr_ptr[ptr_width-1];
// assign g_2_sync_wr_ptr[ptr_width-2] = b_wr_ptr[ptr_width-2]^b_wr_ptr[ptr_width-1];
// assign g_2_sync_wr_ptr[ptr_width-3] = b_wr_ptr[ptr_width-3]^b_wr_ptr[ptr_width-2];
// assign g_2_sync_wr_ptr[ptr_width-4] = b_wr_ptr[ptr_width-4]^b_wr_ptr[ptr_width-3];
 
//m3/3/////////////////direct way 
//assign g_2_sync_rd_ptr = b_rd_ptr^(b_rd_ptr>>1);
//assign g_2_sync_wr_ptr = b_wr_ptr^(b_wr_ptr>>1);
 */
 