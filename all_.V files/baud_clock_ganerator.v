`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.02.2025 14:44:49
// Design Name: 
// Module Name: baud_rate_ganerator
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
module baud_rate_ganerator(
                           input g_clock,
                           input g_reset,
                           input [19:0] divisor,
                           output reg baud_clk
                          );
reg [19:0] counter ;
 
    always @(posedge g_clock or negedge g_reset)
    begin
        if(!g_reset)//!
        begin 
        counter <= 0;
        baud_clk <=0;
        end  
        else if (counter == divisor-1'b1) // 
        begin
        counter <=0;
        baud_clk <= ~baud_clk;
        end else 
        begin
        counter <= counter +1;
        end 
    end // 
endmodule






//module baud_rate_ganerator(
//input g_clock,g_reset,
//input [19:0] divisor,///t this divisor is driven through top module 
//output reg baud_clk
////output reg BAUDTICK//comment this and accoding to specification buad clock will go through rag bank
//);
//// this is done to follow specification // as divisor to be given by top 
//// remove divisor form input  and use parametrized  
////parameter clock_freq = 100000000;// 10 MHz
////parameter baud_rate = 10000000;
////parameter divisor = clock_freq /( baud_rate); //10
//reg [19:0] counter ;
 
//always @(posedge g_clock or negedge g_reset)begin // negedge g_reset 
//if(!g_reset)begin //!
//counter <= 0;
//baud_clk <=0;
//end  

//else if (counter == divisor-1'b1)begin //t 1 --> 1'b1   /// (divisor-1'b1)/16
//counter <=0;
//baud_clk <= ~baud_clk;
////BAUDTICK <=1'b1;
//end else begin
//counter <= counter +1;
////BAUDTICK =1'b0;
//end 
//end // 
//endmodule
