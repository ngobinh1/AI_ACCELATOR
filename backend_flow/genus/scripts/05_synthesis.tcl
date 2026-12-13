# ==============================================================================
# Step 05: 3-Stage Logic Synthesis (Generic -> Mapping -> High-Effort Opt)
# ==============================================================================

puts "\[STAGE 5\] Running 3-Stage Logic Synthesis..."

# Configure synthesis effort & TNS optimization controls (Stylus CUI)
set_db syn_generic_effort $GENUS_EFFORT_GENERIC
set_db syn_map_effort     $GENUS_EFFORT_MAP
set_db syn_opt_effort     $GENUS_EFFORT_OPT
catch {set_db tns_opto true}

# Helper: append two SDC collections without [expr] (expr coerces 0x... handles to decimal -> TUI-61)
proc _genus_add_col {base extra} {
    if {[llength $extra] == 0} { return $base }
    if {$base eq ""} { return $extra }
    return [add_to_collection $base $extra]
}

# Helper: merge multiple get_cells patterns into a single valid SDC collection (avoids TUI-61 from concat)
proc _genus_merge_cells {patterns} {
    set col ""
    foreach pat $patterns {
        set col [_genus_add_col $col [get_cells -quiet -hier $pat]]
    }
    return $col
}

proc _apply_critical_path_groups {} {
    set _sram_clk1 [get_pins -quiet u_sram_2kb/clk1]
    set _if_pc_regs [_genus_merge_cells [list \
        "u_stage_if/r_pc_reg*" \
        "*u_stage_if_r_pc_reg*" \
    ]]
    if {[llength $_sram_clk1] > 0 && [llength $_if_pc_regs] > 0} {
        group_path -name sram_imem_pc -from $_sram_clk1 -to $_if_pc_regs -weight 16
    }
    set _sram_imem_in [_genus_add_col [get_pins -quiet u_sram_2kb/addr1*] [get_pins -quiet u_sram_2kb/csb1]]
    if {[llength $_sram_clk1] > 0 && [llength $_sram_imem_in] > 0} {
        group_path -name sram_imem_addr -from $_sram_clk1 -to $_sram_imem_in -weight 16
    }
    set _if_regs   [_genus_merge_cells [list \
        "u_stage_if/r_fetch_addr_reg*" \
        "*u_stage_if_r_fetch_addr_reg*" \
        "u_stage_if/r_fifo_data_reg*" \
        "*u_stage_if_r_fifo_data_reg*" \
        "u_stage_if/r_fifo_valid_reg*" \
        "*u_stage_if_r_fifo_valid_reg*" \
        "u_stage_if/r_in_flight_reg*" \
        "*u_stage_if_r_in_flight_reg*" \
        "u_pipe_reg_if_id/*_reg*" \
        "u_pipe_reg_if_id_*_reg*" \
    ]]
    if {[llength $_sram_clk1] > 0 && [llength $_if_regs] > 0} {
        group_path -name sram_imem_fetch -from $_sram_clk1 -to $_if_regs -weight 14
    }

    set _if_id_regs  [_genus_merge_cells [list "u_pipe_reg_if_id/*_reg*" "u_pipe_reg_if_id_*_reg*"]]
    set _ex_mem_regs [_genus_merge_cells [list "u_pipe_reg_ex_mem/*_reg*" "u_pipe_reg_ex_mem_*_reg*"]]
    set _mult_regs   [get_cells -quiet -hier *u_multiplier*r_*_reg*]
    set _redir_regs  [_genus_merge_cells [list \
        "u_stage_if/r_redirect_target_reg*" \
        "*r_redirect_target_reg*" \
    ]]

    if {[llength $_if_id_regs] > 0 && [llength $_ex_mem_regs] > 0} {
        group_path -name id_ex_crit -from $_if_id_regs -to $_ex_mem_regs -weight 16
    }
    if {[llength $_if_id_regs] > 0 && [llength $_mult_regs] > 0} {
        group_path -name id_ex_mult -from $_if_id_regs -to $_mult_regs -weight 8
    }

    set _fb_src [_genus_add_col $_if_id_regs $_ex_mem_regs]
    set _fb_dst [_genus_add_col $_if_id_regs $_redir_regs]
    if {[llength $_fb_src] > 0 && [llength $_fb_dst] > 0} {
        group_path -name if_id_feedback -from $_fb_src -to $_fb_dst -weight 16
    }

    set _ex_res [get_cells -quiet -hier *o_ex_result_reg*]
    if {[llength $_ex_mem_regs] > 0 && [llength $_ex_res] > 0} {
        group_path -name ex_res_crit -from $_ex_mem_regs -to $_ex_res -weight 10
    }

    # Prioritize half-cycle i_apb_pready/i_apb_pslverr -> register_file ICG/E cone
    set _apb_ctrl_in [get_ports -quiet {i_apb_pready i_apb_pslverr}]
    if {[llength $_apb_ctrl_in] > 0} {
        group_path -name apb_in2cgate -from $_apb_ctrl_in -weight 14
    }
}

# Temporary synthesis over-constraint (+1.20 ns setup margin -> 1.40 ns uncertainty)
# Forces deeper restructuring of 5.0 ns IMEM fetch & 62-level ID/EX + multiplier paths
# Signoff 0.20 ns uncertainty is restored in 06_write_outputs.tcl before reporting/SDC export
if {[file exists "$SDC_DIR/synth_overconstrain.sdc"]} {
    read_sdc "$SDC_DIR/synth_overconstrain.sdc"
}

# Prioritize critical feedback, ID/EX, and 5.0 ns SRAM fetch paths during synthesis
_apply_critical_path_groups

# 1. syn_generic: RTL to generic gate-level representation
puts "\[SYNTH-1/3\] Executing syn_generic..."
syn_generic

# 2. syn_map: Map generic logic onto SkyWater 130nm standard cell gates
puts "\[SYNTH-2/3\] Executing syn_map..."
syn_map

# Refresh SDC after ungrouping/mapping and re-apply over-constraint & ungrouped path groups for syn_opt
puts "\[SYNTH\] Re-applying functional.sdc + synthesis over-constraint before syn_opt..."
read_sdc "$SDC_DIR/functional.sdc"
if {[file exists "$SDC_DIR/synth_overconstrain.sdc"]} {
    read_sdc "$SDC_DIR/synth_overconstrain.sdc"
}
_apply_critical_path_groups

# 3. syn_opt: Timing, DRC, and datapath optimization
puts "\[SYNTH-3/3\] Executing syn_opt..."
syn_opt

puts "\[STAGE 5 PASS\] Logic synthesis and technology mapping complete."
