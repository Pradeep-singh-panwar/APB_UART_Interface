
`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.04.2025 12:20:04
// Design Name: 
// Module Name: ASYNC_FIFO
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

module ASYNC_FIFO #(parameter depth = 16, //16
                  parameter width = 8,
                  parameter ptr_width = 4,
                  parameter ptr_1up = ptr_width +1)
                 (// write interface 
                  input wr_clock,wr_reset,
                  input wr_en,
                  input [width-1:0] din,
                  // read interface 
                  input rd_clock,rd_reset,
                  input rd_en,
                  output reg [width-1:0] dout, 
                  // full empty 
                  output full,
                  output empty
                 );
                 
  
   reg  [(ptr_1up-1):0]  rd_ptr ,wr_ptr;
  /// wires 
  wire [(ptr_1up-1):0] rd_ptr_g_sync_wire ;//wr_ptr_b_in_wire,//rd_ptr_b_in_wire,,rd_ptr_g_sync_wire
  wire  [(ptr_1up-1):0] wr_ptr_g_sync_wire ;
  reg [(ptr_1up-1):0] wr_ptr_sync_g_wire,rd_ptr_sync_g_wire;
  wire [(ptr_1up-1):0] wr_ptr_b_out_wire,rd_ptr_b_out_wire;//rd_ptr_sync_g_wire,,rd_ptr_b_out_wire
  //wire [(ptr_1up-1):0] wr_ptr_x_wire_out ;//rd_ptr_x_wire_out,
  reg  [(ptr_1up-1):0] wr_ptr_sync_sync_wire,rd_ptr_sync_sync_wire ; 
  reg  [(ptr_1up-1):0] wr_ptr_flop_sync_wire,rd_ptr_flop_sync_wire;
  /////////////////////////////////////////////////
  
  //// full condition 
  //// empty condition 
  //assign wr_ptr_b_out_wire = 4'b0;
  //assign rd_ptr_b_out_wire = 4'b0;
  assign empty = (wr_ptr_b_out_wire == rd_ptr);
  assign full = (wr_ptr[ptr_1up-1] != rd_ptr_b_out_wire[ptr_1up-1]) && (wr_ptr[(ptr_1up-2):0] == rd_ptr_b_out_wire[(ptr_1up-2):0]);

                
 // memory 
 reg  [(width -1):0] mem [(depth-1):0]; //(depth -9) // what if mem [0:depth-1]
 /// what if not full 
 integer i;
 always @(posedge wr_clock or negedge wr_reset) begin 
         if (!wr_reset) begin 
            wr_ptr <=0;
            for (i = 0; i < depth; i = i + 1)
                mem[i] <= 0;
            end 
            else if (wr_en && !full)begin 
                    mem[wr_ptr] <= din;
                    //wr_ptr <= wr_ptr +1'b1;
                    //wr_ptr <= (wr_ptr + 1'b1) & {(ptr_1up){1'b1}};
                    wr_ptr <= (wr_ptr + 1'b1) & ((1 << ptr_1up) - 1); // mask to max allowed ptr range
                 end 
         end 
 /// what if not empty 
 always @(posedge rd_clock or negedge rd_reset) begin
   
        if (!rd_reset) 
            begin 
            rd_ptr <= 0;
            dout <=0; /// if not declered :: warning :: mixing reset and no-reset logic
            end 
        else if(rd_en && !empty) 
            begin 
            dout<= mem[rd_ptr]  ;
            rd_ptr <= rd_ptr + 1'b1;
            end 
 end 
/////////////////////////////////////////////
//   instantiate B2G convertor for rd_wr_ptr
B2G_convertor inst_b2g_w (.b_rd_ptr(rd_ptr), // wire --> rd_ptr   // 
                          .b_wr_ptr(wr_ptr),  // wire --> wr_ptr   ///////////////
                          .g_2_sync_rd_ptr(rd_ptr_g_sync_wire), // wire --> rd_ptr_g_sync_wire // 
                          .g_2_sync_wr_ptr(wr_ptr_g_sync_wire) // wire --> wr_ptr_g_sync_wire  ///////////////
                          );
// inatantiate G2B convertor for rd_wr_ptr
G2B_convertor inst_g2b_w (.sync_2_g_rd_ptr(rd_ptr_sync_g_wire), // wire--> rd_ptr_sync_g_wire //
                          .sync_2_g_wr_ptr(wr_ptr_sync_g_wire), // wire --> wr_ptr_sync_g_wire
                          .b_sync_rd_ptr(rd_ptr_b_out_wire),    // wire --> rd_ptr_b_out_wire // 
                          .b_sync_wr_ptr(wr_ptr_b_out_wire)     // wire --> wr_ptr_b_out_wire 
                          );                         
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
///// ***************write synchroizer**************** /////
always @(posedge wr_clock)  begin
wr_ptr_flop_sync_wire <= wr_ptr_g_sync_wire;
end 
//
always @(posedge rd_clock ) begin 
wr_ptr_sync_sync_wire <= wr_ptr_flop_sync_wire;
wr_ptr_sync_g_wire <= wr_ptr_sync_sync_wire;
end

//// ******************read synchronizer ******************** //////
always @(posedge rd_clock)  begin
rd_ptr_flop_sync_wire <= rd_ptr_g_sync_wire;
end 
//
always @(posedge wr_clock ) begin 
rd_ptr_sync_sync_wire <= rd_ptr_flop_sync_wire;
rd_ptr_sync_g_wire <= rd_ptr_sync_sync_wire;
end
//////////////////////////////////////////////
endmodule

