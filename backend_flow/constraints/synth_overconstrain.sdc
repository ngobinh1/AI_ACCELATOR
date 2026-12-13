# ==============================================================================
# Temporary Synthesis Over-Constraint (+1.20 ns Setup Margin -> 1.40 ns)
# Loaded during Genus synthesis (05_synthesis.tcl) to provide realistic post-CTS/
# post-route wire RC, skew, and SI crosstalk headroom on wireload-less Sky130 9T.
# Restored to golden signoff uncertainty (0.20 ns) in 06_write_outputs.tcl.
# ==============================================================================

set_clock_uncertainty -setup 1.40 [get_clocks VCLK]

# Temporarily over-constrain APB handshake inputs (+0.85 ns) during Genus synthesis so
# i_apb_pready and i_apb_pslverr are restructured to the late-arriving leaf of register_file ICG enables
# without risking half-cycle in2reg regressions. Restored to 2.0 ns by functional.sdc in 06_write_outputs.tcl.
catch {set_input_delay -clock VCLK -max 2.85 [get_ports {i_apb_pready i_apb_pslverr}]}
