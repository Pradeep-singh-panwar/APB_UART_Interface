`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.04.2025 12:27:14
// Design Name: 
// Module Name: tb_ASYNC_FIFO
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

module tb_ASYNC_FIFO#(parameter depth = 16,
                  parameter width = 8,
                  parameter ptr_width = 4);
reg wr_clock,wr_reset,wr_en;
reg [width-1:0] din;
                  // read interface 
reg rd_clock,rd_reset;
reg rd_en;
wire [width-1:0] dout; 
                  // full empty 
wire full;
wire empty;

// declare wires and reg if required 

// reg  [width -1:0] mem [depth-1:0];  // what if mem [0:depth-1]
// /// pointers 
// reg  [(ptr_width-1):0]  rd_ptr ,wr_ptr;
// /// wires 
// wire [(ptr_width-1):0] wr_ptr_b_in_wire ;//rd_ptr_b_in_wire,,rd_ptr_g_sync_wire
// wire  [(ptr_width-1):0] wr_ptr_g_sync_wire ;
// wire [(ptr_width-1):0] wr_ptr_sync_g_wire,wr_ptr_b_out_wire;//rd_ptr_sync_g_wire,,rd_ptr_b_out_wire
// wire [(ptr_width-1):0] wr_ptr_x_wire_out ;//rd_ptr_x_wire_out,
// wire  [(ptr_width-1):0] wr_ptr_sync_sync_wire ; 



// instantiate top module 
ASYNC_FIFO inst (.wr_clock(wr_clock),
                 .wr_reset(wr_reset),
                 .wr_en(wr_en),
                 .din(din),
                 .rd_clock(rd_clock),
                 .rd_reset(rd_reset),
                 .rd_en(rd_en),
                 .dout(dout),
                 .full(full),
                 .empty(empty)
                 );
// define clock  for read 
initial begin 
wr_clock = 1'b0;
forever #5 wr_clock = ~wr_clock;
end 
// define clock  for write 
initial begin 
rd_clock = 1'b0;
forever #10 rd_clock = ~rd_clock;
end 

// define  reset condition for read 
initial begin 
wr_reset = 1'b0;
#3 wr_reset = 1'b1;
end
// define  reset condition for write
initial begin 
rd_reset = 1'b0;
#3 rd_reset = 1'b1;
end
// stimulus  for write only // till fifo goes full  
initial begin 
repeat(5) @(posedge rd_clock) 
 
@(posedge rd_clock) rd_en = 1'b1;
#4 wr_en = 1'b1;
#0 din =  8'b10110101;//0
#10 din = 8'b10101101;//1
#10 din = 8'b01110101;//2
#10 din = 8'b11110101;//3
#10 din = 8'b10111101;//4
#10 din = 8'b10110001;//5
#10 din = 8'b10111111;//6
#10 din = 8'b10110111;//7


@(posedge rd_clock) rd_en = 1'b0;
repeat (4) @(posedge rd_clock);
#4 wr_en = 1'b0;

 
//@ (posedge rd_clock) rd_en = 1'b1;
wr_en = 1'b1;

#10 din = 8'b10110101;//0
#10 din = 8'b10101101;//1
#10 din = 8'b01110101;//2
#10 din = 8'b11110101;//3
#10 din = 8'b10111101;//4

#10 din = 8'b10110101;//0
#10 din = 8'b10101101;//1
#10 din = 8'b01110101;//2
#10 din = 8'b11110101;//3
#10 din = 8'b10111101;//4

#10 din = 8'b10110101;//0
#10 din = 8'b10101101;//1
#10 din = 8'b01110101;//2
#10 din = 8'b11110101;//3
#10 din = 8'b10111101;//4

#10 din = 8'b10110101;//0
#10 din = 8'b10101101;//1
#10 din = 8'b01110101;//2
#10 din = 8'b11110101;//3
#10 din = 8'b10111101;//4

#10 din = 8'b10110101;//0
#10 din = 8'b10101101;//1
#10 din = 8'b01110101;//2
#10 din = 8'b11110101;//3
#10 din = 8'b10111101;//4
@(posedge rd_clock) rd_en = 1'b1;
repeat (4) @(posedge rd_clock);
#10 din = 8'b10110001;//5
#10 din = 8'b10111111;//6
#10 din = 8'b10110111;//7
@(posedge rd_clock) rd_en = 1'b0;
repeat (4) @(posedge rd_clock);
#10 din = 8'b10110000;//check 
end 
// stimulus  for write  
//initial begin 
//#4 wr_en = 1'b1;
//end 

endmodule
