`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.06.2025 11:37:00
// Design Name: 
// Module Name: UART_RX_FIFO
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


module UART_RX_FIFO(
                    input clock,
                    input clock_x,// clock added to se behaviour of tx 
                    input reset,
                    //input RX_en,
                    input RXD,
                    output wire [7:0] fifo_p_out,
                    output wire rx_fifo_empty, 
                    output wire rx_fifo_full 
                    );
// wires
// wire for connecting rx out and fifo in 
wire [7:0] rx_out_fifo_in;
            
//wire [7:0] rx_fifo_data_out;
wire valid_wire;  
//wire rx_fifo_empty, rx_fifo_full;
wire rx_fifo_wr_en, rx_fifo_rd_en; 
//reg wr_en_indicator_x;
//reg [1:0] count;
assign rx_fifo_wr_en = (valid_wire == 1'b1) && !rx_fifo_full;

// Ensure reading occurs **only after previous transmission completes**.
assign rx_fifo_rd_en = !rx_fifo_empty;// && //(|| TX_en == 1'b1) 
                   
                    
// instantiate RX 
 UART_rx_new inst_rx(
                    .rx_s_in(RXD),  
                    .rx_clock(clock_x),
                    .rx_reset(reset),
                    //.RX_en(RX_en),
                    .rx_p_out(rx_out_fifo_in),// fifo in
                    .valid(valid_wire)// if fifo if not full validate will signal to wirte data to fifo
                    );
// instantiate ASYNC_FIFO
ASYNC_FIFO inst_RX_FIFO (
                        .wr_clock(clock_x),
                        .wr_reset(reset),
                        .wr_en(rx_fifo_wr_en),///
                        .din(rx_out_fifo_in),
                        .rd_clock(clock),// slower clock 
                        .rd_reset(reset),
                        .rd_en(rx_fifo_rd_en),///
                        .dout(fifo_p_out),
                        .full(rx_fifo_full),
                        .empty(rx_fifo_empty)
                        );
                    

endmodule
