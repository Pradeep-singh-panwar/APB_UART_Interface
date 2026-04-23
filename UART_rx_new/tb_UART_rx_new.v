`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10.06.2025 12:24:55
// Design Name: 
// Module Name: tb_UART_rx_new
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

module tb_UART_rx_new();
reg rx_s_in ;
reg rx_clock;
reg rx_reset;
//reg RX_en;
wire [7:0] rx_p_out;
wire valid;

// wires 
wire rx_l_s         = inst.rx_l_s;
wire [7:0] out_reg  = inst.out_reg;
wire [1:0] P_state  = inst.P_state;
wire [1:0] N_state  = inst.N_state;
wire [3:0] count    = inst.count;
wire [3:0] count_8  = inst.count_8;
wire rx_clock_16    = inst.rx_clock_16;
wire [3:0] counter  =  inst.counter;
// instantiate 
UART_rx_new inst (.rx_s_in(rx_s_in),
                  .rx_clock(rx_clock),
                  .rx_reset(rx_reset),
                 // .RX_en(RX_en),
                  .rx_p_out(rx_p_out),
                  .valid(valid)
                  );
// clock define 
initial begin
rx_clock = 1'b0;
forever #5 rx_clock = ~rx_clock;
end 
// reset define 
initial begin
rx_reset = 1'b0;
#3 rx_reset = 1'b1;
end 
///// stimulate 
initial begin
@(posedge rx_clock_16)
//RX_en = 1'b1;// enable bit 
@(posedge rx_clock_16)
rx_s_in = 1'b1;// start bit 
// data = 8'b01101000// 
@(posedge rx_clock_16) 
rx_s_in = 1'b0;
@(posedge rx_clock_16) 
rx_s_in = 1'b1;//RX_en = 1'b0;
@(posedge rx_clock_16) 
rx_s_in = 1'b1;
@(posedge rx_clock_16) 
rx_s_in = 1'b0;
@(posedge rx_clock_16) 
rx_s_in = 1'b1;
@(posedge rx_clock_16) 
rx_s_in = 1'b0;
@(posedge rx_clock_16) 
rx_s_in = 1'b0;
@(posedge rx_clock_16) 
rx_s_in = 1'b0;

//////////////
// 2nd data 
repeat (20) @(posedge rx_clock_16)
rx_s_in = 1'b0;
@(posedge rx_clock_16)
//RX_en = 1'b1;// start bit 
rx_s_in = 1'b1;
///////// 8 bit data  = 8'b 00101110
@(posedge rx_clock_16)
rx_s_in = 1'b0;//RX_en = 1'b0;
@(posedge rx_clock_16)
rx_s_in = 1'b0;
@(posedge rx_clock_16)
rx_s_in = 1'b1;
@(posedge rx_clock_16)
rx_s_in = 1'b0;
@(posedge rx_clock_16)
rx_s_in = 1'b1;
@(posedge rx_clock_16)
rx_s_in = 1'b1;
@(posedge rx_clock_16)
rx_s_in = 1'b1;
@(posedge rx_clock_16)
rx_s_in = 1'b0;

end 
endmodule