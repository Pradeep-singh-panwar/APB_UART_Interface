`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2025 15:24:10
// Design Name: 
// Module Name: tb_APB_UART_REG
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


module tb_APB_UART_REG();
reg PCLK;         // Clock
reg PRESETn;      // Reset
reg PSEL;         // Device select
reg [11:2] PADDR; // Address
reg PENABLE;      // Transfer control
reg PWRITE;       // Write control
reg [31:0] PWDATA;// Write data
wire [7:0] TX_DATA;// TX Data for FIFO connection
wire  PREADY;      // Device ready
wire  PSLVERR;    // Device error response
reg [7:0] RX_DATA;// RX Data for FIFO connection
wire [31:0] PRDATA;// Read data
reg tx_full;      // TX FIFO Full
reg rx_full;     // RX FIFO Full
reg tx_empty;     // TX FIFO Empty
wire   TXen;        // Transmit enabled
wire [19:0] BAUDDIV;// Baud rate (x16) Tick
wire  TXINT;       // Transmit Interrupt
wire  RXINT;       // Receive Interrupt
wire TXOVRINT;     // Transmit overrun Interrupt
wire RXOVRINT;     // Receive overrun Interrupt
wire  UARTINT;

// wire if needed 
// instantiation 
APB_UART_REG uart_instance (
    .PCLK(PCLK),
    .PRESETn(PRESETn),
    .PSEL(PSEL),
    .PENABLE(PENABLE),
    .PWRITE(PWRITE),
    .PADDR(PADDR),
    .PWDATA(PWDATA),
    .TX_DATA(TX_DATA),
    .RX_DATA(RX_DATA),
    .PRDATA(PRDATA),
    .PREADY(PREADY),
    .PSLVERR(PSLVERR),
    .TXen(TXen),
    .TXINT(TXINT),
    .RXINT(RXINT),
    .TXOVRINT(TXOVRINT),
    .RXOVRINT(RXOVRINT),
    .UARTINT(UARTINT),
    .tx_full(tx_full),
    .rx_full(rx_full),
    .tx_empty(tx_empty),
    .BAUDDIV(BAUDDIV))
    ;
// reset 

// clock
initial begin 
PCLK = 1'b0;
forever #41.67 PCLK = ~PCLK;
end 
// $display 
// stimulus 
initial begin 
//PCLK =1'b0;
PRESETn = 1'b0;
PSEL =1'b0;
PENABLE =1'b0;
PADDR =10'b0;
PWRITE =1'b0;
PWDATA =32'b0;
tx_full= 1'b0;
rx_full = 1'b0;
tx_empty = 1'b1;
RX_DATA = 8'h00;
//BAUDDIV = 1250;
end
wire [6:0] ctrl = uart_instance.CTRL;
wire [3:0] state = uart_instance.STATE;
wire [3:0] intstatus_intclear = uart_instance.INTSTATUS;

///////////////////////////////////////////////////////////////////////////
initial begin
@(posedge PCLK);
PRESETn=1'b1;

@(posedge PCLK);
PSEL=1'b1; PENABLE=1'b1; PWRITE=1'b1; PADDR=10'h010; PWDATA=20'd1253;// write //bauddiv
@(posedge PCLK);
PWRITE=1'b0; PADDR=10'h010;// read //bauddiv
@(posedge PCLK);
PWRITE=1'b1; PADDR=10'h00c;// write //intstatus/intclear
@(posedge PCLK);
PADDR=10'h008;
@(posedge PCLK);
PADDR=10'h004;
@(posedge PCLK);
PADDR=10'h000;
@(posedge PCLK);
PWRITE=1'b0;PADDR=10'h00c;
@(posedge PCLK);
PADDR=10'h008;
@(posedge PCLK);
PADDR=10'h004;
@(posedge PCLK);
PADDR=10'h000;
@(posedge PCLK);
PWRITE =1'b1; tx_full =1'b1;tx_empty =1'b0;PWDATA=20'd1253;
@(posedge PCLK);
PWRITE =1'b0;
repeat(10) @(posedge PCLK) ;
end
// $stop // $finish 
endmodule
//PADDR=10'h008; PADDR=10'h004;PADDR=10'h000;PWDATA=20'd1253;