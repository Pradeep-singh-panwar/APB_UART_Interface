`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.05.2025 14:33:59
// Design Name: 
// Module Name: APB_UART_REG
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

`timescale 1ns / 1ps

module APB_UART_REG (
    input wire PCLK,         // Clock
    input wire PRESETn,      // Reset
    input wire PSEL,         // Device select
    input wire [11:2] PADDR, // Address
    input wire PENABLE,      // Transfer control
    input wire PWRITE,       // Write control
    input wire [31:0] PWDATA,// Write data
    output reg [7:0] TX_DATA,// TX Data for FIFO connection
    output wire PREADY,      // Device ready
    output wire PSLVERR,     // Device error response
    input wire [7:0] RX_DATA,// RX Data for FIFO connection
    output reg [31:0] PRDATA,// Read data
    input wire tx_full,      // TX FIFO Full
    input wire rx_full,      // RX FIFO Full
    input wire tx_empty,     // TX FIFO Empty
    output reg TXen,        // Transmit enabled
    output reg RXEN,        // Recive enabled 
    output reg [19:0] BAUDDIV,// Baud rate (x16) Tick
    output reg TXINT,       // Transmit Interrupt
    output reg RXINT,       // Receive Interrupt
    output reg TXOVRINT,     // Transmit overrun Interrupt
    output reg RXOVRINT,     // Receive overrun Interrupt
    output wire UARTINT      // Combined interrupt
);

// Internal Registers
reg [3:0] STATE;
reg [6:0] CTRL;
reg [3:0] INTSTATUS;

// APB Interface Assignments
assign PREADY  = PSEL && PENABLE;  
assign PSLVERR = 1'b0;  

// FIFO Status Signals
reg RXOVR ;//rx_full&rx_en;
reg TXOVR ;//tx_full & tx_en;
//wire RXEN  = !rx_empty;
reg TXFULL;// = tx_full;
reg RXFULL;// = rx_full;
//reg TXEN;
//reg RXEN;////////
reg TXINTEN;//////
reg RXINTEN;////////
// **Fixed Interrupt Handling**
always @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
        RXOVR     <= 1'b0;
        TXOVR     <= 1'b0;
        TXFULL    <= 1'b0;
        RXFULL    <= 1'b0;
        TXOVRINT  <= 1'b0;
        RXOVRINT  <= 1'b0;
        TXINT     <= 1'b0;
        RXINT     <= 1'b0;
        CTRL      <= 7'b0;
        INTSTATUS <= 4'b0;
        STATE     <= 4'b0;
        BAUDDIV   <= 20'b0;
        PRDATA    <= 32'b0; 
        RXEN      <= 1'b0;
        TXen      <= 1'b0;
        RXINTEN   <= 1'b0;
        TXINTEN   <= 1'b0;
        TX_DATA   <= 8'b0;  
    end else begin
    RXOVR  <= rx_full & RXEN;   ///
       //RXOVR  <=(STATE[3])?RXOVR <=1'b0: rx_full & RXEN;   ///
    TXOVR  <= tx_full & TXen;   /// TXEN
    TXFULL <= tx_full;          ///
    RXFULL <= rx_full;          ///
  //  TXEN <= TXen;               ///
        if (PSEL && PENABLE) begin
            if (PWRITE) begin
                case (PADDR)
                    10'h000: TX_DATA    <= PWDATA[7:0];  
                    10'h004: begin 
                             STATE      <= PWDATA[3:0];  
                             if (STATE[3]) RXOVR <=1'b0;    //else RXOVR  <= 1'b1;  // new added 
                             if (STATE[2]) TXOVR <=1'b0;    //else TXOVR  <= 1'b1;  // new added 
                             if (STATE[1]) RXFULL <=1'b0;   //else RXFULL <= 1'b1; // new added 
                             if (STATE[0]) TXFULL <=1'b0;   //else TXFULL <= 1'b1;  // new added
                             end 
                    10'h008:begin  
                            CTRL      <= PWDATA[6:0];  
                            if (CTRL[5]) RXOVRINT <=1'b1; else RXOVRINT <= 1'b0;
                            if (CTRL[4]) TXOVRINT <=1'b1; else TXOVRINT <= 1'b0;
                            if (CTRL[3]) RXINTEN  <=1'b1; else RXINTEN  <= 1'b0;
                            if (CTRL[2]) TXINTEN  <=1'b1; else TXINTEN  <= 1'b0;
                            if (CTRL[1]) RXEN     <=1'b1; else RXEN     <= 1'b0;
                            if (CTRL[0]) TXen     <=1'b1; else TXen     <= 1'b0;
                            end 
                    10'h00C: begin 
                             INTSTATUS     <= PWDATA[3:0];  
                               if (INTSTATUS[3]) TXOVRINT <= 1'b0; else TXOVRINT  <= 1'b1; // Clear TX Overrun Interrupt// PWDATA --> INTSTATUS
                               if (INTSTATUS[2]) RXOVRINT <= 1'b0; else RXOVRINT  <= 1'b1;// Clear RX Overrun Interrupt
                               if (INTSTATUS[1]) TXINT    <= 1'b0; else if (TXFULL && CTRL[2]) TXINT  <= 1'b1;  // Clear TX Interrupt
                               if (INTSTATUS[0]) RXINT    <= 1'b0; else if (RXFULL && CTRL[3]) RXINT  <= 1'b1; // Clear RX Interrupt
                             end
                    10'h010: BAUDDIV   <= PWDATA[19:0];  
                endcase
            end else begin
                case (PADDR)
                    10'h000: PRDATA  <= {24'b0, RX_DATA};  
                    10'h004: PRDATA  <= {28'b0, STATE};  
                    10'h008: PRDATA  <= {25'b0, CTRL};  
                    10'h00C: PRDATA  <= {28'b0, INTSTATUS};  
                    10'h010: PRDATA  <= {12'b0, BAUDDIV};  
                endcase
            end
        end
        
                // **Set RXINT & TXINT based on FIFO Status**
             //   TXINT <= (TXFULL && CTRL[2]) ? 1'b1 : TXINT;  // TX Interrupt Enable & TX Buffer Full
             //   RXINT <= (RXFULL && CTRL[3]) ? 1'b1 : RXINT;  // RX Interrupt Enable & RX Buffer Full
        
                // **Set RXOVRINT & TXOVRINT when FIFO Overflows**
               // TXOVRINT <= (STATE[2]) ? 1'b1 : TXOVRINT;
               // RXOVRINT <= (STATE[3]) ? 1'b1 : RXOVRINT;

    end
