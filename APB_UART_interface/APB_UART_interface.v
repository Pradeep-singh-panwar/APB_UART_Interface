`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.06.2025 16:47:27
// Design Name: 
// Module Name: APB_UART_interface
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


module APB_UART_interface(
                            input wire  RXD,
                            output wire TXD,  
                            input wire clk_in1,            // ravi
                            input rst_in,                   //ravi
                           // input reset_mmcm,               //ravi
//                            input wire PCLK,
//                            input wire PRESETn,         // Reset
                            input wire PSEL,            // Device select
                            input wire [11:2] PADDR,    // Address
                            input wire PENABLE,         // Transfer control
                            input wire PWRITE,          // Write control
                            input wire [31:0] PWDATA,   // Write data
                            output wire [7:0] TX_DATA,   // TX Data for FIFO connection
                            output wire PREADY,         // Device ready
                            output wire PSLVERR,        // Device error response
                           // input wire [7:0] RX_DATA,   // RX Data for FIFO connection
                            output wire [31:0] PRDATA,   // Read data
                            //output reg TXEN,            // Transmit enabled
                            //output reg [19:0] BAUDDIV,  // Baud rate (x16) Tick
                            output wire BAUDTICK,
                            output wire TXINT,           // Transmit Interrupt
                            output wire RXINT,           // Receive Interrupt
                            output wire TXOVRINT,        // Transmit overrun Interrupt
                            output wire RXOVRINT,        // Receive overrun Interrupt
                            output wire UARTINT 
                            //input wire tx_full,      // TX FIFO Full
                            //input wire rx_full,      // RX FIFO Full
                            //input wire tx_empty,     // TX FIFO Empty
                            );

// includes wire for internal connections 
//wire RXEN;
wire TX_en;

//wire [7:0]  tx_data; //data --> reg bank to tx fifo
wire [7:0]  rx_data;// data --> rx fifo to reg bank 

wire tx_full, rx_full, tx_empty, rx_empty;
wire [19:0] baud_div;
// include assignments of signals 

//////ravi start//////////////////////
wire PCLK;
wire PRESETn;
wire locked;
  clk_wiz_0  inst
  (
  // Clock out ports  
  .clk_out1(PCLK),
  // Status and control signals               
  .reset(rst_in), 
  .locked(locked),
 // Clock in ports
  .clk_in1(clk_in1)
  );
  
 // Reset Generation using LOCKED
      //========================================================
      reg [1:0] rst_sync;
  
      always @(posedge PCLK or negedge locked) begin
          if (!locked)
              rst_sync <= 2'b11;   // hold reset when not locked
          else
              rst_sync <= {rst_sync[0], 1'b0};
      end
  
      assign PRESETn = rst_sync[1] | rst_in; 
  
  ///////////////ravi end///////////////////
// instantiate modules 
////////
UART_RX_FIFO inst_rf (
                      .clock(PCLK),
                      .clock_x(BAUDTICK),// clock added to se behaviour of tx 
                      .reset(PRESETn),
                      //.RX_en(RXEN),
                      .RXD(RXD),
                      .fifo_p_out(rx_data),
                      .rx_fifo_full(rx_full),
                      .rx_fifo_empty(rx_empty)
                      );
////////                      
UART_TX_FIFO inst_tf ( 
                      .clock(PCLK),
                      .clock_x(BAUDTICK),// clock added to se behaviour of tx 
                      .reset(PRESETn),
                      .TX_en(TX_en),
                      .fifo_p_in(TX_DATA),
                      .TXD(TXD),
                      .tx_fifo_full(tx_full),
                      .tx_fifo_empty(tx_empty)
                      );
////////
baud_rate_ganerator inst_brg (
                              .g_clock(PCLK),
                              .g_reset(PRESETn),
                              .divisor(baud_div),
                              .baud_clk(BAUDTICK)
                              );
////////
APB_UART_REG inst_reg ( 
                       .PCLK(PCLK),         // Clock
                       .PRESETn(PRESETn),      // Reset
                       .PSEL(PSEL),         // Device select
                       .PADDR(PADDR), // Address
                       .PENABLE(PENABLE),      // Transfer control
                       .PWRITE(PWRITE),       // Write control
                       .PWDATA(PWDATA),// Write data
                       .TX_DATA(TX_DATA),// TX Data for FIFO connection
                       .PREADY(PREADY),      // Device ready
                       .PSLVERR(PSLVERR),     // Device error response
                       .RX_DATA(rx_data),// RX Data for FIFO connection
                       .PRDATA(PRDATA),// Read data
                       .tx_full(tx_full),      // TX FIFO Full
                       .rx_full(rx_full),      // RX FIFO Full
                       .tx_empty(tx_empty),     // TX FIFO Empty
                       .TXen(TX_en),        // Transmit enabled
                       //.RXEN(RXEN),
                       .BAUDDIV(baud_div),// Baud rate (x16) Tick
                       .TXINT(TXINT),       // Transmit Interrupt
                       .RXINT(RXINT),       // Receive Interrupt
                       .TXOVRINT(TXOVRINT),     // Transmit overrun Interrupt
                       .RXOVRINT(RXOVRINT),     // Receive overrun Interrupt
                       .UARTINT(UARTINT)
                      );
////////
endmodule
