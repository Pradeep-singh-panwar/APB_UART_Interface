`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.06.2025 15:22:57
// Design Name: 
// Module Name: UART_TX_FIFO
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


module UART_TX_FIFO(
                    input clock,
                    input clock_x,// clock added to se behaviour of tx 
                    input reset,
                    input TX_en,
                   // input wr_en_indicator,
                    input [7:0] fifo_p_in,
                    output wire TXD,
                    output wire tx_fifo_empty,
                    output wire tx_fifo_full
                    );

reg [7:0]previous_value;            
wire [7:0] tx_fifo_data_out;
wire completer_wire;  
//wire tx_fifo_empty, tx_fifo_full;
wire tx_fifo_wr_en, tx_fifo_rd_en; 
reg wr_en_indicator_x;
reg [2:0] count;
always @(posedge clock or negedge reset ) 
    begin
    if (!reset) 
        previous_value <= 8'd0;
        else
    previous_value<= fifo_p_in;
    end
//assign previous_value= fifo_p_in;
////////////////////////////
// saperating the clock for slow to fast concept
//reg  count_4;
//reg clock4;
//always @(posedge clock or negedge reset) begin
//if (!reset) begin
//    clock4 = 1'b0;
//    count_4 = 1'b0;
////    tx_fifo_empty = 1'b1; 
////    tx_fifo_full = 1'b0;
//end
//else begin
//    if (count_4 <1) begin
//        count_4 <= count_4 +1'b1;
//        end 
//    else if (count_4 == 1) begin
//        clock4 = ~clock4;
//        count_4 = 1'b0;
//        end 
//    end 
//end
/// removing this code and changing clock4 to clock will convert asynch fifo to synch fifo
////////////////////////
//wire wr_en_indicator;//// 
//always @(posedge clock ) begin 
//if () 
//wr_en_indicator <=
//end
// Ensure writing to FIFO happens only when it is not full.
assign tx_fifo_wr_en = wr_en_indicator_x && !tx_fifo_full;

// Ensure reading occurs **only after previous transmission completes**.
assign tx_fifo_rd_en = !tx_fifo_empty && (completer_wire == 1'b1) ;//(|| TX_en == 1'b1) 
//// if u want data at the end of completer then use it else 
// Instantiate TX module
always @(posedge clock or negedge reset) begin
    if (!reset) begin
        wr_en_indicator_x <= 1'b0;
        count <= 3'b0;
//        previous_value <= 8'h0;
    end 
   // else if (TX_en) begin 
   else if (previous_value != fifo_p_in) begin
        count <= count + 1'b1;

        if (count == 3'd0)
            wr_en_indicator_x <= 1'b1;
        else
            wr_en_indicator_x <= 1'b0;
    end 
    else begin
        count <= 3'b0;
        wr_en_indicator_x <= 1'b0;
    end
end

UART_tx_new inst_tx (
                    .tx_p_in(tx_fifo_data_out),
                    .tx_en(TX_en),
                    .tx_clock(clock_x),// clock4  to clcok
                    .tx_reset(reset),
                    //.wr_indicator(wr_en_indicator),/////
                    .tx_s_out(TXD),
                    .completer(completer_wire)
                    );    

// Instantiate FIFO
ASYNC_FIFO inst_TX_FIFO (
                        .wr_clock(clock),
                        .wr_reset(reset),
                        .wr_en(tx_fifo_wr_en),///
                        .din(fifo_p_in),
                        .rd_clock(clock_x),// clock --> clock4 //4 times slower clock
                        .rd_reset(reset),
                        .rd_en(tx_fifo_rd_en),///
                        .dout(tx_fifo_data_out),
                        .full(tx_fifo_full),
                        .empty(tx_fifo_empty)
                        );

endmodule  
