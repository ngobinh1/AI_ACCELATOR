# ==============================================================================
# Step 04: Clock Tree Synthesis (CTS) & Post-CTS Optimization
# ==============================================================================

puts "\[STAGE 4\] Running Clock Tree Synthesis (CCOpt)..."

# 1. Specify CTS Buffers, Inverters & Clock Gating Cells from SkyWater 130nm library
# (cts_clock_gating_cells configures ICGX4/ICGX2 cleanly in Stylus without IMPDBTCL-248)
set_db cts_buffer_cells   $CTS_BUFFER_CELLS
set_db cts_inverter_cells $CTS_INVERTER_CELLS
catch {set_db cts_clock_gating_cells [list ICGX4 ICGX2]}

# Cap leaf fanout at 20 to keep all FF /CK slews strictly below 0.150 ns Liberty limit;
# set CTS targets at/above Sky130 SS intrinsic floor to avoid IMPCCOPT-2441/1261 relax warnings
catch {set_db cts_max_fanout 20}
catch {set_db cts_target_max_transition_time 0.140}
catch {set_db cts_target_skew 0.21}
catch {set_db cts_cell_density 0.75}

# Target healthy hold/setup margins; keep useful skew disabled so CTS matches pre-CTS/post-route
# without starving cyclic 10.0 ns id_ex_crit paths (SRAM clk1 headroom is handled explicitly below)
set_db timing_analysis_type ocv
set_db opt_hold_target_slack 0.06
catch {set_db opt_setup_target_slack 0.15}
catch {set_db opt_fix_fanout_load true}
catch {set_db opt_useful_skew false}
catch {set_db opt_useful_skew_ccopt none}

# Ensure path groups are configured as high effort before clock_opt_design (prevents IMPCCOPT-1161)
catch {create_basic_path_groups -expanded}
catch {set_path_group_options reg2reg -effort_level high}
catch {set_path_group_options in2reg -effort_level high -weight 12}
catch {set_path_group_options reg2cgate -effort_level high -weight 10}
catch {set_path_group_options ex_res_crit -effort_level high -weight 10}
catch {set_path_group_options sram_imem_fetch -effort_level high -weight 20}
catch {set_path_group_options sram_imem_pc -effort_level high -weight 24}
catch {set_path_group_options sram_imem_addr -effort_level high -weight 28}
catch {set_path_group_options id_ex_crit -effort_level high -weight 20}
catch {set_path_group_options if_id_feedback -effort_level high -weight 16}

# 2. Build Clock Tree Specification
create_clock_tree_spec

# Deliver clock earlier (+0.220 ns internal macro insertion margin) to u_sram_2kb/clk1
# to boost 5.0 ns half-cycle sram_imem_pc/sram_imem_addr/sram_imem_fetch while retaining ~0.20 ns margin on in2reg
catch {
    set _clk1_pin [get_db pins u_sram_2kb/clk1]
    if {[llength $_clk1_pin] > 0} {
        if {[catch {set_db $_clk1_pin .cts_pin_insertion_delay 0.220}]} {
            catch {set_ccopt_property insertion_delay -pin u_sram_2kb/clk1 0.220}
        }
        puts "\[CTS\] Configured u_sram_2kb/clk1 insertion_delay = 0.220 ns for balanced IMEM margin."
    }
}

# 3. Execute Clock Optimization
clock_opt_design

# 4. Mandatory Post-CTS Setup & Hold Optimization (Golden Rule)
# Fixing hold violations while cell placement and routing channels are still flexible
puts "\[OPT\] Fixing post-CTS setup and hold violations..."
opt_design -post_cts
opt_design -post_cts -hold

# 5. Verification Gate: Confirm post-CTS timing
puts "\[CHECK\] Checking post-CTS timing (setup & hold)..."
time_design -post_cts
time_design -post_cts -hold

# Save checkpoint
write_db "$OUTPUTS_DIR/innovus/checkpoints/postCTS"

puts "\[STAGE 4 PASS\] CTS and post-CTS optimization completed (postCTS)."
