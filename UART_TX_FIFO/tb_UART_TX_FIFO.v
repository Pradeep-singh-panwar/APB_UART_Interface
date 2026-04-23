`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.06.2025 15:31:57
// Design Name: 
// Module Name: tb_UART_TX_FIFO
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


module tb_UART_TX_FIFO();

    // Testbench signals
    reg clock_x;
    reg clock;
    reg reset;
    reg TX_en;
   // reg wr_en_indicator;
    reg [7:0] fifo_p_in;
    wire TXD;
    wire tx_fifo_full;
    wire tx_fifo_empty;

    // Internal signals for monitoring
       wire completer_wire          =uut.completer_wire;
      // wire tx_fifo_empty           =uut.tx_fifo_empty;
       //wire tx_fifo_full            =uut.tx_fifo_full;
       wire tx_fifo_rd_en           =uut.tx_fifo_rd_en;
       wire [7:0] tx_fifo_data_out  =uut.tx_fifo_data_out;
       wire tx_s_out                =uut.inst_tx.tx_s_out;
       wire [7:0] din               =uut.inst_TX_FIFO.din;
       wire [1:0] P_state           =uut.inst_tx.P_state;
//       wire count_4                 =uut.count_4;
//       wire clock4                  =uut.clock4;
////       wire [7:0] mem [7:0] =uut.inst_TX_FIFO.mem;
       wire [3:0] rd_ptr            =uut.inst_TX_FIFO.rd_ptr;
       wire [3:0] wr_ptr            =uut.inst_TX_FIFO.wr_ptr;
       wire [7:0] data_reg          =uut.inst_tx.data_reg;
       wire [7:0] tx_p_in           =uut.inst_tx.tx_p_in;
       wire wr_en_indicator_x       =uut.wr_en_indicator_x;
       wire [2:0] count             =uut.count;    
//       wire [7:0] tx_p_in   =uut.inst_tx.data_reg;
//       wire [3:0] clk_count =uut.inst_tx.clk_count;     // counts 0-15 to pace each step
//       wire [3:0] bit_count =uut.inst_tx.clk_count;
       //wire wr_en_indicator =uut.wr_en_indicator;
       //wire wr_indicator    =uut.inst_tx.wr_indicator;
      
    // Instantiate UART_TOP module
    UART_TX_FIFO uut (
                     .clock_x(clock_x),
                     .clock(clock),
                     .reset(reset),
                     .TX_en(TX_en),
                    // .wr_en_indicator(wr_en_indicator),
                     .fifo_p_in(fifo_p_in),
                     .TXD(TXD),
                     .tx_fifo_full(tx_fifo_full),
                     .tx_fifo_empty(tx_fifo_empty)
                     );

    // Clock generation (10ns period)
    always #5 clock = ~clock;
    always #20 clock_x = ~clock_x;
    // Test sequence
    initial begin
        // Initialize signals
        clock = 0;
        clock_x = 0;
        reset = 0;
        TX_en = 0;
        fifo_p_in = 8'b00000000;
        // Apply reset
         repeat(2) @(posedge clock_x) reset = 1;
            @(posedge clock) 
            TX_en = 1;  // enabled and didsabled  for initial data to get captured and displayed 
            @(posedge clock)
            TX_en = 0;
        // Load first data into FIFO
       // First test data
            wait (uut.completer_wire == 1'b1); 
            wait (uut.inst_tx.P_state == `IDLE)// 2'b00) 
            fifo_p_in = 8'b00101110;// wr_en_indicator = 1'b1;
           // #20 
             TX_en = 1; 
             wait(uut.inst_tx.clk_count == 4'd1)
            TX_en = 0; //wr_en_indicator = 1'b0;
        wait (uut.completer_wire == 1'b1);  // Wait for completer to be detected before sending next byte
        
//2nd
         wait (uut.inst_tx.P_state == `IDLE)// 2'b00) 
        fifo_p_in = 8'b00100100; 
            TX_en = 1;// wr_en_indicator = 1'b1;
          //  #20 
           wait(uut.inst_tx.clk_count == 4'd1)
            TX_en = 0; //wr_en_indicator = 1'b0;
        wait (uut.completer_wire == 1'b1);  // Wait for completer to be detected before sending next byte

//3rd
         wait (uut.inst_tx.P_state == `IDLE)// 2'b00) 
        fifo_p_in = 8'b01100100; 
            TX_en = 1;// wr_en_indicator = 1'b1;
            //#20
             wait(uut.inst_tx.clk_count == 4'd1) 
            TX_en = 0; //wr_en_indicator = 1'b0;
        wait (uut.completer_wire == 1'b1);  // Wait for completer to be detected before sending next byte

//4
       wait (uut.inst_tx.P_state == `IDLE)// 2'b00) 
        fifo_p_in = 8'b00000110; 
            TX_en = 1; //wr_en_indicator = 1'b1;
            //#20
             wait(uut.inst_tx.clk_count == 4'd1) 
            TX_en = 0; //wr_en_indicator = 1'b0;
        wait (uut.completer_wire == 1'b1);  // Wait for completer to be detected before sending next byte

       
         
//        // Load second data into FIFO only after completion
// 2nd data
        wait (uut.inst_tx.P_state == `IDLE);
        fifo_p_in = 8'b11001100;
            TX_en = 1;// wr_en_indicator = 1'b1;
            //#20 
             wait(uut.inst_tx.clk_count == 4'd1)
            TX_en = 0;// wr_en_indicator = 1'b0;  
        wait (uut.completer_wire == 1'b1);

        // Allow time for transmission completion
        
// 3rd data        
        wait (uut.inst_tx.P_state == `IDLE);
         fifo_p_in = 8'b10011000;
               TX_en = 1;// wr_en_indicator = 1'b1;
               //#20
                wait(uut.inst_tx.clk_count == 4'd1) 
               TX_en = 0;// wr_en_indicator = 1'b0;
        wait (uut.completer_wire == 1'b1);
               // Allow time for transmission completion
              
//4
                wait (uut.inst_tx.P_state == `IDLE);
                 TX_en = 1'b1;  //wr_en_indicator = 1'b1;
                // #20 
                 wait(uut.inst_tx.clk_count == 4'd1)
                 TX_en = 0;  //wr_en_indicator = 1'b0;
                wait (uut.completer_wire == 1'b1);



//       // #20 TX_en = 1;
//         wait (uut.inst_tx.P_state == `IDLE);
//                TX_en = 1'b1;wr_en_indicator = 1'b1;
//                #20 
//                TX_en = 0;wr_en_indicator = 1'b0;
//         wait (uut.completer_wire == 1'b1);
              
       
       
        
//#20 TX_en = 0;// added
        //$stop; // End simulation
    end

endmodule