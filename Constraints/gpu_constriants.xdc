# Arty Rev. C - 100 MHz Clock

set_property PACKAGE_PIN E3 [get_ports clk_in1_0]
set_property IOSTANDARD LVCMOS33 [get_ports clk_in1_0]
create_clock -add -name sys_clk_pin -period 10.000 [get_ports clk_in1_0]
