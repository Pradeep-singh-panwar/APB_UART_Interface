`timescale 1ns / 1ps
module tb_UART_RX_FIFO();

    // Testbench signals
    reg clock_x;
    reg clock;
    reg reset;
    //reg RX_en;
    reg RXD;
    wire [7:0] fifo_p_out;
    wire rx_fifo_empty;
    wire rx_fifo_full;

    // Internal signals for monitoring
    reg detect;
    wire valid_wire              = uut.valid_wire;
  //  wire rx_fifo_empty           = uut.rx_fifo_empty;
  //  wire rx_fifo_full            = uut.rx_fifo_full;
    wire rx_fifo_rd_en           = uut.rx_fifo_rd_en;
    wire rx_fifo_wr_en           = uut.rx_fifo_wr_en;
    wire [7:0] rx_out_fifo_in    = uut.rx_out_fifo_in;
    wire [7:0] din               = uut.inst_RX_FIFO.din;
    wire [1:0] P_state           = uut.inst_rx.P_state;
    wire [3:0] rd_ptr            = uut.inst_RX_FIFO.rd_ptr;
    wire [3:0] wr_ptr            = uut.inst_RX_FIFO.wr_ptr;
    wire rx_clock_16             = uut.inst_rx.rx_clock_16;
    wire [7:0] out_reg           = uut.inst_rx.out_reg;
    wire [3:0] count             = uut.inst_rx.count;

    // Instantiate UART_RX_FIFO module
    UART_RX_FIFO uut (
                     .clock_x(clock_x),
                     .clock(clock),
                     .reset(reset),
                     //.RX_en(RX_en),
                     .RXD(RXD),
                     .fifo_p_out(fifo_p_out),
                     .rx_fifo_full(rx_fifo_full),
                     .rx_fifo_empty(rx_fifo_empty)
                     );

    // Clock generation (clock = 10ns period, clock_x = 40ns period)
    initial begin 
      clock   = 1'b0;
      forever #5  clock   = ~clock;
      
    end
initial begin 
          
          clock_x = 1'b0;
           forever #20 clock_x = ~clock_x;
        end

    
   

    // Reset logic
    initial begin
      reset = 1'b0;
      RXD   = 1'b1; // idle     
      #40 reset = 1'b1;
    end
/// stimulus 
    initial begin
    // enable then next clock edges will be taking  data's input bits 
   
   wait(uut.inst_rx.P_state == 2'b00)//     `IDLE = 2'b00
   // RX_en = 1'b1;// enable bit 
    @(posedge clock_x)
    RXD = 1'b1;// start bit 
    // data = 8'b01101000// 
    wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b0; //RX_en = 1'b0;
    wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b1;
    wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b1;
    wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b0;//
    wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b1;
    wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b0;
    wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b0;
    wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1)  
    RXD = 1'b0;
    wait(uut.inst_rx.rx_clock_16 == 1'b0) 
    
    //////////////
    // 2nd data 
    wait(uut.valid_wire == 1'b1)
//    @(posedge clock_x)
//    RXD = 1'b0;
    wait(uut.inst_rx.P_state == 2'b00)
    wait(uut.inst_rx.rx_clock_16 == 1'b1) 
       RXD = 1'b1;// RX_en = 1'b1;// start bit 
    detect = 1'b1;
  
//    wait(uut.inst_rx.P_state == 2'b10)
//    //repeat(2)@(posedge clock_x)
//        RX_en = 1'b0;// start bit 
//        detect = 1'b0;
    ///////// 8 bit data  = 8'b 00101110
    wait(uut.inst_rx.rx_clock_16 == 1'b0)
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b0;//RX_en = 1'b0;
     wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b0;
     wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b1;
     wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b0;
     wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b1;
     wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b1;
     wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b1;
     wait(uut.inst_rx.rx_clock_16 == 1'b0) 
   wait(uut.inst_rx.rx_clock_16 == 1'b1) 
    RXD = 1'b0;
     
      repeat (2)wait(uut.inst_rx.P_state == 2'b00)//     `IDLE = 2'b00
       $finish;
    end 
    
    
endmodule
 


/*
`timescale 1ns / 1ps

module tb_UART_RX_FIFO;

    // Testbench signals
    reg clock_x;
    reg clock;
    reg reset;
    reg RX_en;
    reg RXD;
    wire [7:0] fifo_p_out;

    // Instantiate DUT
    UART_RX_FIFO uut (
        .clock_x(clock_x),
        .clock(clock),
        .reset(reset),
        .RX_en(RX_en),
        .RXD(RXD),
        .fifo_p_out(fifo_p_out)
    );

    // Clock generation
    initial begin
        clock = 0; forever #5  clock = ~clock;   // Fast clock (10ns)
    end
    initial begin
        clock_x = 0; forever #20 clock_x = ~clock_x; // Slow UART clock (40ns)
    end

    // Reset
    initial begin
        RX_en = 0;
        RXD = 1;
        reset = 0;
        #40 reset = 1;
    end

    // Task to send a correct UART byte (start + 8 data + stop)
    task send_uart_byte(input [7:0] data);
        integer i;
        begin
            @(posedge clock_x); RX_en = 1;
            @(posedge clock_x); RX_en = 0; RXD = 0; // Start bit
            for (i = 0; i < 8; i = i + 1) begin
                @(posedge clock_x); RXD = data[i];
            end
            @(posedge clock_x); RXD = 1; // Stop bit
        end
    endtask

    // Task to send an invalid frame (missing stop bit)
    task send_bad_frame();
        integer i;
        begin
            @(posedge clock_x); RX_en = 1;
            @(posedge clock_x); RX_en = 0; RXD = 0; // Start bit
            for (i = 0; i < 5; i = i + 1) begin
                @(posedge clock_x); RXD = $random; // Only 5 bits, invalid
            end
            @(posedge clock_x); RXD = 1; // Stop bit late
        end
    endtask

    // Detect pulse width of valid
    reg valid_prev;
    integer valid_cycle_count;
    always @(posedge clock_x) begin
        valid_prev <= uut.valid_wire;
        if (uut.valid_wire && !valid_prev)
            valid_cycle_count = 1;
        else if (uut.valid_wire)
            valid_cycle_count = valid_cycle_count+1;
    end

    // Stimulus
    initial begin
        wait(reset == 1);
        #100;

        $display("\n--- Sending valid byte: 0x68 ---");
        send_uart_byte(8'h68);
        wait(uut.valid_wire == 1);
        #100;
        if (fifo_p_out !== 8'h68)
            $display("? FAIL: Expected 0x68, got %h", fifo_p_out);
        else
            $display("? PASS: Received byte 0x68 correctly");

        if (valid_cycle_count != 1)
            $display("? FAIL: 'valid' should be high for 1 cycle, but was %0d cycles", valid_cycle_count);
        else
            $display("? PASS: 'valid' pulse is 1 cycle");

        // Reset counter
        valid_cycle_count = 0;

        $display("\n--- Sending second valid byte: 0x2E ---");
        send_uart_byte(8'h2E);
        wait(uut.valid_wire == 1);
        #100;
        if (fifo_p_out !== 8'h2E)
            $display("? FAIL: Expected 0x2E, got %h", fifo_p_out);
        else
            $display("? PASS: Received byte 0x2E correctly");

        $display("\n--- Sending malformed frame ---");
        send_bad_frame();
        #500;
        if (uut.valid_wire)
            $display("? FAIL: 'valid' should not go high for bad frame");
        else
            $display("? PASS: 'valid' stayed low for malformed frame");

        #100;
        $display("\n? TEST COMPLETE");
        $finish;
    end

    // Optional: waveform dump
    initial begin
        $dumpfile("uart_rx_fifo.vcd");
        $dumpvars(0, tb_UART_RX_FIFO);
    end

endmodule

*/
//////////////////////////////////////////////////////////////////////////////////
//module tb_UART_RX_FIFO();

//    // Testbench signals
//    reg clock_x;
//    reg clock;
//    reg reset;
//    reg RXD;
//    reg [7:0] fifo_p_out;

//    // Internal signals for monitoring
//       wire valid_wire              =uut.valid_wire;
//       wire rx_fifo_empty           =uut.rx_fifo_empty;
//       wire rx_fifo_full            =uut.rx_fifo_full;
//       wire rx_fifo_rd_en           =uut.rx_fifo_rd_en;
//       wire rx_fifo_wr_en           =uut.rx_fifo_wr_en;
//       wire [7:0] rx_out_fifo_in    =uut.rx_out_fifo_in;
//       wire [7:0] din               =uut.inst_RX_FIFO.din;
//       wire [1:0] P_state           =uut.inst_rx.P_state;
       
       
//       wire [3:0] rd_ptr    =uut.inst_RX_FIFO.rd_ptr;
//       wire [3:0] wr_ptr    =uut.inst_RX_FIFO.wr_ptr;

//    // Instantiate UART_TOP module
//    UART_RX_FIFO uut (
//                     .clock_x(clock_x),
//                     .clock(clock),
//                     .reset(reset),
//                     .RXD(RXD),
//                     .fifo_p_out(fifo_p_out)
//                     );

//    // Clock generation (10ns period)
//    initial begin 
//    #0 clock = 1'b0; clock_x =1'b0;reset = 1'b0;
    
//    forever #5 clock = ~clock;
//    forever #20 clock_x = ~clock_x; //(10ns period)
    
//     repeat(2) @(posedge clock_x) reset = 1'b1;
//    end 

    
//    initial begin
//    @(posedge clock)
//    RXD = 1'b1;// enable bit 
//    //@(posedge clock)
//    //RXD = 1'b1;// start bit 
//    // data = 8'b01101000// 
//    @(posedge clock) 
//    RXD = 1'b0;
//    @(posedge clock) 
//    RXD = 1'b1;
//    @(posedge clock) 
//    RXD = 1'b1;
//    @(posedge clock) 
//    RXD = 1'b0;
//    @(posedge clock) 
//    RXD = 1'b1;
//    @(posedge clock) 
//    RXD = 1'b0;
//    @(posedge clock) 
//    RXD = 1'b0;
//    @(posedge clock) 
//    RXD = 1'b0;
    
//    //////////////
//    // 2nd data 
//    repeat (20) @(posedge clock)
//    RXD = 1'b0;
//    @(posedge clock)
//    RXD = 1'b1;// start bit 
//    ///////// 8 bit data  = 8'b 00101110
//    @(posedge clock)
//    RXD = 1'b0;
//    @(posedge clock)
//    RXD = 1'b0;
//    @(posedge clock)
//    RXD = 1'b1;
//    @(posedge clock)
//    RXD = 1'b0;
//    @(posedge clock)
//    RXD = 1'b1;
//    @(posedge clock)
//    RXD = 1'b1;
//    @(posedge clock)
//    RXD = 1'b1;
//    @(posedge clock)
//    RXD = 1'b0;

//end 
//endmodule


//////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////







//    // UART Byte Send Task
//    task send_uart_byte(input [7:0] data);
//      integer i;
//      begin
//        RXD = 1'b0; // Start bit (valid)
//        repeat(16) @(posedge clock_x);
//        for (i = 0; i < 8; i = i + 1) begin
//          RXD = data[i];
//          repeat(16) @(posedge clock_x);
//        end
//        RXD = 1'b1; // Stop bit
//        repeat(16) @(posedge clock_x);
//        repeat(16) @(posedge clock_x); // Idle
//      end
//    endtask

//    // Test stimulus
//    initial begin
//      @(negedge reset);
//      repeat(5) @(posedge clock_x);

//      // Send 2 bytes with correct start bits
//      send_uart_byte(8'b01101000); // 'h'
//      send_uart_byte(8'b00101110); // '.'

//      #1000;
//      $finish;
//    end

//endmodule










//        // Load first data into FIFO
//       // First test data
////            wait (uut.valid_wire == 1'b1); 
////            wait (uut.inst_rx.P_state == `IDLE)// 2'b00) 
////            fifo_p_in = 8'b00101110;// wr_en_indicator = 1'b1;
//           // #20 
//             TX_en = 1; 
//             wait(uut.inst_tx.clk_count == 4'd1)
//            TX_en = 0; //wr_en_indicator = 1'b0;
//        wait (uut.completer_wire == 1'b1);  // Wait for completer to be detected before sending next byte
        
////2nd
//         wait (uut.inst_tx.P_state == `IDLE)// 2'b00) 
//        fifo_p_in = 8'b00100100; 
//            TX_en = 1;// wr_en_indicator = 1'b1;
//          //  #20 
//           wait(uut.inst_tx.clk_count == 4'd1)
//            TX_en = 0; //wr_en_indicator = 1'b0;
//        wait (uut.completer_wire == 1'b1);  // Wait for completer to be detected before sending next byte

////3rd
//         wait (uut.inst_tx.P_state == `IDLE)// 2'b00) 
//        fifo_p_in = 8'b01100100; 
//            TX_en = 1;// wr_en_indicator = 1'b1;
//            //#20
//             wait(uut.inst_tx.clk_count == 4'd1) 
//            TX_en = 0; //wr_en_indicator = 1'b0;
//        wait (uut.completer_wire == 1'b1);  // Wait for completer to be detected before sending next byte

////4
//       wait (uut.inst_tx.P_state == `IDLE)// 2'b00) 
//        fifo_p_in = 8'b00000110; 
//            TX_en = 1; //wr_en_indicator = 1'b1;
//            //#20
//             wait(uut.inst_tx.clk_count == 4'd1) 
//            TX_en = 0; //wr_en_indicator = 1'b0;
//        wait (uut.completer_wire == 1'b1);  // Wait for completer to be detected before sending next byte

       
         
////        // Load second data into FIFO only after completion
//// 2nd data
//        wait (uut.inst_tx.P_state == `IDLE);
//        fifo_p_in = 8'b11001100;
//            TX_en = 1;// wr_en_indicator = 1'b1;
//            //#20 
//             wait(uut.inst_tx.clk_count == 4'd1)
//            TX_en = 0;// wr_en_indicator = 1'b0;  
//        wait (uut.completer_wire == 1'b1);

//        // Allow time for transmission completion
        
//// 3rd data        
//        wait (uut.inst_tx.P_state == `IDLE);
//         fifo_p_in = 8'b10011000;
//               TX_en = 1;// wr_en_indicator = 1'b1;
//               //#20
//                wait(uut.inst_tx.clk_count == 4'd1) 
//               TX_en = 0;// wr_en_indicator = 1'b0;
//        wait (uut.completer_wire == 1'b1);
//               // Allow time for transmission completion
              
////4
//                wait (uut.inst_tx.P_state == `IDLE);
//                 TX_en = 1'b1;  //wr_en_indicator = 1'b1;
//                // #20 
//                 wait(uut.inst_tx.clk_count == 4'd1)
//                 TX_en = 0;  //wr_en_indicator = 1'b0;
//                wait (uut.completer_wire == 1'b1);
  