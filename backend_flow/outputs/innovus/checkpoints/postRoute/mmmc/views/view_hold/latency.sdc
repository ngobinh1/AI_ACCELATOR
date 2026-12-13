set_clock_latency -source -early -min -rise  -0.484353 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -early -min -fall  -0.459034 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -early -max -rise  -0.484353 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -early -max -fall  -0.459034 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -late -min -rise  -0.484353 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -late -min -fall  -0.459034 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -late -max -rise  -0.484353 [get_ports {i_clk}] -clock VCLK 
set_clock_latency -source -late -max -fall  -0.459034 [get_ports {i_clk}] -clock VCLK 
