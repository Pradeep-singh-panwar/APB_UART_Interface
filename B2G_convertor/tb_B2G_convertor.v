`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.04.2025 15:34:01
// Design Name: 
// Module Name: tb_B2G_convertor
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


module tb_B2G_convertor#( parameter depth = 16,
                          parameter ptr_width = 4,//$clog2(depth),
                          parameter width = 8)();

//reg clock,reset;
reg [(ptr_width-1):0] rd_ptr,wr_ptr;
wire [(ptr_width-1):0] rd_ptr_x1,wr_ptr_x1;
//wire rd_ptr_y =inst.rd_ptr_x;
// instantiate 
B2G_convertor inst (
                     .rd_ptr(rd_ptr),
                     .wr_ptr(wr_ptr),
                     .rd_ptr_x1(rd_ptr_x1),
                     .wr_ptr_x1(wr_ptr_x1)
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
#0 rd_ptr = 4'b0000;
#0 wr_ptr =4'b0000;
////
#10 rd_ptr = 4'b1010;
#100 wr_ptr =4'b1101;

#900 $finish;
end 
endmodule
