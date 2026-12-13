set_clock_latency -source -early -min -rise  -1.20224 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -early -min -fall  -1.11184 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -early -max -rise  -1.20224 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -early -max -fall  -1.11184 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -late -min -rise  -1.20224 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -late -min -fall  -1.11184 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -late -max -rise  -1.20224 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -late -max -fall  -1.11184 [get_ports {i_clk}] -clock VCLK 
