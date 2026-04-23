`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.06.2025 11:02:28
// Design Name: 
// Module Name: UART_tx_new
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
//////


`define IDLE  2'b00
`define START 2'b01
`define SHIFT_S 2'b10
`define STOP_S  2'b11

//`define IDLE  2'b00
//`define SHIFT_S 2'b01
//`define STOP_S  2'b10

module UART_tx_new (
                    input tx_clock,
                    input tx_reset,
                    input tx_en,
                    //input wr_indicator,
                    input [7:0] tx_p_in,
                    output reg tx_s_out,
                    output reg completer
                    );

reg [1:0] P_state, N_state;
reg [3:0] clk_count;     // counts 0-15 to pace each step
reg [3:0] bit_count;     // for sending 8 bits
reg [7:0] data_reg;
//reg wr_indi_reg;
//assign wr_indicator = wr_indi_reg ;
// Sequential state register
always @(posedge tx_clock or negedge tx_reset) begin
    if (!tx_reset) begin
        P_state <= `IDLE;// = N_state
       // N_state <= `IDLE;
        end 
    else
        P_state <= N_state; // <= to = 
end

// Counter and data handling logic
always @(posedge tx_clock or negedge tx_reset) begin
    if (!tx_reset) begin
        clk_count  <= 4'd0;
        bit_count  <= 4'd0;
        data_reg   <= 8'd0;
        tx_s_out   <= 1'b1;
        completer  <= 1'b1;   // completer to 1 form 0 ;
    end else begin
        case (P_state)

            `IDLE: begin
                tx_s_out  <= 1'b1;
                completer <= 1'b0;

                if (tx_en) begin
                    data_reg  <= tx_p_in;
                    end 
                    if( clk_count < 4'd15)
                    clk_count <= clk_count + 1'b1;
                    else if (clk_count == 4'd15) begin
                        bit_count <= 4'd0;
                        clk_count <= 4'd0;
                    end
//                end else begin
//                    clk_count <= 4'd0; // reset count if tx_en not held
//                end
            end
/////////////////////////////////////////////////////////////////////
        `START: begin
                tx_s_out  <= 1'b1;
               // wr_indi_reg <= 1'b1;////////////
                 if( clk_count < 4'd15)
                   clk_count <= clk_count + 1'b1;
                   else if (clk_count == 4'd15) begin
                       bit_count <= 4'd0;
                       clk_count <= 4'd0;
                   end
                end 
//////////////////////////////////////////////////////////////////////
/// check // +working

        `SHIFT_S: begin       
            if (clk_count == 4'd0)
                tx_s_out <= data_reg[0];
        
            if (clk_count == 4'd15) begin
                clk_count <= 4'd0;
                bit_count <= bit_count + 1'b1;
                data_reg  <= {1'b0, data_reg[7:1]}; // SHIFT_S right
                //data_reg  <= {data_reg[6:0],1'b0};
            end else begin
                clk_count <= clk_count + 1'b1;
            end
        end

// working 
//            `SHIFT_S: begin
//                tx_s_out <= data_reg[0];

//                if (clk_count == 4'd15) begin
//                    clk_count <= 4'd0;
//                    bit_count <= bit_count + 1'b1;
//                    data_reg  <= {1'b0, data_reg[7:1]}; // shift right
//                end else begin
//                    clk_count <= clk_count + 1'b1;
//                end
//            end

            `STOP_S: begin
                tx_s_out <= 1'b1;

                if (clk_count == 4'd0)
                    completer <= 1'b1;
                else
                    completer <= 1'b0;

                if (clk_count == 4'd15)
                    clk_count <= 4'd0;
                else
                    clk_count <= clk_count + 1'b1;
            end

        endcase
    end
end
//always @(posedge tx_clock) begin
//if(P_state==`START)begin
//            wr_indi_reg <= 1'b1;
            
//           end 
//   else 
//    wr_indi_reg <= 1'b0;
//end
// Next state logic
always @(*) begin
  //  N_state = P_state;

    case (P_state)
        `IDLE: begin
            if (clk_count == 4'd15)
                N_state = `START;//`SHIFT_S;
            else 
                N_state = `IDLE;
        end
        /////////////////////////////////////////
        `START:begin
                if (clk_count == 4'd15)
                    N_state = `SHIFT_S;
                else 
                     N_state = `START;
               end
       ///////////////////////////////////////////
        `SHIFT_S: begin
            if (bit_count == 4'd7 && clk_count == 4'd15)
                N_state = `STOP_S;
            else 
                N_state = `SHIFT_S;
        end

        `STOP_S: begin
            if (clk_count == 4'd15)
                N_state = `IDLE;
            else
                N_state = `STOP_S;
        end

        default: N_state = `IDLE;
    endcase
end

endmodule

//`define IDLE   2'b00
//`define START  2'b01
//`define SHIFT_S  2'b10
//`define STOP   2'b11

//module UART_tx_new  (
//                    input tx_clock,
//                    input tx_reset,
//                    input tx_en,
//                    input [7:0] tx_p_in,
//                    output reg tx_s_out,
//                    output reg completer
//                    );

//reg [1:0] P_state, N_state;
//reg [7:0] data_reg;
//reg [3:0] bit_count;
//reg [3:0] clk_count;
////reg tx_en_d;

//// Rising edge detector for tx_en
////wire tx_en_rising = tx_en & ~tx_en_d;

////always @(posedge tx_clock or negedge tx_reset) begin
////    if (!tx_reset)
////        tx_en_d <= 0;
////    else
////        tx_en_d <= tx_en;
////end

//// Sequential logic: update state, counters, and outputs
//always @(posedge tx_clock or negedge tx_reset) begin
//    if (!tx_reset) begin
//        P_state     <= `IDLE;
//        clk_count   <= 4'd0;
//        bit_count   <= 4'd0;
//        data_reg    <= 8'd0;
//        tx_s_out    <= 1'b1;
//        completer   <= 1'b0;
//    end else begin
//        P_state <= N_state; // Update state from N_state
//        completer <= 1'b0; // Default

//        case (P_state)
//            `IDLE: begin
//                tx_s_out <= 1'b1;
//               // clk_count <= 0;
//                bit_count <= 4'd0;
               
//                if (clk_count == 4'd15 && tx_en== 1'b1) begin
//                    clk_count <= 4'd0;
//                    data_reg  <= tx_p_in; 
//                end else begin
//                    clk_count <= clk_count + 1'b1;
//                end
//            end

//            `START: begin
//                tx_s_out <= 1'b0; // Start bit
//                if (clk_count == 4'd15) begin
//                    clk_count <= 4'd0;
//                end else begin
//                    clk_count <= clk_count + 1'b1;
//                end
//            end

//            `SHIFT_S: begin
//                tx_s_out <= data_reg[0];
//                if (clk_count == 4'd15) begin
//                    clk_count <= 4'd0;
//                    data_reg <= {1'b0, data_reg[7:1]};
//                    bit_count <= bit_count + 1'b1;
//                end else begin
//                    clk_count <= clk_count + 1'b1;
//                end
//            end

//            `STOP: begin
//                tx_s_out <= 1'b1; // Stop bit
//                if (clk_count == 4'd15) begin
//                    clk_count <= 4'd0;
//                    completer <= 1'b1;
//                end else begin
//                    clk_count <= clk_count + 1'b1;
//                end
//            end
//        endcase
//    end
//end

//// Combinational logic: determine next state
//always @(*) begin
//    N_state = P_state; // Default stay

//    case (P_state)
//        `IDLE: begin
//            if (tx_en && clk_count == 4'd15)
//                N_state = `START;
//        end

//        `START: begin
//            if (clk_count == 4'd15)
//                N_state = `SHIFT_S;
//        end

//        `SHIFT_S: begin
//            if (bit_count == 4'd8 && clk_count == 4'd15)
//                N_state = `STOP;
//        end

//        `STOP: begin
//            if (clk_count == 4'd15)
//                N_state = `IDLE;
//        end
//    endcase
//end

//endmodule
////////////////////////////////////////////////////////////////////////////////////
//`define IDLE   2'b00
//`define SHIFT  2'b01
//`define STOP   2'b10

//module UART_tx_new(
//    input tx_clock,
//    input tx_reset,
//    input tx_en,
//    input [7:0] tx_p_in,
//    output reg tx_s_out,
//    output reg completer
//);

//reg [1:0] P_state, N_state;
//reg [7:0] data_reg;
//reg [3:0] bit_count;      // Counts transmitted bits (0-8)
//reg [3:0] clk_count;      // 16x oversampling counter

//wire sample_tick;
//assign sample_tick = (clk_count == 4'd15);// sample_tick = (clk_count==4'd15);   // both are equivalent 

//// Clock cycle counter for sampling tick generation
//always @(posedge tx_clock or negedge tx_reset) begin
//    if (!tx_reset)
//        clk_count <= 4'd0;
//    else if (sample_tick)
//        clk_count <= 4'd0;
//    else
//        clk_count <= clk_count + 1'b1;
//end

//// FSM and bit shift register update
//always @(posedge tx_clock or negedge tx_reset) begin
//    if (!tx_reset) begin
//        P_state <= `IDLE;
//        bit_count <= 4'd0;
//        data_reg <= 8'd0;
//    end else if (sample_tick) begin
//        P_state <= N_state;
//        if (P_state == `IDLE && tx_en) begin
//            data_reg <= tx_p_in;
//            bit_count <= 4'd0;
//        end else if (P_state == `SHIFT) begin
//            data_reg <= {1'b0, data_reg[7:1]};
//            bit_count <= bit_count + 1'b1;
//        end
//    end
//end

//// Combinational logic for FSM next state and serial output
//always @(*) begin
//    N_state = P_state;
//    tx_s_out = 1'b1;  // Default: idle state

//    case (P_state)
//        `IDLE: begin
//            if (tx_en) begin
//                N_state = `SHIFT;
//                tx_s_out = 1'b0; // Start bit
//            end
//        end

//        `SHIFT: begin
//            tx_s_out = data_reg[0];  // LSB first
//            if (bit_count == 4'd8)
//                N_state = `STOP;
//        end

//        `STOP: begin
//            tx_s_out = 1'b1; // Stop bit
//            N_state = `IDLE;
//        end

//        default: N_state = `IDLE;
//    endcase
//end

//// Completer flag logic
//always @(posedge tx_clock or negedge tx_reset) begin
//    if (!tx_reset)
//        completer <= 1'b0;
//    else if (P_state == `STOP && sample_tick)
//        completer <= 1'b1;
//    else
//        completer <= 1'b0;
//end

//endmodule

/*
`define IDLE   2'b00
`define SHIFT  2'b01
`define STOP   2'b10

module UART_tx_new(
                    input tx_clock,
                    input tx_reset,
                    input tx_en,
                    input [7:0] tx_p_in,
                    output reg tx_s_out,
                    output reg completer
                    );

reg [1:0] P_state, N_state;
reg tx_clock_16;
//reg [3:0] count_16;
reg [3:0] count;
reg [7:0] data_reg;

// Clock Divider: generates tx_clock_16 from tx_clock (divide by 16)
reg [2:0] clk_div;
always @(posedge tx_clock or negedge tx_reset) begin
    if (!tx_reset) begin
        clk_div <= 3'd0;
        tx_clock_16 <= 1'b0;
    end else begin
        if (clk_div < 3'd7) begin
            clk_div <= clk_div + 1'b1;
        end else begin
            clk_div <= 3'd0;
            tx_clock_16 <= ~tx_clock_16;
        end
    end
end

// Sequential: FSM state and data shift counter
always @(posedge tx_clock_16 or negedge tx_reset) begin
    if (!tx_reset) begin
        P_state <= `IDLE;
        count   <= 4'd0;
        data_reg <= 8'd0;
    end else begin
        P_state <= N_state;

        if (P_state == `IDLE && tx_en) begin
            data_reg <= tx_p_in;
            count <= 4'd0;
        end else if (P_state == `SHIFT) begin
            data_reg <= {1'b0, data_reg[7:1]}; // Shift right (LSB first)
            count <= count + 1'b1;
        end
    end
end

// FSM next state and tx_s_out logic
always @(*) begin
    N_state = P_state;
    tx_s_out = 1'b1;  // Idle state is HIGH by UART standard
   // completer = 1'b0;

    case (P_state)
        `IDLE: begin
            if (tx_en) begin
                N_state = `SHIFT;
                tx_s_out = 1'b0;  // Start bit
            end
        end

        `SHIFT: begin
            tx_s_out = data_reg[0];  // Send LSB first
            if (count == 4'd8) begin
                N_state = `STOP;
            end else begin
                N_state = `SHIFT;
            end
        end

        `STOP: begin
            tx_s_out = 1'b1;  // Stop bit is HIGH
            N_state = `IDLE;
            //completer = 1'b1; // Transmission complete
        end

        default: begin
            N_state = `IDLE;
        end
    endcase
end

///// completer bit logic 
always @(posedge tx_clock or negedge tx_reset)begin
    if(!tx_reset) begin 
         completer <= 1'b0;
        
    end
    else if (P_state == `STOP && tx_clock_16 == 1'b1 && clk_div == 3'd0)
             completer <= 1'b1;
             else 
             completer <= 1'b0;
end 
endmodule
*/


/*
//`define IDLE  2'd0
////`define START 2'd1
//`define DATA  2'd1
//`define STOP  2'd2

//module UART_tx_new( 
//                   input tx_clock,
//                   input tx_reset,
//                   input tx_en,
//                   input [7:0] tx_p_in,
//                   output reg tx_s_out,
//                   output reg completion
//                   );
//// wire decleration 
//reg [2:0] count_8;
//reg tx_clock_16;
//reg [1:0] P_state, N_state;
//reg [3:0] count;
//reg tx_l_s ;
//reg completor;
//// conversion of parrallel data to serial based on tx_en 
////////////////// 
//always @(posedge tx_clock or negedge tx_reset) begin
//    if (!tx_reset) begin
//        count_8 <= 3'd0;
//    end else begin
//        if(count_8< 3'd7)
//           count_8 <= count_8 +1'b1;
//        else begin 
//            tx_clock_16 <= ~tx_clock_16;
//            count_8 <= 3'd0;
//            end
//    end  
//end 
//////////////////// 
//// state and output register updates 
//always @(posedge tx_clock_16 or negedge tx_reset) begin
//    if(!tx_reset) begin
//                  P_state <= `IDLE;
//                  count <= 4'd0;
//                  end 
//     else begin 
//          P_state <= N_state;
//          if (P_state == `DATA) 
//              count <= count +1'b1;
//          else if (P_state == `IDLE) 
//                   count <= 4'd0;
//          end     
//end 
//// next state / load_shift / completor logic
//always @(*) begin
// N_state = P_state;
// tx_l_s= 1'b0;
// completor = 1'b0;
//    case(P_state)
//    `IDLE:begin
//           if(tx_en) begin
//              N_state = `DATA;
//              tx_l_s = 1'b1;
//              end 
//          end 
//    `DATA:begin
//           tx_l_s = (count < 4'd8) ? 1'b1 : 1'b0;
//               if (count == 4'd8) begin////
//                   N_state = `STOP;
//                   completor = 1'b1;
//               end else begin
//                   N_state = `DATA;
//                   end 
//          end 
//    `STOP:begin
//          N_state = `IDLE;
//          completor = 1'b0;
//          end 
//     default: N_state =`IDLE;
//    endcase
 
//end       
//endmodule

*/

/*

//`define IDLE   2'b00
//`define SHIFT  2'b01
//`define STOP   2'b10

//module UART_tx_new (
//    input        tx_clock,       // Base system clock
//    input        tx_reset,
//    input        tx_en,          // Trigger to start transmission
//    input  [7:0] tx_p_in,        // 8-bit parallel data
//    output reg   tx_s_out,       // Serial output
//    output reg   completer       // Goes high after 8 bits + stop sent
//);


//reg [2:0] clk_count;             // Divide by 8
//reg tx_clock_16;

//// FSM + shift logic
//reg [1:0] P_state, N_state;
//reg [3:0] bit_count;
//reg [9:0] shift_reg;
//reg tx_shift_en;

//// Clock divider: generates tx_clock_16 from tx_clock
//always @(posedge tx_clock or negedge tx_reset) begin
//    if (!tx_reset) begin
//        clk_count    <= 3'd0;
//        tx_clock_16  <= 1'b0;
//    end else begin
//        if (clk_count < 3'd7)
//            clk_count <= clk_count + 1'b1;
//        else begin
//            clk_count   <= 3'd0;
//            tx_clock_16 <= ~tx_clock_16;
//        end
//    end
//end

//// FSM sequential logic
//always @(posedge tx_clock_16 or negedge tx_reset) begin
//    if (!tx_reset) begin
//        P_state   <= `IDLE;
//        bit_count <= 4'd0;
//    end else begin
//        P_state <= N_state;

//        if (P_state == `SHIFT)
//            bit_count <= bit_count + 1'b1;
//        else
//            bit_count <= 4'd0;
//    end
//end

//// FSM combinational logic
//always @(posedge tx_clock_16) begin
//    N_state     = P_state;
//    tx_shift_en = 1'b0;
//    completer   = 1'b0;

//    case (P_state)
//        `IDLE: begin
//            if (tx_en)
//                N_state = `SHIFT;
//        end

//        `SHIFT: begin
//            tx_shift_en = 1'b1;
//            if (bit_count == 4'd9)
//                N_state = `STOP;
//        end

//        `STOP: begin
//            N_state   = `IDLE;
//            completer = 1'b1;
//        end

//        default: N_state = `IDLE;
//    endcase
//end

//// Shift register
//always @(posedge tx_clock_16 or negedge tx_reset) begin
//    if (!tx_reset) begin
//        shift_reg <= 10'b1111111111;
//        tx_s_out  <= 1'b1;
//    end else begin
//        if (tx_en && P_state == `IDLE) begin
//            // Load data with start and stop bit
//            shift_reg <= {1'b1, tx_p_in, 1'b0};  
//        end else if (tx_shift_en) begin
//            tx_s_out  <= shift_reg[0];
//            shift_reg <= {1'b1, shift_reg[9:1]}; 
//        end
//    end
//end

//endmodule

*/

/*


//`define IDLE   2'b00
//`define DATA  2'b01
//`define STOP   2'b10

//module UART_tx_new( 
//                   input tx_clock,
//                   input tx_reset,
//                   input tx_en,
//                   input [7:0] tx_p_in,
//                   output reg tx_s_out,
//                   output reg completion
//                   );
//// wire decleration 
//reg [2:0] count_8;
//reg tx_clock_16;
//reg [1:0] P_state, N_state;
//reg [3:0] count;
//reg tx_l_s ;
//reg completor;
//reg [9:0] out_reg;
//// conversion of parrallel data to serial based on tx_en 
////////////////// 
//always @(posedge tx_clock or negedge tx_reset) begin
//    if (!tx_reset) begin
//        count_8 <= 3'd0;
//    end else begin
//        if(count_8< 3'd7)
//           count_8 <= count_8 +1'b1;
//        else begin 
//            tx_clock_16 <= ~tx_clock_16;
//            count_8 <= 3'd0;
//            end
//    end  
//end 
//////////////////// 
//// state and output register updates 
//always @(posedge tx_clock_16 or negedge tx_reset) begin
//    if(!tx_reset) begin
//                  P_state <= `IDLE;
//                  count <= 4'd0;
//                  out_reg = 10'b1111111111;
//                  end 
//     else begin 
//          P_state <= N_state;
//          if (P_state == `DATA) 
//              count <= count +1'b1;
//          else if (P_state == `IDLE) 
//                   count <= 4'd0;
//          end     
//end 
//// next state / load_shift / completor logic
//always @(*) begin
// N_state = P_state;
// tx_l_s= 1'b0;
// completor = 1'b0;
//    case(P_state)
//    `IDLE:begin
//           if(tx_en) begin
//              N_state = `DATA;
//              tx_l_s = 1'b1;
//              out_reg = {1'b1,tx_p_in,1'b0};
//              end 
//          end 
//    `DATA:begin
//           tx_l_s = (count < 4'd10) ? 1'b1 : 1'b0;
//               if (count == 4'd10) begin////
//                   N_state = `STOP;
//                   completor = 1'b1;
//               end else begin
//                   N_state = `DATA;
//                   end
//           ////////////
//          out_reg = {1'b1,out_reg[9:1]};
//          tx_s_out = out_reg[0];
//          end 
//    `STOP:begin
//          N_state = `IDLE;
//          completor = 1'b0;
//          end 
//     default: N_state =`IDLE;
//    endcase
 
//end       
//endmodule

*/
