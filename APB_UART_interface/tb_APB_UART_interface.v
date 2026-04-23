`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.07.2025 14:24:17
// Design Name: 
// Module Name: tb_APB_UART_interface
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





`timescale 1ns / 1ps

module tb_APB_UART_loopback;

  // Clock & Reset
  reg PCLK = 0;
  reg PRESETn;
  always #5 PCLK = ~PCLK; // 100MHz

  // APB UART interface signals
  reg         RXD = 1'b1;
  wire        TXD;
  reg         PSEL, PENABLE, PWRITE;
  reg  [11:2] PADDR;
  reg  [31:0] PWDATA;
  wire [31:0] PRDATA;
  wire        PREADY, PSLVERR;
  wire        BAUDTICK;
  wire        TXINT, RXINT, TXOVRINT, RXOVRINT, UARTINT;

  // Instantiate DUT
  APB_UART_interface dut (
    .RXD(RXD), .TXD(TXD),
    .PCLK(PCLK), .PRESETn(PRESETn),
    .PSEL(PSEL), .PENABLE(PENABLE), .PWRITE(PWRITE),
    .PADDR(PADDR), .PWDATA(PWDATA), .PRDATA(PRDATA),
    .PREADY(PREADY), .PSLVERR(PSLVERR),
    .BAUDTICK(BAUDTICK), .TXINT(TXINT), .RXINT(RXINT),
    .TXOVRINT(TXOVRINT), .RXOVRINT(RXOVRINT), .UARTINT(UARTINT)
  );

  wire tx_completer = dut.inst_tf.inst_tx.completer;
  wire [1:0] rx_P_state = dut.inst_rf.inst_rx.P_state;
  wire rx_valid = dut.inst_rf.inst_rx.valid;
 
  wire TXen = dut.inst_reg.TXen;
  wire [6:0] CTRL = dut.inst_reg.CTRL;
  wire wr_en_indicator_x = dut.inst_tf.wr_en_indicator_x;
  wire [7:0] previous_value = dut.inst_tf.previous_value;
  wire [1:0] P_state = dut.inst_tf.inst_tx.P_state;
  wire [7:0] data_reg = dut.inst_tf.inst_tx.data_reg;

  // APB Tasks
  task automatic apb_write(input [11:2] addr, input [31:0] data);
    begin
      @(posedge PCLK);
      PSEL = 1; PWRITE = 1; PENABLE = 1;
      PADDR = addr;
      PWDATA = data;
      repeat(2)@(posedge PCLK);
      PSEL = 0; PWRITE = 0; PENABLE = 0;
    end
  endtask

  task automatic apb_read(input [11:2] addr, output [7:0] data_out);
    begin
      @(posedge PCLK);
      PSEL = 1; PWRITE = 0; PENABLE = 1;
      PADDR = addr;
      @(posedge PCLK);
      data_out = PRDATA[7:0];
      //PSEL = 0; PENABLE = 0;
    end
  endtask

  task automatic send_uart_byte(input [7:0] byte);
    integer i;
    begin
      //@(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = 1; // start bit
      for (i = 0; i < 8; i = i + 1)
        @(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = byte[i];
      @(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = 1; // stop bit
    end
  endtask

  // Main Test
  reg [7:0] test_data [0:3];
  reg [7:0] rx_data;
  integer i;

  initial begin
    PRESETn = 0;
    test_data[0] = 8'hA9;
    test_data[1] = 8'h5C;
    test_data[2] = 8'hAB;
    test_data[3] = 8'h7C;
    repeat(5) @(posedge PCLK);
    PRESETn = 1;

    // Baud divisor setup
    apb_write(10'h010, 32'hB6);
    apb_write(10'h008, 32'h3); // TXEN & RXEN
    apb_write(10'h000, {24'b0, 8'd0});  ////// added to check if wr_en_idicator works ////
    // Loopback test
    for (i = 0; i < 4; i = i + 1) begin
      send_uart_byte(test_data[i]);
      wait(rx_valid);
      wait(rx_P_state == 2'b00);
      apb_read(10'h000, rx_data); // Read RX data
      apb_write(10'h000, {24'b0, rx_data}); // Feed back to TX
      //wait(tx_completer);
    end

    repeat(50) @(posedge PCLK);
    //$finish;
  end

  initial begin
    $dumpfile("uart_loopback_tb.vcd");
    $dumpvars(0, tb_APB_UART_loopback);
  end

endmodule




// //  ******* RX   INDIVIDUAL TESTING ::  WORKING   ******    \\

/*
//`timescale 1ns/1ps

//module tb_APB_UART_RX_valid_rxen;

//  // Clock & Reset
//  reg PCLK = 0;
//  reg PRESETn;

//  always #5 PCLK = ~PCLK; // 100MHz

//  // APB UART interface signals
//  reg         RXD = 1'b1;
//  wire        TXD;
//  reg         PSEL, PENABLE, PWRITE;
//  reg  [11:2] PADDR;
//  reg  [31:0] PWDATA;
//  wire [31:0] PRDATA;
//  wire        PREADY, PSLVERR;
//  wire        BAUDTICK;
//  wire        TXINT, RXINT, TXOVRINT, RXOVRINT, UARTINT;

//  // Instantiate DUT
//  APB_UART_interface dut (
//    .RXD      (RXD),
//    .TXD      (TXD),
//    .PCLK     (PCLK),
//    .PRESETn  (PRESETn),
//    .PSEL     (PSEL),
//    .PENABLE  (PENABLE),
//    .PWRITE   (PWRITE),
//    .PADDR    (PADDR),
//    .PWDATA   (PWDATA),
//    .PRDATA   (PRDATA),
//    .PREADY   (PREADY),
//    .PSLVERR  (PSLVERR),
//    .BAUDTICK (BAUDTICK),
//    .TXINT    (TXINT),
//    .RXINT    (RXINT),
//    .TXOVRINT (TXOVRINT),
//    .RXOVRINT (RXOVRINT),
//    .UARTINT  (UARTINT)
//  );
//wire [1:0] rx_P_state = dut.inst_rf.inst_rx.P_state;
//wire [1:0] tx_P_state = dut.inst_tf.inst_tx.P_state;
//  // Tap `valid` signal inside DUT (rx FSM)
//  wire valid = dut.inst_rf.inst_rx.valid;

//  //-------------------------------------------------------------------
//  // APB tasks
//  //-------------------------------------------------------------------
//  task automatic apb_write(input [11:2] addr, input [31:0] data);
//    begin
//      @(posedge PCLK);
//      PSEL = 1; PWRITE = 1; PENABLE = 1;
//      PADDR = addr;
//      PWDATA = data;
//      @(posedge PCLK);
//      PSEL = 0; PWRITE = 0; PENABLE = 0;
//    end
//  endtask

//  task automatic apb_read(input [11:2] addr);
//    begin
//      @(posedge PCLK);
//      PSEL = 1; PWRITE = 0; PENABLE = 1;
//      PADDR = addr;
//      @(posedge PCLK);
//      $display("[%0t ns] RX DATA = 0x%02h", $time, PRDATA[7:0]);
//      PSEL = 0; PENABLE = 0;
//    end
//  endtask

//  //-------------------------------------------------------------------
//  // UART send task (start bit = HIGH as per your FSM)
//  //-------------------------------------------------------------------
//  task automatic send_uart_byte(input [7:0] byte);
//    integer i;
//    begin
//      //@(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = 1'b1;  // start bit (quirk)
//      for (i = 0; i < 8; i = i + 1)
//        @(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = byte[i];
//      @(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = 1'b1;  // stop bit
//    end
//  endtask

//  //-------------------------------------------------------------------
//  // Stimulus
//  //-------------------------------------------------------------------
//  reg [7:0] test_vec [0:4];
//  integer k;

//  initial begin
//    // Reset
//    PRESETn = 0;
//    repeat (3) @(posedge PCLK);
//    PRESETn = 1;

//    // Setup baudrate
//    apb_write(10'h010, 32'h000000B6); // divisor

//    // Enable RX path via CTRL[1]
//    apb_write(10'h008, 32'h00000002); // set RXEN = 1

//    // Prepare data
//    test_vec[0] = 8'h68;
//    test_vec[1] = 8'h2E;
//    test_vec[2] = 8'hA5;
//    test_vec[3] = 8'h3C;
//    test_vec[4] = 8'h55;

//    RXD = 1'b1;  // idle

//    // Send all 5 bytes
//    for (k = 0; k < 5; k = k + 1) begin
//      send_uart_byte(test_vec[k]);   // send byte
//      wait(valid);
//      wait(dut.inst_rf.inst_rx.P_state == 2'b00);                   // wait FSM says byte valid
//      apb_read(10'h000);             // read from RX_DATA
//      apb_write(10'h00C, 32'h1);     // clear RXINT (ack)
//    end

//    repeat (20) @(posedge PCLK);
//    $finish;
//  end

//  //-------------------------------------------------------------------
//  // VCD
//  //-------------------------------------------------------------------
//  initial begin
//    $dumpfile("uart_rx_valid_rxen.vcd");
//    $dumpvars(0, tb_APB_UART_RX_valid_rxen);
//  end

//endmodule
*/


//module tb_APB_UART_interface();
/*
////////////////////////////////////////////////////////////////////////////////////
//module tb_APB_UART_interface();
//                        reg  RXD;//RXD
//                        wire TXD;//c  U_TX_out
//                        //wire TXEN;//c U_tx_en
//                        reg  PCLK;//PCLK
//                        reg  PRESETn;//PRESETn
//                        //////reg bank /////
//                        reg   PSEL;//based on (PSEL & PENABLE== 1) PREAD AND PWRITE operation executes 
//                        reg   PENABLE;
//                        wire  PREADY;//assigned 1 but if waited state needed can be assigned after PSEL AND PENABLE 
//                        wire  PSLVERR;//error detector // detects ony when PSEL, PENABLE, PREADY are high
//                        reg   [11:2] PADDR; // word aligned // apb is word aligned // first 2 bit has no use 
//                        reg   PWRITE;
//                        wire  [31:0] PRDATA;
//                        reg   [31:0] PWDATA;
//                        wire  BAUDTICK;//baud_clk
                        
//                        /////intrupts /////
//                        wire  TXINT;
//                        wire  RXINT;
//                        wire  TXOVRINT;
//                        wire  RXOVRINT;
//                        wire  UARTINT;
                      
                         
 
//APB_UART_interface dut (
//                          .RXD(RXD),
//                          .TXD(TXD),
//                          .PCLK(PCLK),
//                          .PRESETn(PRESETn),
//                          .PSEL(PSEL),
//                          .PADDR(PADDR),
//                          .PENABLE(PENABLE),
//                          .PWRITE(PWRITE),
//                          .PWDATA(PWDATA),
//                          //.TX_DATA(TX_DATA),
//                          .PREADY(PREADY),
//                          .PSLVERR(PSLVERR),
//                          //.RX_DATA(RX_DATA),
//                          .PRDATA(PRDATA),
//                          .BAUDTICK(BAUDTICK),
//                          .TXINT(TXINT),
//                          .RXINT(RXINT),
//                          .TXOVRINT(TXOVRINT),
//                          .RXOVRINT(RXOVRINT),
//                          .UARTINT(UARTINT)
//                      ); 
  
//wire [19:0] baud_div = dut.baud_div;                      
//wire [1:0] rx_P_state = dut.inst_rf.inst_rx.P_state;
//wire [1:0] tx_P_state = dut.inst_tf.inst_tx.P_state;
//wire [6:0] CTRL       = dut.inst_reg.CTRL;
//wire completer        = dut.inst_tf.inst_tx.completer;
//wire tx_en            = dut.inst_tf.TX_en;
//// clock
//initial begin 
//PCLK = 1'b0;
//forever #5 PCLK = ~PCLK;
//end
//// reset
//initial begin 
// PRESETn = 1'b0;// if---> negedge PRESETn // !PRESETn // 0-->1//1-->0
//@(posedge PCLK) PRESETn = 1'b1;// done here 
//end
//// monitor


//// stimulus1 for tx 
//
//for TX
//1.PWRITE =1
//2.PADDR = 10'h010; PWDATA = .....;
//3.PADDR = 10'h008; CRTL[0] = 1'b1;
//4.PADDR = 10'h000; PWDATA = 8'h..
//
//initial begin                ////// PSEL // PENABLE //PADDR//PWRITE//PWDATA//

//repeat(2) @(posedge PCLK) PWRITE =1'b1; //1.
//@(posedge PCLK);
//PADDR = 10'h010; PWDATA = 8'hb6;   PSEL =1'b1;    PENABLE =1'b1; //PWRITE =1'b1;   //2.
//repeat(2)@(posedge PCLK)
//PADDR = 10'h008; PWDATA = 32'h0001;//3.
//@(posedge PCLK)
//PADDR = 10'h000;   PWDATA = 8'h3f;// 4. 
//repeat(2)@(posedge PCLK);
// PWRITE =1'b0; PSEL =1'b0;    PENABLE =1'b0;
// PADDR = 10'h008; PWDATA = 32'h0000;//5. tx en desabled 
// @(posedge dut.inst_tf.inst_tx.completer)
// //PADDR= 10'h010;
// //repeat(6) @(posedge PCLK);
// // PWRITE =1'b0;
// // PADDR= 10'h000;
// //      wait(valid);
// //      wait(dut.inst_rf.inst_rx.P_state == 2'b00); 
 
 
// // 2nd data 
//  @(posedge PCLK)
//   PWRITE =1'b1;
//    @(posedge PCLK)// bauddiv
//    PADDR = 10'h010; PWDATA = 8'hca;  PSEL =1'b1;    PENABLE =1'b1;
//   @(posedge PCLK)
//  PADDR = 10'h008; PWDATA = 32'h0001;
//   @(posedge PCLK);
//     PADDR = 10'h000; PWDATA = 8'haf; 
//  // @(posedge PCLK);  
//   //  PWRITE =1'B0;
// // PADDR = 10'h008; PWRITE =1'b1;  PWDATA = 1'b0;
// @(posedge PCLK);
//  PWRITE =1'b0; PSEL =1'b0;    PENABLE =1'b0;
//  PADDR = 10'h008; PWDATA = 32'h0000;//5. tx en desabled 
//   @(posedge dut.inst_tf.inst_tx.completer)
////  repeat(2) @(posedge PCLK);
////  PWRITE =1'b1;
///////////////////////////////////////////////////
////initial begin
//@(posedge PCLK) PWRITE =1'b1; //1.
//@(posedge PCLK);
//PADDR = 10'h010; PWDATA = 8'hb6;   PSEL =1'b1;    PENABLE =1'b1; //PWRITE =1'b1;   //2.
//@(posedge PCLK)
//PADDR = 10'h008; PWDATA  = 32'h0001;//3.
//@(posedge PCLK)
//PADDR = 10'h000;   PWDATA = 8'h3A;// 4. 
//@(posedge PCLK);
// PWRITE =1'b0; PSEL =1'b0;    PENABLE =1'b0;
// PADDR = 10'h008; PWDATA = 32'h0000;//5. tx en desabled 
// @(posedge dut.inst_tf.inst_tx.completer)


///
//for RX 
//1.PWRITE = 1'b0;
//2.PADDR  =10'h010; PWDATA = ....
//3. PADDR = 10'h000; PWDATA =// RXD ->RXD (RX_FIFO) -> fifo_p_out -> rx_data -> RX_DATA(REG_BANK)
//
//// reciver testing 
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
// RXD = 1'b1; // start bit 

//// give the RXEN high 
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b0;// 8 bit data = 8'b10110110
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b1;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b0;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b0;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b1;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b1;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b0;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b1;
////@(posedge BAUDTICK);
////RXD = 1'b0; // parity bit
////@(posedge BAUDTICK); 
////RXD = 1'b0; // stop bit 

//PWRITE = 1'b0;  PADDR =10'h000;

////////////////////////////////////////////////////////////
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
// RXD = 1'b1; // start bit 

//// give the RXEN high 
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
// RXD = 1'b0;// 8 bit data = 8'b10110110
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b1;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b1;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b1;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b1;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b1;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b0;
//@(posedge dut.inst_rf.inst_rx.rx_clock_16);
//RXD = 1'b1;
////@(posedge BAUDTICK);
////RXD = 1'b0; // parity bit
////@(posedge BAUDTICK); 
////RXD = 1'b0; // stop bit 

//repeat(100) @(posedge PCLK);
////PADDR = 10'h004;
////@(posedge PCLK);
////PADDR = 10'h008;   
////@(posedge PCLK);
////PADDR = 10'h00C;

////repeat(1000) @(posedge PCLK) ;
//end 

//endmodule

*/




//module tb_APB_UART_interface();
/*
//module tb_APB_UART_interface();
//    reg RXD;
//    wire TXD;
//    reg PCLK;
//    reg PRESETn;

//    // APB interface signals
//    reg PSEL;
//    reg PENABLE;
//    wire PREADY;
//    wire PSLVERR;
//    reg [11:2] PADDR;
//    reg PWRITE;
//    wire [31:0] PRDATA;
//    reg [31:0] PWDATA;

//    wire BAUDTICK;
//    wire TXINT, RXINT, TXOVRINT, RXOVRINT, UARTINT;

//    APB_UART_interface dut (
//        .RXD(RXD),
//        .TXD(TXD),
//        .PCLK(PCLK),
//        .PRESETn(PRESETn),
//        .PSEL(PSEL),
//        .PADDR(PADDR),
//        .PENABLE(PENABLE),
//        .PWRITE(PWRITE),
//        .PWDATA(PWDATA),
//        .PREADY(PREADY),
//        .PSLVERR(PSLVERR),
//        .PRDATA(PRDATA),
//        .BAUDTICK(BAUDTICK),
//        .TXINT(TXINT),
//        .RXINT(RXINT),
//        .TXOVRINT(TXOVRINT),
//        .RXOVRINT(RXOVRINT),
//        .UARTINT(UARTINT)
//    );

//    wire [6:0] CTRL = dut.inst_reg.CTRL;
//    wire tx_en = dut.TX_en;  // TX_en wire from top module (connected to APB register)

//    initial begin
//        PCLK = 0;
//        forever #5 PCLK = ~PCLK;
//    end

//    initial begin
//        PRESETn = 0;
//        PSEL = 0;
//        PENABLE = 0;
//        PWRITE = 0;
//        PADDR = 0;
//        PWDATA = 0;
//        RXD = 1;
//        #20;
//        PRESETn = 1;
//    end

//    task automatic apb_write(input [11:2] addr, input [31:0] data);
//        begin
//            @(posedge PCLK);
//            PSEL = 1; PWRITE = 1; PENABLE = 1;
//            PADDR = addr;
//            PWDATA = data;
//            @(posedge PCLK);
//            PSEL = 0; PWRITE = 0; PENABLE = 0;
//        end
//    endtask

//    task automatic apb_read(input [11:2] addr);
//        begin
//            @(posedge PCLK);
//            PSEL = 1; PWRITE = 0; PENABLE = 1;
//            PADDR = addr;
//            @(posedge PCLK);
//            PSEL = 0; PENABLE = 0;
//        end
//    endtask

//    // Stimulus for TXEN debugging
//    initial begin
//        wait(PRESETn);
//        #10;

//        apb_write(10'h010, 32'h000000B6); // Write BAUD divisor

//        // Set CTRL[0] = 1 (TXEN enable)
//        apb_write(10'h008, 32'h00000001);

//        // Observe TXEN
//        repeat (10) @(posedge PCLK);

//        // Clear TXEN
//        apb_write(10'h008, 32'h00000000);

//        repeat (10) @(posedge PCLK);
//       // $finish;
//    end

//    initial begin
//        $dumpfile("uart_txen_debug.vcd");
//        $dumpvars(0, tb_APB_UART_interface);
//    end
//endmodule

*/



// module tb_APB_UART_interface();
/*
module tb_APB_UART_interface();

    // Clock and Reset
    reg PCLK;
    reg PRESETn;

    // APB Signals
    reg PSEL;
    reg [11:2] PADDR;
    reg PENABLE;
    reg PWRITE;
    reg [31:0] PWDATA;
    wire [31:0] PRDATA;
    wire PREADY;
    wire PSLVERR;

    // UART Signals
    reg RXD;
    wire TXD;

    // Outputs from Interface
    wire [7:0] TX_DATA;
    wire [7:0] RX_DATA = 8'd0;  // Dummy, not needed for top-level

    wire TXINT, RXINT, TXOVRINT, RXOVRINT, UARTINT;

    // BAUD clock from generator
    wire BAUDTICK;

    // Instantiate the DUT
    APB_UART_interface dut (
        .RXD(RXD),
        .TXD(TXD),
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL),
        .PADDR(PADDR),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .TX_DATA(TX_DATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR),
        .RX_DATA(RX_DATA),
        .PRDATA(PRDATA),
        .BAUDTICK(BAUDTICK),
        .TXINT(TXINT),
        .RXINT(RXINT),
        .TXOVRINT(TXOVRINT),
        .RXOVRINT(RXOVRINT),
        .UARTINT(UARTINT)
    );

    // Clock generation
    always #5 PCLK = ~PCLK;  // 100 MHz

    // Initial setup
    initial begin
        PCLK = 0;
        PRESETn = 0;
        PSEL = 0;
        PADDR = 10'h000;
        PENABLE = 0;
        PWRITE = 0;
        PWDATA = 32'd0;
        RXD = 1;

        // Reset
        #20;
        PRESETn = 1;

        // Write to BAUDDIV (for ~9600bps @ 100MHz => 5208 for 16x oversample)
        apb_write(10'h010, 32'd5208);

        // Enable TXEN & RXEN
        apb_write(10'h008, 32'b0000001); // Only TXEN = 1 for this test

        // Send a byte: Write 0xA5 to TX FIFO
        apb_write(10'h000, 32'h000000A5);

        // Wait for transmission to complete
        #20000;

        $display("Simulation Complete");
        $stop;
    end

    // APB write task
    task apb_write(input [11:2] addr, input [31:0] data);
    begin
        @(posedge PCLK);
        PADDR = addr;
        PWRITE = 1;
        PWDATA = data;
        PSEL = 1;
        PENABLE = 0;

        @(posedge PCLK);
        PENABLE = 1;

        @(posedge PCLK);
        PSEL = 0;
        PENABLE = 0;
        PWRITE = 0;
    end
    endtask

    // APB read task (optional)
    task apb_read(input [11:2] addr);
    begin
        @(posedge PCLK);
        PADDR = addr;
        PWRITE = 0;
        PSEL = 1;
        PENABLE = 0;

        @(posedge PCLK);
        PENABLE = 1;

        @(posedge PCLK);
        PSEL = 0;
        PENABLE = 0;
    end
    endtask

endmodule

*/
   
 
   
// tb_APB_UART_TX_only  -  TX-path verification for APB UART interface   
/*
//   //=====================================================================
////  tb_APB_UART_TX_only  -  TX-path verification for APB UART interface
////=====================================================================
//`timescale 1ns/1ps

//module tb_APB_UART_TX_only;

//  //-------------------------------------------------------------------
//  // DUT connections
//  //-------------------------------------------------------------------
//  reg         PCLK   = 0;
//  reg         PRESETn;
//  reg         PSEL, PENABLE, PWRITE;
//  reg  [11:2] PADDR;
//  reg  [31:0] PWDATA;
//  wire [31:0] PRDATA;
//  wire        PREADY, PSLVERR;
//  reg         RXD  = 1'b1;           // idle high
//  wire        TXD;
//  wire        BAUDTICK;
//  wire        TXINT, RXINT, TXOVRINT, RXOVRINT, UARTINT;

//  // Instantiate DUT
//  APB_UART_interface dut (
//    .RXD     (RXD),
//    .TXD     (TXD),
//    .PCLK    (PCLK),
//    .PRESETn (PRESETn),
//    .PSEL    (PSEL),
//    .PADDR   (PADDR),
//    .PENABLE (PENABLE),
//    .PWRITE  (PWRITE),
//    .PWDATA  (PWDATA),
//    .PRDATA  (PRDATA),
//    .PREADY  (PREADY),
//    .PSLVERR (PSLVERR),
//    .BAUDTICK(BAUDTICK),
//    .TXINT   (TXINT),
//    .RXINT   (RXINT),
//    .TXOVRINT(TXOVRINT),
//    .RXOVRINT(RXOVRINT),
//    .UARTINT (UARTINT)
//  );

//  //-------------------------------------------------------------------
//  // 1. Clock & reset
//  //-------------------------------------------------------------------
//  always #5 PCLK = ~PCLK;            // 100?MHz system clock

//  initial begin
//    PRESETn = 0;
//    repeat (2) @(posedge PCLK);
//    PRESETn = 1;
//  end

//  //-------------------------------------------------------------------
//  // 2. Simple APB write/read tasks
//  //-------------------------------------------------------------------
//  task automatic apb_write(input [11:2] addr, input [31:0] data);
//    begin
//      @(posedge PCLK);
//      PSEL    = 1;   PWRITE  = 1;   PENABLE = 1;
//      PADDR   = addr;
//      PWDATA  = data;
//      @(posedge PCLK);            // one APB cycle is enough; PREADY is combinational
//      PSEL    = 0;   PWRITE  = 0;   PENABLE = 0;
//    end
//  endtask

//  task automatic apb_read(input [11:2] addr);
//    begin
//      @(posedge PCLK);
//      PSEL    = 1;   PWRITE  = 0;   PENABLE = 1;
//      PADDR   = addr;
//      @(posedge PCLK);
//      $display("[%0t] APB READ 0x%03h = 0x%08h", $time, addr, PRDATA);
//      PSEL    = 0;   PENABLE = 0;
//    end
//  endtask

//  //-------------------------------------------------------------------
//  // 3. Stimulus: transmit two bytes (0x3A, 0xAB)
//  //-------------------------------------------------------------------
//  initial begin
//    // Wait for reset de-assertion
//    @(posedge PRESETn);

//    // -------- Program BAUDDIV ----------
//    apb_write(10'h010, 20'h0_0_0B6);      // divisor = 0xB6  (?115200 at 100?MHz)

//    // -------- Enable TX (CTRL[0]) -------
//    apb_write(10'h008, 32'h0000_0001);    // set CTRL[0]=1 (TXEN)

//    // -------- Byte #1 -------------------
//    apb_write(10'h000, 32'h0000_003A);    // TX data = 0x3A

//    // Optional: wait for TXINT or completer before next byte
//    wait (TXINT);
//    apb_write(10'h00C, 32'h0000_0002);    // clear TXINT by writing to INTSTATUS[1]

//    // -------- Byte #2 -------------------
//    apb_write(10'h000, 32'h0000_00AB);    // TX data = 0xAB
//    wait (TXINT);
//    apb_write(10'h00C, 32'h0000_0002);    // clear again

//    // -------- Disable TX ----------------
//    apb_write(10'h008, 32'h0000_0000);    // CTRL[0]=0

//    // -------- Read back STATE / CTRL ----
//    apb_read(10'h004);
//    apb_read(10'h008);

//    // Finish after some time
//    repeat (2000) @(posedge PCLK);
//    $finish;
//  end

//  //-------------------------------------------------------------------
//  // 4. Waveform dump & live monitor
//  //-------------------------------------------------------------------
//  initial begin
//    $dumpfile("uart_tx_only.vcd");
//    $dumpvars(0, tb_APB_UART_TX_only);
//  end

//  // Live console: show TXD transitions at baud edges
//  always @(posedge BAUDTICK) begin
//    $display("[%0t] TXD=%0b", $time, TXD);
//  end

//endmodule
*/




//module tb_APB_UART_RX_valid_wait;

/*
//`timescale 1ns/1ps

//module tb_APB_UART_RX_valid_wait;

//  // Clock & Reset
//  reg PCLK = 0;
//  reg PRESETn;

//  always #5 PCLK = ~PCLK; // 100MHz

//  // APB UART interface signals
//  reg         RXD = 1'b1;
//  wire        TXD;
//  reg         PSEL, PENABLE, PWRITE;
//  reg  [11:2] PADDR;
//  reg  [31:0] PWDATA;
//  wire [31:0] PRDATA;
//  wire        PREADY, PSLVERR;
//  wire        BAUDTICK;
//  wire        TXINT, RXINT, TXOVRINT, RXOVRINT, UARTINT;

//  // Instantiate DUT
//  APB_UART_interface dut (
//    .RXD      (RXD),
//    .TXD      (TXD),
//    .PCLK     (PCLK),
//    .PRESETn  (PRESETn),
//    .PSEL     (PSEL),
//    .PENABLE  (PENABLE),
//    .PWRITE   (PWRITE),
//    .PADDR    (PADDR),
//    .PWDATA   (PWDATA),
//    .PRDATA   (PRDATA),
//    .PREADY   (PREADY),
//    .PSLVERR  (PSLVERR),
//    .BAUDTICK (BAUDTICK),
//    .TXINT    (TXINT),
//    .RXINT    (RXINT),
//    .TXOVRINT (TXOVRINT),
//    .RXOVRINT (RXOVRINT),
//    .UARTINT  (UARTINT)
//  );
//wire [1:0] rx_P_state = dut.inst_rf.inst_rx.P_state;
//wire [1:0] tx_P_state = dut.inst_tf.inst_tx.P_state;
//  // Tap `valid` signal inside DUT (rx FSM)
//  wire valid = dut.inst_rf.inst_rx.valid;

//  //-------------------------------------------------------------------
//  // APB tasks
//  //-------------------------------------------------------------------
//  task automatic apb_write(input [11:2] addr, input [31:0] data);
//    begin
//      @(posedge PCLK);
//      PSEL = 1; PWRITE = 1; PENABLE = 1;
//      PADDR = addr;
//      PWDATA = data;
//      @(posedge PCLK);
//      PSEL = 0; PWRITE = 0; PENABLE = 0;
//    end
//  endtask

//  task automatic apb_read(input [11:2] addr);
//    begin
//      @(posedge PCLK);
//      PSEL = 1; PWRITE = 0; PENABLE = 1;
//      PADDR = addr;
//      @(posedge PCLK);
//      $display("[%0t ns] RX DATA = 0x%02h", $time, PRDATA[7:0]);
//      PSEL = 0; PENABLE = 0;
//    end
//  endtask

//  //-------------------------------------------------------------------
//  // UART transmit task (start HIGH per your FSM quirk)
//  //-------------------------------------------------------------------
//  task automatic send_uart_byte(input [7:0] byte);
//    integer i;
//    begin
//      @(posedge BAUDTICK) RXD = 1'b1;  // start bit (quirky HIGH)
//      for (i = 0; i < 8; i = i + 1)
//        @(posedge BAUDTICK) RXD = byte[i];
//      @(posedge BAUDTICK) RXD = 1'b1;  // stop bit
//    end
//  endtask

//  //-------------------------------------------------------------------
//  // Initialization and RX stimulus with wait(valid)
//  //-------------------------------------------------------------------
//  reg [7:0] test_vec [0:4];
//  integer k;

//  initial begin
//    // Reset
//    PRESETn = 0;
//    repeat (3) @(posedge PCLK);
//    PRESETn = 1;

//    // Set baud rate divisor
//    apb_write(10'h010, 32'h000000B6); // matches your setup

//    // Test data
//    test_vec[0] = 8'h68;
//    test_vec[1] = 8'h2E;
//    test_vec[2] = 8'hA5;
//    test_vec[3] = 8'h3C;
//    test_vec[4] = 8'h55;

//    RXD = 1'b1;  // UART idle state

//    for (k = 0; k < 5; k = k + 1) begin
//      send_uart_byte(test_vec[k]);     // drive byte
//      wait(valid);                     // wait for FSM to signal complete reception
//      apb_read(10'h000);               // read RX data
//      apb_write(10'h00C, 32'h1);       // clear RXINT
//    end

//    repeat (50) @(posedge PCLK);
//    $finish;
//  end

//  //-------------------------------------------------------------------
//  // VCD
//  //-------------------------------------------------------------------
//  initial begin
//    $dumpfile("uart_rx_valid_wait.vcd");
//    $dumpvars(0, tb_APB_UART_RX_valid_wait);
//  end

//endmodule
*/



//module tb_APB_UART_TX;
/*
//`timescale 1ns/1ps

//module tb_APB_UART_TX;

//  // Clock & Reset
//  reg PCLK = 0;
//  reg PRESETn;
//  always #5 PCLK = ~PCLK; // 100MHz

//  // APB UART interface
//  wire        RXD; // Not used in TX test
//  wire        TXD;
//  reg         PSEL, PENABLE, PWRITE;
//  reg  [11:2] PADDR;
//  reg  [31:0] PWDATA;
//  wire [31:0] PRDATA;
//  wire        PREADY, PSLVERR;
//  wire        BAUDTICK;
//  wire        TXINT, RXINT, TXOVRINT, RXOVRINT, UARTINT;

//  // Instantiate DUT
//  APB_UART_interface dut (
//    .RXD      (1'b1), // idle input
//    .TXD      (TXD),
//    .PCLK     (PCLK),
//    .PRESETn  (PRESETn),
//    .PSEL     (PSEL),
//    .PENABLE  (PENABLE),
//    .PWRITE   (PWRITE),
//    .PADDR    (PADDR),
//    .PWDATA   (PWDATA),
//    .TX_DATA  (),      // driven from regbank
//    .PREADY   (PREADY),
//    .PSLVERR  (PSLVERR),
//    .RX_DATA  (8'd0),
//    .PRDATA   (PRDATA),
//    .BAUDTICK (BAUDTICK),
//    .TXINT    (TXINT),
//    .RXINT    (RXINT),
//    .TXOVRINT (TXOVRINT),
//    .RXOVRINT (RXOVRINT),
//    .UARTINT  (UARTINT)
//  );
//wire [1:0] tx_P_state = dut.inst_tf.inst_tx.P_state;
//  // APB helper tasks
//  task automatic apb_write(input [11:2] addr, input [31:0] data);
//    begin
//      @(posedge PCLK);
//      PSEL = 1; PWRITE = 1; PENABLE = 1;
//      PADDR = addr; PWDATA = data;
//      @(posedge PCLK);
//      PSEL = 0; PWRITE = 0; PENABLE = 0;
//    end
//  endtask

//  // Stimulus
//  reg [7:0] test_data [0:4];
//  integer i;

//  initial begin
//    // Reset
//    PRESETn = 0;
//    PSEL = 0; PWRITE = 0; PENABLE = 0;
//    repeat (3) @(posedge PCLK);
//    PRESETn = 1;

//    // Set baud rate
//    apb_write(10'h010, 32'h000000B6); // divisor

//    // Enable TX path
//    apb_write(10'h008, 32'h00000001); // set TXEN = 1

//    // Prepare test data
//    test_data[0] = 8'h68; // ASCII 'h'
//    test_data[1] = 8'h2E;
//    test_data[2] = 8'hA5;
//    test_data[3] = 8'h3C;
//    test_data[4] = 8'h55;

//    // Send each byte
//    for (i = 0; i < 5; i = i + 1) begin
//      apb_write(10'h000, {24'd0, test_data[i]});
//     // wait (TXINT);                  // Wait for interrupt
//      wait(dut.inst_tf.inst_tx.completer);
//      //apb_write(10'h00C, 32'h2);     // Clear TXINT
//      //repeat (10) @(posedge PCLK);
//    end

//    repeat (50) @(posedge PCLK);
//    $finish;
//  end

//  // VCD dump
//  initial begin
//    $dumpfile("uart_tx_tb.vcd");
//    $dumpvars(0, tb_APB_UART_TX);
//  end

//endmodule

*/



//module tb_APB_UART_RX_TX;
/*

//`timescale 1ns/1ps

//module tb_APB_UART_RX_TX;

//  // Clock & Reset
//  reg PCLK = 0;
//  reg PRESETn;

//  always #5 PCLK = ~PCLK; // 100MHz clock

//  // APB UART interface signals
//  wire TXD;
//  reg  RXD = 1'b1;   // Loopback input
//  reg  PSEL, PENABLE, PWRITE;
//  reg  [11:2] PADDR;
//  reg  [31:0] PWDATA;
//  wire [31:0] PRDATA;
//  wire PREADY, PSLVERR, BAUDTICK;
//  wire TXINT, RXINT, TXOVRINT, RXOVRINT, UARTINT;

//  // Instantiate DUT
//  APB_UART_interface dut (
//    .RXD(RXD),
//    .TXD(TXD),
//    .PCLK(PCLK),
//    .PRESETn(PRESETn),
//    .PSEL(PSEL),
//    .PENABLE(PENABLE),
//    .PWRITE(PWRITE),
//    .PADDR(PADDR),
//    .PWDATA(PWDATA),
//    .PRDATA(PRDATA),
//    .PREADY(PREADY),
//    .PSLVERR(PSLVERR),
//    .BAUDTICK(BAUDTICK),
//    .TXINT(TXINT),
//    .RXINT(RXINT),
//    .TXOVRINT(TXOVRINT),
//    .RXOVRINT(RXOVRINT),
//    .UARTINT(UARTINT)
//  );

//  // Tap control logic
//  wire valid     = dut.inst_rf.inst_rx.valid;
//  wire [1:0] rx_state = dut.inst_rf.inst_rx.P_state;
//  wire [1:0] tx_state = dut.inst_tf.inst_tx.P_state;
//  wire completer = dut.inst_tf.inst_tx.completer;
//  wire TX_en     = dut.inst_tf.TX_en;

//  //-------------------------------------------------------------------
//  // APB tasks
//  //-------------------------------------------------------------------
//  task automatic apb_write(input [11:2] addr, input [31:0] data);
//    begin
//      @(posedge PCLK);
//      PSEL = 1; PWRITE = 1; PENABLE = 1;
//      PADDR = addr; PWDATA = data;
//      @(posedge PCLK);
//      PSEL = 0; PWRITE = 0; PENABLE = 0;
//    end
//  endtask

//  task automatic apb_read(input [11:2] addr);
//    begin
//      @(posedge PCLK);
//      PSEL = 1; PWRITE = 0; PENABLE = 1;
//      PADDR = addr;
//      @(posedge PCLK);
//      $display("[%0t ns] RX DATA = 0x%02h", $time, PRDATA[7:0]);
//      PSEL = 0; PENABLE = 0;
//    end
//  endtask

//  //-------------------------------------------------------------------
//  // Stimulus
//  //-------------------------------------------------------------------
//  reg [7:0] test_vec[0:2];
//  integer i;

//  initial begin
//    // Reset
//    PRESETn = 0;
//    repeat (3) @(posedge PCLK);
//    PRESETn = 1;

//    RXD = 1'b1;

//    // Setup divisor
//    apb_write(10'h010, 32'h000000B6); // Baud divisor
//    apb_write(10'h008, 32'h00000003); // Enable RX and TX

//    // Test data
//    test_vec[0] = 8'hA5;
//    test_vec[1] = 8'h3C;
//    test_vec[2] = 8'h5A;

//    for (i = 0; i < 3; i = i + 1) begin
//      // TX: write byte to UART
//      apb_write(10'h000, {24'h000000, test_vec[i]});

//      // Wait for TX to complete
//      wait(completer);
//      @(posedge PCLK);

//      // Simulate loopback (TXD to RXD)
//      repeat (2) @(posedge PCLK);
//      loop_uart_byte(test_vec[i]);

//      // Wait until RX finishes
//      wait(valid);
//      wait(rx_state == 2'b00); // IDLE

//      apb_read(10'h000);        // read received byte
//      apb_write(10'h00C, 32'h1); // clear RXINT
//    end

//    repeat(20) @(posedge PCLK);
//    $finish;
//  end

//  //-------------------------------------------------------------------
//  // Loop TXD output back to RXD (UART echo logic)
//  //-------------------------------------------------------------------
//  task automatic loop_uart_byte(input [7:0] byte);
//    integer j;
//    begin
//      @(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = 1'b1; // Start bit (quirky high start)
//      for (j = 0; j < 8; j = j + 1)
//        @(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = byte[j];
//      @(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = 1'b1; // Stop bit
//    end
//  endtask

//  //-------------------------------------------------------------------
//  // VCD
//  //-------------------------------------------------------------------
//  initial begin
//    $dumpfile("uart_rx_tx_combined.vcd");
//    $dumpvars(0, tb_APB_UART_RX_TX);
//  end

//endmodule

*/






// module tb_APB_UART_RX_TX_combined;       
/*
//`timescale 1ns / 1ps

//module tb_APB_UART_RX_TX_combined;

//  // Clock & Reset
//  reg PCLK = 0;
//  reg PRESETn;

//  always #5 PCLK = ~PCLK; // 100MHz

//  // APB UART interface signals
//  reg         RXD = 1'b1;
//  wire        TXD;
//  reg         PSEL, PENABLE, PWRITE;
//  reg  [11:2] PADDR;
//  reg  [31:0] PWDATA;
//  wire [31:0] PRDATA;
//  wire        PREADY, PSLVERR;
//  wire        BAUDTICK;
//  wire        TXINT, RXINT, TXOVRINT, RXOVRINT, UARTINT;

//  // Instantiate DUT
//  APB_UART_interface dut (
//    .RXD      (RXD),
//    .TXD      (TXD),
//    .PCLK     (PCLK),
//    .PRESETn  (PRESETn),
//    .PSEL     (PSEL),
//    .PENABLE  (PENABLE),
//    .PWRITE   (PWRITE),
//    .PADDR    (PADDR),
//    .PWDATA   (PWDATA),
//    .PRDATA   (PRDATA),
//    .PREADY   (PREADY),
//    .PSLVERR  (PSLVERR),
//    .BAUDTICK (BAUDTICK),
//    .TXINT    (TXINT),
//    .RXINT    (RXINT),
//    .TXOVRINT (TXOVRINT),
//    .RXOVRINT (RXOVRINT),
//    .UARTINT  (UARTINT)
//  );

//  // Internal signals for monitoring
//  wire tx_completer = dut.inst_tf.inst_tx.completer;
//  wire [1:0] rx_P_state = dut.inst_rf.inst_rx.P_state;
//  wire rx_valid = dut.inst_rf.inst_rx.valid;

//  // APB tasks
//  task automatic apb_write(input [11:2] addr, input [7:0] data);
//    begin
//      @(posedge PCLK);
//      PSEL = 1; PWRITE = 1; PENABLE = 1;
//      //repeat(3) @(posedge PCLK);
//      PADDR = addr;
//      PWDATA = data;
//      @(posedge PCLK);
//     // PSEL = 0; PWRITE = 0; PENABLE = 0;
//    end
//  endtask

//  task automatic apb_read(input [11:2] addr);
//    begin
//      @(posedge PCLK);
//      PSEL = 1; PWRITE = 0; PENABLE = 1;
//      PADDR = addr;
//      @(posedge PCLK);
//      $display("[%0t ns] RX DATA = 0x%02h", $time, PRDATA[7:0]);
//      PSEL = 0; PENABLE = 0;
//    end
//  endtask

//  // UART send bit-by-bit for RX path
//  task automatic send_uart_byte(input [7:0] byte);
//    integer i;
//    begin
//      //@(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = 1'b0; // start bit
//      for (i = 0; i < 8; i = i + 1)
//        @(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = byte[i];
//      @(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = 1'b1; // stop bit
//    end
//  endtask

//  // Test sequence
//  reg [7:0] rx_vec [0:2];
//  reg [7:0] tx_vec [0:2];
//  integer j,k;

//  initial begin
//    // Reset
//    PRESETn = 0;
    
//     rx_vec[0] = 8'h00;
//     rx_vec[1] = 8'h00;
//     rx_vec[2] = 8'h00;
     
//      tx_vec[0] = 8'h00;
//      tx_vec[1] = 8'h00;
//      tx_vec[2] = 8'h00;
      
//    repeat (3) @(posedge PCLK);
//    PRESETn = 1;
//    apb_write(10'h000, 8'hfa); 
//    // Init
//    RXD = 1;
//    PSEL = 0; PENABLE = 0; PWRITE = 0;

//    // Setup baud divisor
//    apb_write(10'h010, 32'h000000B6); // divisor
    

//    // Enable RXEN & TXEN
    
//    apb_write(10'h008, 32'h0003); // CTRL[1]=RXEN, CTRL[0]=TXEN
//    repeat (3) @(posedge PCLK);

//    // RX Testing
//    rx_vec[0] = 8'h5A;
//    rx_vec[1] = 8'hC3;
//    rx_vec[2] = 8'hAC;
//    for (j = 0; j < 3; j=j+1) begin
//      send_uart_byte(rx_vec[j]);
//      wait(rx_valid);
//      wait(rx_P_state == 2'b00);
//      apb_read(10'h000);
     
//      apb_write(10'h00C, 32'h1); // clear RXINT
//    end

//    // TX Testing
//     // wait(tx_completer); 
//    tx_vec[0] = 8'hA5;
//    tx_vec[1] = 8'h3C;
//    tx_vec[2] = 8'hCA;
////     wait(tx_completer); 
//    for (k = 0; k < 3; k= k+1) begin
//      apb_write(10'h000, {24'h0, tx_vec[k]});
//      wait(tx_completer); 
//     // apb_write(10'h008, 32'h1); 
//      //apb_write(10'h00C, 32'h2); // clear TXINT
//    end

//    repeat (10) @(posedge PCLK);
//    //$finish;
//  end

//  initial begin
//    $dumpfile("uart_combined_tb.vcd");
//    $dumpvars(0, tb_APB_UART_RX_TX_combined);
//  end

//endmodule

*/






//module tb_APB_UART_loopback;

/*

`timescale 1ns / 1ps

module tb_APB_UART_loopback;

  // Clock & Reset
  reg PCLK = 0;
  reg PRESETn;

  always #5 PCLK = ~PCLK; // 100 MHz

  // APB UART interface signals
  reg         RXD = 1'b1;
  wire        TXD;
  reg         PSEL, PENABLE, PWRITE;
  reg  [11:2] PADDR;
  reg  [31:0] PWDATA;
  wire [31:0] PRDATA;
  wire        PREADY, PSLVERR;
  wire        BAUDTICK;
  wire        TXINT, RXINT, TXOVRINT, RXOVRINT, UARTINT;

  // Instantiate DUT
  APB_UART_interface dut (
                            .RXD(RXD), 
                            .TXD(TXD), 
                            .PCLK(PCLK),
                            .PRESETn(PRESETn),
                            .PSEL(PSEL), 
                            .PENABLE(PENABLE), 
                            .PWRITE(PWRITE),
                            .PADDR(PADDR), 
                            .PWDATA(PWDATA), 
                            .PRDATA(PRDATA),
                            .PREADY(PREADY), 
                            .PSLVERR(PSLVERR), 
                            .BAUDTICK(BAUDTICK),
                            .TXINT(TXINT), 
                            .RXINT(RXINT), 
                            .TXOVRINT(TXOVRINT),
                            .RXOVRINT(RXOVRINT), 
                            .UARTINT(UARTINT)
                          );

  // Signals for monitoring internal state
  wire rx_valid = dut.inst_rf.inst_rx.valid;
  wire [1:0] rx_state = dut.inst_rf.inst_rx.P_state;
  wire tx_done = dut.inst_tf.inst_tx.completer;

  // APB tasks
  task automatic apb_write(input [11:2] addr, input [31:0] data);
    begin
      @(posedge PCLK);
      PSEL = 1; PWRITE = 1; PENABLE = 1;
      PADDR = addr;
      PWDATA = data;
      @(posedge PCLK);
      PSEL = 0; PWRITE = 0; PENABLE = 0;
    end
  endtask

  task automatic apb_read(input [11:2] addr, output [7:0] rdata);
    begin
      @(posedge PCLK);
      PSEL = 1; PWRITE = 0; PENABLE = 1;
      PADDR = addr;
      @(posedge PCLK);
      rdata = PRDATA[7:0];
      PSEL = 0; PENABLE = 0;
    end
  endtask

  // UART serial sender
  task automatic send_uart_byte(input [7:0] byte);
    integer i;
    begin
      //@(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = 0; // Start bit
      for (i = 0; i < 8; i = i + 1)
        @(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = byte[i];
      @(posedge dut.inst_rf.inst_rx.rx_clock_16) RXD = 1; // Stop bit
    end
  endtask

  // Main test sequence
  reg [7:0] test_data [0:1];
  reg [7:0] received;
  integer i;

  initial begin
    PRESETn = 0;
    PSEL = 0; PENABLE = 0; PWRITE = 0; RXD = 1;
    repeat (5) @(posedge PCLK);
    PRESETn = 1;

    // Set baud divisor
    apb_write(10'h010, 32'hB6); // 0xB6 = 182

    // Enable RX and TX
    apb_write(10'h008, 32'h03); // CTRL[1]=RXEN, CTRL[0]=TXEN

    // Prepare input test data
    test_data[0] = 8'hA9;
    test_data[1] = 8'h5C;

    for (i = 0; i < 2; i = i + 1) begin
      send_uart_byte(test_data[i]);

      // Wait for RX done
      wait(rx_valid); 
      wait(rx_state == 2'b00);

      // Read from RX FIFO and display
      apb_read(10'h000, received);
      $display("[%0t ns] RX complete: 0x%02h", $time, received);

      // Write that data to TX FIFO
      apb_write(10'h000, {24'h0, received});

      // Wait for TX to complete
      wait(tx_done);
      $display("[%0t ns] TX done for: 0x%02h", $time, received);

      apb_write(10'h00C, 32'h3); // Clear both RXINT and TXINT
    end

    repeat (50) @(posedge PCLK);
   // $finish;
  end

  initial begin
    $dumpfile("uart_loopback.vcd");
    $dumpvars(0, tb_APB_UART_loopback);
  end

endmodule
*/






