`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.06.2025 15:35:18
// Design Name: 
// Module Name: tb_UART_tx_new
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
module tb_UART_tx();

reg tx_clock;
reg tx_reset;
reg tx_en;
reg [7:0] tx_p_in;
wire tx_s_out;
wire completer;


wire [1:0] P_state      = inst.P_state;
wire [1:0] N_state      = inst.N_state;
wire [3:0] clk_count    = inst.clk_count;     // counts 0-15 to pace each step
wire [3:0] bit_count    = inst.bit_count;     // for sending 8 bits
wire [7:0] data_reg     = inst.data_reg;

// Instantiate 
UART_tx_new inst (
                .tx_clock(tx_clock),
                .tx_reset(tx_reset),
                .tx_en(tx_en),
                .tx_p_in(tx_p_in),
                .tx_s_out(tx_s_out),
                .completer(completer)
                );

// Clock generation (10ns period)
initial begin
    tx_clock = 0;
    forever #5 tx_clock = ~tx_clock;
end

// Reset sequence
initial begin
    tx_reset = 0;
    tx_en    = 0;
    tx_p_in  = 8'd0;
    #12 tx_reset = 1;
end

// Stimulus
initial begin
    wait(tx_reset);

    // First Transmission
    // Hold tx_en HIGH for 16 tx_clock cycles to enter SHIFT state
    repeat(16) @(posedge tx_clock);
    tx_p_in = 8'b01101100;
    tx_en   = 1;
    @(posedge tx_clock);
    tx_en   = 0;

    // Wait for transmission to complete
    wait(completer == 1'b1);

    // === Second Transmission ===
    repeat(16) @(posedge tx_clock);
    tx_p_in = 8'b00101110;
    tx_en   = 1;
    @(posedge tx_clock);
    tx_en   = 0;

    wait(completer == 1'b1);

    repeat(10) @(posedge tx_clock);
    $finish;
end

endmodule


////Optional waveform dumping
//initial begin
//    $dumpfile("uart_tx_simple.vcd");
//    $dumpvars(0, tb_UART_tx);
//end

//module tb_UART_tx_new();
//                    reg tx_clock;
//                    reg tx_reset;
//                    reg tx_en;
//                    reg [7:0] tx_p_in;
//                    wire tx_s_out;
//                    wire completer;

//UART_tx_new inst(
//                .tx_clock(tx_clock),
//                .tx_reset(tx_reset),
//                .tx_en(tx_en),
//                .tx_p_in(tx_p_in),
//                .tx_s_out(tx_s_out),
//                .completer(completer)
//                );

//wire  [1:0] P_state     =inst.P_state;
//wire [1:0] N_state      =inst.N_state;
//wire  [7:0] data_reg    =inst.data_reg;
//wire  [3:0] bit_count   =inst.bit_count;
//wire  [3:0] clk_count   =inst.clk_count;
////wire  tx_en_d           =inst.tx_en_d;

//// Clock generation: 100MHz
//initial begin
//    tx_clock = 0;
//    forever #5 tx_clock = ~tx_clock;
//end

//// Test sequence
//initial begin
//    tx_reset = 0;
//    tx_en = 0;
//    tx_p_in = 0;
//    #12;
//    tx_reset = 1;

//    // First byte transmission
//    @(posedge tx_clock);
//    tx_p_in = 8'b01101010;
//    tx_en = 1;
//    @(posedge tx_clock);
//    tx_en = 0;

//    wait(completer == 1);
//    @(posedge tx_clock);

//    // Second byte
//    @(posedge tx_clock);
//    tx_p_in = 8'b01101110;
//    tx_en = 1;
//    @(posedge tx_clock);
//    tx_en = 0;

//    wait(completer == 1);
//    @(posedge tx_clock);

//    $stop;
//end

//endmodule
//module tb_UART_tx_nodiv();
//reg tx_clock;
//reg tx_reset;
//reg tx_en;
//reg [7:0] tx_p_in;
//wire tx_s_out;
//wire completer;


///////////////////////////////////////////

//wire  [1:0] P_state= inst.P_state;
//wire [1:0] N_state= inst.N_state;
//wire  [7:0] data_reg = inst.data_reg;
//wire  [3:0] bit_count= inst.bit_count;
//wire  [3:0] clk_count = inst.clk_count;
//wire  tx_start_flag   = inst.tx_start_flag;

///////////////////////////////////////////
//UART_tx_new inst (
//                    .tx_clock(tx_clock),
//                    .tx_reset(tx_reset),
//                    .tx_en(tx_en),
//                    .tx_p_in(tx_p_in),
//                    .tx_s_out(tx_s_out),
//                    .completer(completer)
//                    );

//// Clock generation: 100MHz
//initial begin
//    tx_clock = 0;
//    forever #5 tx_clock = ~tx_clock;
//end

//// Test sequence
//initial begin
//    tx_reset = 0;
//    tx_en = 0;
//    tx_p_in = 0;
//    #12;
//    tx_reset = 1;

//    // First byte transmission
//    @(posedge tx_clock);
//    tx_p_in = 8'b00110110;
//    tx_en = 1;
//    @(posedge tx_clock);
//    tx_en = 0;

//    wait(completer == 1);
//    @(posedge tx_clock);

//    // Second byte
//    @(posedge tx_clock);
//    tx_p_in = 8'b01011000;
//    tx_en = 1;
//    @(posedge tx_clock);
//    tx_en = 0;

//    wait(completer == 1);
//    @(posedge tx_clock);
//    repeat(5) @(posedge tx_clock);
//    $stop;
//end

//endmodule

//module tb_UART_tx_new();

//reg tx_clock;
//reg tx_reset;
//reg tx_en;
//reg [7:0] tx_p_in;

//wire tx_s_out;
//wire completer;

//// Instantiate DUT
//UART_tx_new inst (
//    .tx_clock(tx_clock),
//    .tx_reset(tx_reset),
//    .tx_en(tx_en),
//    .tx_p_in(tx_p_in),
//    .tx_s_out(tx_s_out),
//    .completer(completer)
//);

//// Clock generation: 10ns period
//initial begin
//    tx_clock = 0;
//    forever #5 tx_clock = ~tx_clock;
//end

//// Sample tick event (triggered on clk_count == 15)
//event sample_tick_event;
//always @(posedge tx_clock) begin
//    if (inst.clk_count == 4'd15)
//        -> sample_tick_event;
//end

//// Reset sequence
//initial begin
//    tx_reset = 0;
//    tx_en = 0;
//    tx_p_in = 8'd0;
//    #12 tx_reset = 1;
//end

//// Stimulus logic
//initial begin
//    wait(tx_reset);  // Ensure reset has occurred

//    // First Transmission
//    @(sample_tick_event);       // Align with FSM tick
//    tx_p_in = 8'b00101110;
//    tx_en = 1;

//    @(posedge tx_clock);        // One cycle pulse
//    tx_en = 0;

//    wait(completer == 1'b1);    // Wait for transmit complete

//    // Second Transmission
//    @(sample_tick_event);
//    tx_p_in = 8'b01101000;
//    tx_en = 1;

//    @(posedge tx_clock);
//    tx_en = 0;

//    wait(completer == 1'b1);

//    repeat(10) @(posedge tx_clock);
//    $finish;
//end

//endmodule

    
    //module tb_UART_tx_new();
    //reg tx_clock;
    //reg tx_reset;
    //reg tx_en;
    //reg [7:0] tx_p_in;
    //wire tx_s_out;
    //wire completer;
    
    ////////
    //wire [1:0] P_state      = inst.P_state;
    //wire [1:0] N_state      = inst.N_state;
    //wire [3:0] bit_count    = inst.bit_count;
    //wire  [9:0] shift_reg   = inst.shift_reg;
    //wire  tx_shift_en       = inst.tx_shift_en;
    //wire tx_clock_16        = inst.tx_clock_16;
    //wire [2:0] clk_count    = inst.clk_count; 
    //    // Instantiate the UART TX module
    //UART_tx_new inst (
    //                .tx_clock(tx_clock),
    //                .tx_reset(tx_reset),
    //                .tx_en(tx_en),
    //                .tx_p_in(tx_p_in),
    //                .tx_s_out(tx_s_out),
    //                .completer(completer)
    //                );
    
       
    //initial begin 
    //        tx_clock = 0;
    //        forever #5 tx_clock = ~tx_clock;
    //        end 
    //initial begin
    //tx_reset = 0;
    //#3 tx_reset = 1;
    //end 
    //initial begin 
    //@(posedge tx_clock_16)
    //tx_en    = 0;
    //tx_p_in  = 8'd0;
    //@(posedge tx_clock_16)
    //tx_p_in = 8'b00101110;
    //tx_en   = 1'b1;
    //@(posedge tx_clock_16)
    //tx_en = 1'b0;
    //repeat (10) @(posedge tx_clock_16)
    
    
    //// Transmit another byte
    //@(posedge tx_clock_16)
    //tx_p_in = 8'b01101000;
    //tx_en   = 1;
    //@(posedge tx_clock_16)
    //tx_en   = 0;
    //repeat(10) @(posedge tx_clock_16);
    ////wait (completer == 1);
    ////$display("Second transmission complete!");
    
    //end
    
    //endmodule
//module tb_UART_tx_new();
//reg tx_clock;
//reg tx_reset;
//reg tx_en;
//reg [7:0] tx_p_in;
//wire tx_s_out;
//wire completer;

///////////// wires
//wire [1:0] P_state      = inst.P_state;
//wire [1:0] N_state      = inst.N_state;
//wire [3:0] count        = inst.count;
//wire [7:0] data_reg     = inst.data_reg;
//wire tx_clock_16        = inst.tx_clock_16;
//wire [2:0] clk_div      = inst.clk_div;
//    // Instantiate the UART TX module
//UART_tx_new inst (
//                 .tx_clock(tx_clock),
//                 .tx_reset(tx_reset),
//                 .tx_en(tx_en),
//                 .tx_p_in(tx_p_in),
//                 .tx_s_out(tx_s_out),
//                 .completer(completer)
//                 );


//initial begin 
//    tx_clock = 0;
//    forever #5 tx_clock = ~tx_clock;
//end 

//// Reset pulse
//initial begin
//    tx_reset = 0;
//    tx_en = 0;
//    tx_p_in = 8'd0;
//    #12 tx_reset = 1;
//end 

//// Stimulus
//initial begin
//    wait(tx_reset);// unless reset comes no commands will executes 

//    // First transmission
//    @(posedge inst.tx_clock_16);
//    tx_p_in = 8'b00101110; //  data1
//    tx_en   = 1;
//    @(posedge inst.tx_clock_16);
//    tx_en   = 0;
//     wait (completer == 1);// repeat(1) @(posedge tx_clock_16);// @(posedge tx_clock_16);
   
//    // Second transmission
//    @(posedge inst.tx_clock_16);
//    tx_p_in = 8'b01101000; // data2 
//    tx_en   = 1;
//    @(posedge inst.tx_clock_16);
//    tx_en   = 0;
//    wait (completer == 1);// repeat(1) @(posedge tx_clock_16);// @(posedge tx_clock_16);
    
//    repeat(5) @(posedge tx_clock_16);
//    $finish;
//end

//endmodule
//1. wait(completer == 1); unless this ststement comes true , wait is continued , 
//      codelines after this will not execute unless this comes true 
//2. 1 clock delay can be given by :: @(posedge tx_clock_16);
//3. n clock delay can be given be :: repeat(n) @(posedge tx_clock_16);