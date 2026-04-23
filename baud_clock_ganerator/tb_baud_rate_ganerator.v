`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.05.2025 15:49:05
// Design Name: 
// Module Name: tb_baud_rate_ganerator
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



module tb_baud_rate_ganerator_;

// Testbench signals
reg g_clock;
reg g_reset;
reg [15:0] divisor;
wire baud_clk;

// Instantiate the DUT (Device Under Test)
baud_rate_ganerator ints_brg (
                             .g_clock(g_clock),
                             .g_reset(g_reset),
                             .divisor(divisor),
                             .baud_clk(baud_clk)
                             );

// Clock Generation (50 MHz)
initial begin
g_clock =1'b0;
forever #10 g_clock = ~g_clock; // Generates a clock with a period of 20ns
end 
// reset 
initial begin 
g_reset  =1'b1;
end 
// Test Sequence
initial begin
// Initialize signals
divisor = 16'd10; // Example divisor value
#50 g_reset = 0;  // Wait 50 ns// Release reset

#200 divisor = 16'd16; // Run for some time// Change divisor value

#300 g_reset = 1; // Run for more time// Apply reset again

#50 g_reset = 0;

#400 $finish;// Run more simulation time// End simulation

end

endmodule
