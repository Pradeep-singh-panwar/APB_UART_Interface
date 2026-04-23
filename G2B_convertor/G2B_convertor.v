`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2025 14:29:21
// Design Name: 
// Module Name: G2B_convertor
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


module G2B_convertor#(parameter width =8,
                      parameter depth =16,
                      parameter ptr_width =$clog2(depth),//4
                      parameter ptr_1up = ptr_width +1
                      )(
                      input  [(ptr_1up-1):0] sync_2_g_rd_ptr,sync_2_g_wr_ptr,
                      output [(ptr_1up-1):0] b_sync_rd_ptr,b_sync_wr_ptr
                      );
genvar k;
genvar l;
//assign b_sync_wr_ptr[ptr_1up] = 1'b0;
assign b_sync_rd_ptr[ptr_1up-1] = sync_2_g_rd_ptr[ptr_1up-1];
assign b_sync_wr_ptr[ptr_1up-1] = sync_2_g_wr_ptr[ptr_1up-1];
//////
for (k= ptr_1up-2;k>=0;k=k-1) begin 
assign b_sync_rd_ptr[k] = b_sync_rd_ptr[k+1]^sync_2_g_rd_ptr[k];
end
for (l=ptr_1up-2;l>=0;l=l-1) begin 
assign b_sync_wr_ptr[l] = b_sync_wr_ptr[l+1] ^ sync_2_g_wr_ptr[l]; // b_sync_wr_ptr[l+1] = b_sync_wr_ptr[ptr_width-1] //
end 
/// to convert grey to binary // 
// binary = binary(>>1)^grey;
endmodule
