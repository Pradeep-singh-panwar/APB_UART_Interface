`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10.06.2025 12:22:18
// Design Name: 
// Module Name: UART_rx_new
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

//////////////////////////////////////////////////////////
`define IDLE   2'b00
`define SHIFT  2'b01
`define STOP   2'b10

module UART_rx_new(
                    input rx_s_in,
                    input rx_clock,
                    input rx_reset,
                   // input RX_en,
                    output reg [7:0] rx_p_out,
                    output reg valid
                    );

reg rx_l_s;
reg [7:0] out_reg;
reg [1:0] P_state, N_state;
reg rx_clock_16;
reg [3:0] count;
reg [2:0] count_8;
reg [3:0] counter;
//reg [3:0] count_stop;
always @(posedge rx_clock or negedge rx_reset) begin
    if(!rx_reset) begin 
        counter <= 4'd0;
        rx_p_out <= 8'b0;
        out_reg <= 8'b0;
        end 
    else if(counter <4'd15)begin
            counter <= counter +1'b1;
            end 
    else if (counter == 4'd15 && rx_l_s == 1'b1)begin
             //out_reg <= {out_reg[6:0], rx_s_in}; 
             // for msb use this -->> 
             out_reg <= {rx_s_in,out_reg[7:1]};// executes lsb first
             counter <= 4'd0;
             end 
    else if (P_state == `STOP) begin
            rx_p_out <= out_reg;
            end
    else if (P_state == `IDLE) begin
            rx_p_out <= 8'd0;
             out_reg <= 8'b0;
              counter <= 4'd0;
            end 
end 

//  Generates rx_clock_16 from rx_clock
always @(posedge rx_clock or negedge rx_reset) begin
    if (!rx_reset) begin
        count_8 <= 3'd0;
        rx_clock_16 <= 1'b0;
    end else begin
        if (count_8 < 3'd7) begin
            count_8 <= count_8 + 1'b1;
        end else begin
            rx_clock_16 <= ~rx_clock_16;
            count_8 <= 3'd0;
        end
    end
end

// state and output register updates
always @(posedge rx_clock_16 or negedge rx_reset) begin
    if (!rx_reset) begin
        P_state <= `IDLE;
       
        count <= 4'd0;
    end else begin
        P_state <= N_state;
        // Counter for 8 bits
        if (P_state == `SHIFT) begin
            count <= count + 1'b1;
        end else if (P_state == `IDLE) begin
            count <= 4'd0;
        end
    end
end

//next state, rx_l_s, and valid signal logic
always @(*) begin
    // Defaults
    N_state = P_state;
    rx_l_s = 1'b0;

    case (P_state)
        `IDLE: begin
              // rx_p_out <= 8'd0;
              if (rx_s_in) begin// if  is replaced by RX_en and sent saperately then in shift state change count to 7 form 8 
                  N_state = `SHIFT;
                  rx_l_s = 1'b0; // only desable rx_l_s 
                  end
        end
        `SHIFT: begin
                rx_l_s = (count < 4'd8) ? 1'b1 : 1'b0; // count <4'd8 // this will count 8 bit only 8 bits given in this range
                if (count == 4'd8) begin////
                    N_state = `STOP;
                    end else begin
                        N_state = `SHIFT;
                        end
                end

        `STOP:  begin
                N_state = `IDLE;
                end

        default: N_state = `IDLE;
    endcase
end
always @(posedge rx_clock or negedge rx_reset)begin
    if(!rx_reset) begin 
         valid <= 1'b0;
        
    end
    else if (P_state == `STOP && rx_clock_16 == 1'b1 && count_8 == 4'd0)
             valid <= 1'b1;
             else 
             valid <= 1'b0;
end 
endmodule


/*
//////////////////////////////////////////////////////////////////////////////////
//`define IDLE   2'b00//`define START  2'b01
//`define SHIFT  2'b01
//`define STOP   2'b10

//module UART_rx_new(input rx_s_in ,
//                   input rx_clock,
//                   input rx_reset,
//                   output reg [7:0] rx_p_out,
//                   output reg valid
//                   );

//reg rx_l_s;     
//reg [7:0] out_reg ; 
//reg [1:0] P_state, N_state;// [2:0]  
//reg [3:0] count ;
//always @(posedge rx_clock or negedge rx_reset) begin 
//   if (!rx_reset) 
//       rx_p_out <= 8'b0;
//   else if (rx_l_s) begin 
//        out_reg <= {out_reg[6:0],rx_s_in};
//        end 
//   else 
//       rx_p_out <= out_reg;             
//end 
//////////////////////////////another always loop////////////////////////////////
//always @(posedge rx_clock or negedge rx_reset ) begin
//      if (!rx_reset) begin
//           P_state <= `IDLE;
//           count <= 4'b0000;  
//           end 
//      else begin
//        P_state <= N_state ;
//      case(P_state)
//     `IDLE: begin 
//            N_state = rx_s_in?`SHIFT:`IDLE; 
//            count <= 4'b0000; 
//            rx_l_s = 1'b1;
//            valid = 1'b0;
//            end
    
//     `SHIFT:begin 
//                if (count<4'd15) begin 
//                    count = count+ 1'b1;
                    
//                    if( count > 4'd6)
//                        rx_l_s = 1'b0;
////                    else if (4'd8< count <4'd15)
////                        rx_l_s = 1'b0;
//                    end 
//                else if (count == 4'd15)begin 
//                        valid = 1'b1;
//                        N_state = `STOP;
                        
//                     end
                
//                end
//     `STOP:begin 
//           N_state = `IDLE;
//           end 
         
//           endcase           
//end 
//end         
//endmodule


*/

/*

/////////////////////////////////////////////////////////////////////////
//`define IDLE   2'b00
//`define START  2'b01
//`define SHIFT  2'b10
//`define STOP   2'b11

//module UART_rx_new(
//    input rx_s_in,
//    input rx_clock,
//    input rx_reset,
//    output reg [7:0] rx_p_out,
//    output reg valid
//);

//reg rx_l_s;
//reg [7:0] out_reg;
//reg [1:0] P_state, N_state;
//reg [3:0] count;

//// data tranfer serialy to 
//always @(posedge rx_clock or negedge rx_reset) begin
//    if (!rx_reset) begin
//        P_state = N_state <= `IDLE;
       
//        rx_p_out <= 8'b0;
//        count <= 4'b0000;  
//        valid <= 1'b0;
//        rx_l_s <= 1'b0;
//    end else begin
//        P_state <= N_state; 
//        if (rx_l_s)
//            out_reg <= {out_reg[6:0], rx_s_in}; // Shift data when rx_l_s enabled
//        else
//            rx_p_out <= out_reg;
//    end
//end


//always @(posedge rx_clock or negedge rx_reset) begin
//    if (!rx_reset)
//        count <= 4'b0000;
//    else if (P_state == `SHIFT) begin
//        if (count < 4'd15)
//            count <= count + 1'b1;
//        else begin
//            valid <= 1'b1;
//            N_state <= `STOP;
//            count <= 4'b0000;
//        end
//    end
//end

//// **Combinational Logic: Next State and rx_l_s Control**
//always @(*) begin
//    case (P_state)
//        `IDLE: begin
//            N_state = rx_s_in ? `START : `IDLE; // Transition to `START` on rx_s_in
//            rx_l_s = 1'b0;
//            valid = 1'b0;
//        end

//        `START: begin
//            N_state = `SHIFT; // Transition to SHIFT in the next clock
//            rx_l_s = 1'b1; // Ensure rx_l_s is HIGH in START state
//        end

//        `SHIFT: begin
//            N_state = (count == 4'd15) ? `STOP : `SHIFT;
//            //rx_l_s = (count < 4'd7) ? 1'b1 : 1'b0;
//        end

//        `STOP: begin
//            N_state = `IDLE;
//            valid = 1'b0;
//        end

//        default: N_state = `IDLE;
//    endcase
//end

//endmodule





//            if(count < 4'd15&& count != 4'b0111 ) begin 
//               count = count +1'b1; 
//               rx_l_s =1'b1;
//            end 
//            else if (count == 4'b0111)begin
//                     rx_l_s =1'b0; //// rx_p_out updates 
//                    // count = count +1'b1; 
//                 end 
//            else if (count==4'b1111) begin
//                     valid   = 1'b1;
//                     N_state = `STOP;
//                     count   = 4'b0000;
                    
//                 end 
           
///////////////////////////////////////////////////////////

*/

/*


//`define IDLE   2'b00
//`define SHIFT  2'b01
//`define STOP   2'b10

//module UART_rx_new(
//                    input rx_s_in,
//                    input rx_clock,
//                    input rx_reset,
//                    output reg [7:0] rx_p_out,
//                    output reg valid
//                );

//reg rx_l_s;
//reg [7:0] out_reg;
//reg [1:0] P_state, N_state;
//reg rx_clock_16;
//reg [2:0] count;
//reg [3:0] count_16;

//always @(posedge rx_clock or negedge rx_reset) begin
//        if (!rx_reset) begin
//            count_16 = 4'd0;
//            rx_clock_16 = 1'b0;
//            end 
//        else if (count_16 < 4'd7) begin
//                count_16 = count_16+1'b1;
//                if (count_16 ==4'd7)begin
//                   rx_clock_16 = ~rx_clock_16;
//                   count_16 = 4'd0;
//                end 
//        end 
//end 
////serial to parallel  conversion of data//
//always @(posedge rx_clock_16 or negedge rx_reset) begin
//    if (!rx_reset) begin
//        P_state = N_state <= `IDLE;
//        rx_p_out <= 8'b0;
//        out_reg <= 8'b0;
//    end else begin
//        P_state <= N_state; 

//        if (rx_l_s)
//            out_reg <= {out_reg[6:0], rx_s_in}; // Shift 8 bits into out_reg

//        if (P_state == `STOP)
//            rx_p_out <= out_reg; // Assign received data to output
//    end
//end

//// counter managment
//always @(posedge rx_clock_16 ) begin
//    if (P_state == `SHIFT) begin
//        if (count < 4'd7)  ///
//            count <= count + 1'b1;
////        else 
////            count = 4'd0;
//    end
//end

////  State Transitions & rx_l_s Control
//always @(posedge rx_clock_16) begin
//    case (P_state)
//        `IDLE: begin
//            if (rx_s_in) 
//                N_state = `SHIFT;  // Transition once rx_s_in is detected
//            else 
//                N_state = `IDLE; 
//                count = 4'b0000;///
//                rx_l_s = 1'b1;
              
//        end

//        `SHIFT: begin
              
//            valid    = (count == 4'd7)? 1'b1 : 1'b0;
//            N_state  = (count == 4'd7)? `STOP : `SHIFT;  
//            rx_l_s   = (count < 4'd7)? 1'b1 : 1'b0; // rx_l_s stays high for first 8 bits, then low
//        end

//        `STOP: begin
//            N_state = `IDLE;
//            valid = 1'b0;
//        end

//        default: N_state = `IDLE;
//    endcase
//end

//endmodule
*/
