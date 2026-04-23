#========================================
# IO STANDARD (BOARD DEPENDENT)
#========================================

# Clock
set_property IOSTANDARD LVCMOS33 [get_ports clk_in1]

# APB Inputs
set_property IOSTANDARD LVCMOS33 [get_ports {PSEL PENABLE PWRITE}]
set_property IOSTANDARD LVCMOS33 [get_ports {PADDR[*] PWDATA[*]}]

# APB Outputs
set_property IOSTANDARD LVCMOS33 [get_ports {PRDATA[*]}]

# UART Signals
set_property IOSTANDARD LVCMOS33 [get_ports RXD]
set_property IOSTANDARD LVCMOS33 [get_ports TXD]

# Interrupts
set_property IOSTANDARD LVCMOS33 [get_ports {TXINT RXINT UARTINT}]

# Reset
set_property IOSTANDARD LVCMOS33 [get_ports PRESETn]


#========================================
# DRIVE STRENGTH (OUTPUTS ONLY)
#========================================

set_property DRIVE 8 [get_ports {TXD}]
set_property DRIVE 8 [get_ports {PRDATA[*]}]
set_property DRIVE 8 [get_ports {TXINT RXINT UARTINT}]


#========================================
# SLEW RATE (OUTPUTS ONLY)
#========================================

set_property SLEW SLOW [get_ports {TXD}]
set_property SLEW SLOW [get_ports {PRDATA[*]}]
set_property SLEW SLOW [get_ports {TXINT RXINT UARTINT}]


#========================================
# PULL TYPE (FOR INPUT STABILITY)
#========================================

# RXD idle = HIGH ? pull-up
set_property PULLUP TRUE [get_ports RXD]

# Reset usually active low ? keep stable HIGH
set_property PULLUP TRUE [get_ports PRESETn]

# Optional (if APB inputs may float)
# set_property PULLDOWN TRUE [get_ports {PSEL PENABLE PWRITE}]
#constraints writing  
## set a period and then use to to set any value so just by changing period value 
## and we can test the design based on period by incresing valuse and checking for timing failure 

set period_val 5

set unc_setup [expr $period_val *.15]
set unc_hold [expr $period_val *0.07]

set in_max [expr $period_val *0.3] 
set in_min [expr $period_val *0.1] 

set out_max [expr $period_val *0.3] 
set out_min [expr $period_val *0.1] 

##creating clock 
    #create_clock -name clk_in1 -period  $period_val  [get_ports clk_in1]
    create_clock -name clk_in1 -period  $period_val  [get_ports clk_in1]
   # create_generated_clock -name PCLK -source [get_ports clk_in1] [get_pins clk_wiz_0/clk_out1]
## genrated clock
 ##   create_generated_clock -name BAUDTICK -source [get_ports clk_in1] -divide_by 16 [get_pins inst_brg/baud_clk]
#     create_generated_clock -name BAUDTICK -source [get_ports clk_in1] -divide_by 16 [get_pins inst_brg/BAUDTICK_OBUF]
 
#  create_generated_clock -name BAUDTICK \
#     -source [get_ports PCLK] \
#     -divide_by 16 \
#     [get_pins inst_brg/baud_clk_reg/Q]
##clk_in1
##uncertainty modeling 
 ## uncertainity models clock jitter + skew + margin
#	 set_clock_uncertainty -setup $unc_setup [get_clocks clk_in1]  
	  ## 15% OF CLOCK PERIOD >> 1.75
#	 set_clock_uncertainty -hold $unc_hold [get_clocks clk_in1]     
	 # 7% OF CLOCK PERIOD >> 0.75
	

#clk_in1
	#ex. 
	#== create_clcok_period 5 [get_port CLK]
	#== set_uncertainty -setup 0.75 

## transition -rise /-fall >>> not supported in XDC 

## typically small values // based on (library or tech node)
## assumed 0.1 here,
##	 set_clock_transition -rise 0.1 [get_clocks clk_in1]
##	 set_clock_transition -fall 0.1 [get_clocks clk_in1]
## alternative 
 ##    set_clock_transition -max 0.1 [get_clocks clk_in1]
    

## input and output delays 
    #set_input_delay -max 1.5 -clock CLK [get_ports INPUT1]
    #set_output_delay -max 2 - clock CLK [get_ports OUTPUT1]
    # @
    #set_input_delay -max 1.0 [get_ports "PRESETn"] -clock [get_clock "clk_in1"]
    #set_output_delay -max 1.0 [get_ports "count"] -clock [get_clock "clk_in1"]
    
   ## set_input_delay -max period_val*20/100 -clock [get_clock "clk_in1"] [get_ports RXD]
    ## its not synch to clk_in1 >> timing not valid >> set it as false path 
    ## set false_path -from [get_port RXD]
   ## asynchronous input 
 ##   set_false_path -from [get_ports RXD] >> below line is:  more precise then killing path
#  set_false_path -from [get_ports RXD] #-to [get_pins <first_sync_flop>/D] 
#set_false_path -from [get_ports RXD] 
#-to [get_pins inst_rf/inst_RX_FIFO/rd_ptr_flop_sync_wire_reg[0]/D]    
  
   ## set_input_delay -max period_val*20/100 -clock [get_clock "clk_in1"] [get_ports PSEL]
    ## input_delays
   
    set_input_delay -max $in_max -clock [get_clocks clk_in1] [get_ports {PSEL PENABLE PWRITE PADDR[*] PWDATA[*]}]
    set_input_delay -min $in_min -clock [get_clocks clk_in1] [get_ports {PSEL PENABLE PWRITE PADDR[*] PWDATA[*]}]
    
    ## output_delays 
    set_output_delay -max $out_max -clock [get_clocks clk_in1] [get_ports {PRDATA[*] TXINT RXINT UARTINT}]
    set_output_delay -min $out_min -clock [get_clocks clk_in1] [get_ports {PRDATA[*] TXINT RXINT UARTINT}] 
    ## 10% OF CLOCK PERIOD 
    
    set_output_delay -max $out_max -clock [get_clocks BAUDTICK] [get_ports TXD ]