end

// **Interrupt Handling Logic (Now Error-Free)**
assign UARTINT = TXINT | RXINT | TXOVRINT | RXOVRINT;  

endmodule

/*
// Register to store the sampled APB control signals
reg psel_reg, penable_reg, pwrite_reg;
reg [11:2] paddr_reg;

// Sample APB signals at every clock edge
always @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
        psel_reg    <= 1'b0;
        penable_reg <= 1'b0;
        pwrite_reg  <= 1'b0;
        paddr_reg   <= 10'h000;
        TXOVRINT    <= 1'b0;
        RXOVRINT    <= 1'b0;
        TXINT       <= 1'b0;
        RXINT       <= 1'b0;
    end else begin
        // Capture APB control signals
        psel_reg    <= PSEL;
        penable_reg <= PENABLE;
        pwrite_reg  <= PWRITE;
        paddr_reg   <= PADDR;

        // **Interrupt Clearing Logic (Corrected)**
        if (psel_reg && penable_reg && pwrite_reg && (paddr_reg == 10'h00C)) begin
            if (PWDATA[3]) TXOVRINT <= 1'b0;  // Clear TX Overrun Interrupt
            if (PWDATA[2]) RXOVRINT <= 1'b0;  // Clear RX Overrun Interrupt
            if (PWDATA[1]) TXINT    <= 1'b0;  // Clear TX Interrupt
            if (PWDATA[0]) RXINT    <= 1'b0;  // Clear RX Interrupt
        end
    end
end
*/
/*
`timescale 1ns / 1ps

module APB_UART_REG (
    input wire PCLK,         // Clock
    input wire PRESETn,      // Reset
    input wire PSEL,         // Device select
    input wire [11:2] PADDR, // Address
    input wire PENABLE,      // Transfer control
    input wire PWRITE,       // Write control
    input wire [31:0] PWDATA,// Write data
    output reg [7:0] TX_DATA,// TX Data for FIFO connection
    output wire PREADY,      // Device ready
    output wire PSLVERR,     // Device error response
    input wire [7:0] RX_DATA,// RX Data for FIFO connection
    output reg [31:0] PRDATA,// Read data
    input wire tx_full,      // TX FIFO Full
    input wire rx_full,      // RX FIFO Full
    input wire tx_empty,     // TX FIFO Empty
    output wire TXEN,        // Transmit enabled
    output reg [19:0] BAUDDIV,// Baud rate (x16) Tick
    output reg TXINT,        // Transmit Interrupt
    output reg RXINT,        // Receive Interrupt
    output reg TXOVRINT,     // Transmit Overrun Interrupt
    output reg RXOVRINT,     // Receive Overrun Interrupt
    output wire UARTINT      // Combined Interrupt
);

// Internal Registers
reg [3:0] STATE;
reg [6:0] CTRL;
reg [3:0] INTSTATUS;

// APB Interface Assignments
assign PREADY  = PSEL && PENABLE;  
assign PSLVERR = 1'b0;  

// FIFO Status Signals
wire RXOVR = rx_full;
wire TXOVR = tx_full;
wire RXEN  = !rx_empty;
wire TXFULL = tx_full;
wire RXFULL = rx_full;

// **Interrupt Handling Logic**
always @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
        TXINT    <= 1'b0;
        RXINT    <= 1'b0;
        TXOVRINT <= 1'b0;
        RXOVRINT <= 1'b0;
        CTRL     <= 7'b0;
        INTSTATUS <= 4'b0;
        STATE    <= 4'b0;
        BAUDDIV  <= 20'b0;
    end else begin
        if (PSEL && PENABLE) begin
            if (PWRITE) begin
                case (PADDR)
                    10'h000: TX_DATA   <= PWDATA[7:0];  
                    10'h004: STATE     <= PWDATA[3:0];  
                    10'h008: CTRL      <= PWDATA[6:0];  
                    10'h00C: INTSTATUS <= PWDATA[3:0];  
                    10'h010: BAUDDIV   <= PWDATA[19:0];  
                endcase
            end else begin
                case (PADDR)
                    10'h000: PRDATA  <= {24'b0, RX_DATA};  
                    10'h004: PRDATA  <= {28'b0, STATE};  
                    10'h008: PRDATA  <= {25'b0, CTRL};  
                    10'h00C: PRDATA  <= {28'b0, INTSTATUS};  
                    10'h010: PRDATA  <= {12'b0, BAUDDIV};  
                endcase
            end
        end

        // **Set RXINT & TXINT based on FIFO Status**
        TXINT <= (TXFULL && CTRL[2]) ? 1'b1 : TXINT;  // TX Interrupt Enable & TX Buffer Full
        RXINT <= (RXFULL && CTRL[3]) ? 1'b1 : RXINT;  // RX Interrupt Enable & RX Buffer Full

        // **Set RXOVRINT & TXOVRINT when FIFO Overflows**
        TXOVRINT <= (STATE[2]) ? 1'b1 : TXOVRINT;
        RXOVRINT <= (STATE[3]) ? 1'b1 : RXOVRINT;

        // **Clear TXINT, RXINT, RXOVRINT & TXOVRINT using APB Writes**
        if (PSEL && PENABLE && PWRITE && (PADDR == 10'h00C)) begin
            if (PWDATA[3]) TXOVRINT <= 1'b0;  // Clear TX Overrun Interrupt
            if (PWDATA[2]) RXOVRINT <= 1'b0;  // Clear RX Overrun Interrupt
            if (PWDATA[1]) TXINT    <= 1'b0;  // Clear TX Interrupt
            if (PWDATA[0]) RXINT    <= 1'b0;  // Clear RX Interrupt
        end
    end
end

// **UART Combined Interrupt**
assign UARTINT = TXINT | RXINT | TXOVRINT | RXOVRINT;

endmodule
*/
/*
module APB_UART_REG (
                    input wire PCLK,        // Clock
                    input wire PRESETn,     // Reset
                    input wire PSEL,        // Device select
                    input wire [11:2] PADDR, // Address
                    input wire PENABLE,     // Transfer control
                    input wire PWRITE,      // Write control
                    input wire [31:0] PWDATA, // Write data
                    output reg [7:0] TX_DATA,///////////////////////
                    output wire PREADY,     // Device ready
                    output wire PSLVERR,    // Device error response
                    input wire [7:0] RX_DATA,
                    output reg [31:0] PRDATA, // Read data
                    input wire tx_full,
                    input wire rx_full,
                    input wire tx_empty,
                   // input wire [3:0] ECOREVNUM, // Engineering-change-order revision bits
                   // input wire RXD,         // Serial input
                    //output wire TXD,        // Transmit data output
                    output wire TXen,       // Transmit enabled
                    output reg [19:0] BAUDDIV,   // Baud rate (x16) Tick
                    output wire TXINT,      // Transmit Interrupt
                    output wire RXINT,      // Receive Interrupt
                    output reg TXOVRINT,    // Transmit overrun Interrupt
                    output reg RXOVRINT,    // Receive overrun Interrupt
                    output wire UARTINT     // Combined interrupt
                    );

// Internal registers
reg [31:0] DATA;
reg [3:0] STATE;
reg [6:0] CTRL;
reg [3:0] INTSTATUS;
//reg [19:0] BAUDDIV;
////////////////////////////////////////////////

wire  TXOVRINT_x;    // Transmit overrun Interrupt
wire  RXOVRINT_x;   // Receive overrun Interrupt
reg TXINT_x;
reg RXINT_x;
assign TXOVRINT_x= TXOVRINT   ;
assign RXOVRINT_x= RXOVRINT  ;
assign TXINT     = TXINT_x; 
assign RXINT     = RXINT_x;
/////////////////////////////////////////////////

assign PSLVERR = 1'b0;//cosiderable only when PSEL PENABLE , PREADY are set elsewhere its not .
assign PREADY =1'b1;// it will not be always 1 only after psel and penable are set 1 , for the required wait state can be assigned 
////////////////////////////////////////////////////////
wire high_speed_test_mode_tx;
wire RXEN;
wire RXOVR;
wire TXOVR;
wire RXFULL;
wire TXFULL;
always @(*)begin 
DATA        <= {24'b0,{PWRITE ? TX_DATA : RX_DATA}};//????????????????????
CTRL        <= {high_speed_test_mode_tx,RXOVRINT,TXOVRINT,RXINT,TXINT,RXEN,TXen};// 7 bit 
STATE       <= {RXOVR,TXOVR,RXFULL,TXFULL};
INTSTATUS   <= {RXOVRINT,TXOVRINT,RXINT,TXINT};
end 
/////////////////////////////////////////////////////////

always @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
        DATA        <= 32'b0;
        STATE       <= 4'b0;
        CTRL        <= 7'b0;
        INTSTATUS   <= 4'b0;
        BAUDDIV     <= 20'b0;
        //TXOVRINT_x  <= 1'b0;
        //RXOVRINT_x  <= 1'b0;
    end else begin
        if (PSEL && PENABLE) begin
            if (PWRITE) begin
                case (PADDR)
                    10'h000: TX_DATA   <= PWDATA; // TX Data
                    10'h004: STATE     <= PWDATA[3:0]; // Status
                    10'h008: CTRL      <= PWDATA[6:0]; // Control
                    10'h00C: INTSTATUS <= PWDATA[3:0]; // Interrupt Status
                    10'h010: BAUDDIV   <= PWDATA[19:0]; // Baud Rate Divider
                endcase
            end else begin
                case (PADDR)
                    10'h000: PRDATA  <= RX_DATA; // RX Data
                    10'h004: PRDATA  <= {28'b0, STATE}; // Status
                    10'h008: PRDATA  <= {25'b0, CTRL}; // Control
                    10'h00C: PRDATA  <= {28'b0, INTSTATUS}; // Interrupt Status
                    10'h010: PRDATA  <= {12'b0, BAUDDIV}; // Baud Rate Divider
                endcase
            end
        end

        // Clearing TX & RX Overrun Interrupts when required
        if (INTSTATUS[3]) TXOVRINT  <= 1'b0; // Clear TX Overrun Interrupt
        if (INTSTATUS[2]) RXOVRINT  <= 1'b0; // Clear RX Overrun Interrupt
        if (INTSTATUS[1]) TXINT_x   <= 1'b0; // Clear TX Interrupt // assign TXINT = (INTSTATUS[1]) ? 1'b0:1'b1
        if (INTSTATUS[0]) RXINT_x   <= 1'b0; // Clear RX Interrupt
    
    end
end

// Interrupt Handling Logic
assign TXINT        = CTRL[2] & STATE[0]; // TX Interrupt Enable & TX Buffer Full
assign RXINT        = CTRL[3] & STATE[1]; // RX Interrupt Enable & RX Buffer Full
assign TXOVRINT_x   = CTRL[4] & STATE[2]; // TX Overrun Interrupt Enable
assign RXOVRINT_x   = CTRL[5] & STATE[3]; // RX Overrun Interrupt Enable
assign UARTINT      = TXINT | RXINT | TXOVRINT | RXOVRINT; // Combined Interrupt
////////////////////////////////////
endmodule
*/