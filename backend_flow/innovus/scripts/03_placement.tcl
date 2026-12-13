# ==============================================================================
# Step 03: Standard Cell Placement & Pre-CTS Optimization
# ==============================================================================

puts "\[STAGE 3\] Running Standard Cell Placement & Optimization..."

# Ignore scan chains (non-DFT flow), spread local hotspots (0.72 cap for ~52-55% average density), and high congestion effort
# (Genus-only lib_cell .avoid/.dont_use/.dont_touch removed to avoid IMPDBTCL-248; CTS uses cts_clock_gating_cells in 04_cts.tcl)
catch {set_db place_global_ignore_scan true}
catch {set_db place_global_cong_effort high}
catch {set_db place_global_max_density 0.72}

# Helper: merge SDC object collections safely without [concat] stringifying 0x... pointers
proc _inn_add_col {base extra} {
    if {[llength $extra] == 0} { return $base }
    if {$base eq ""} { return $extra }
    return [add_to_collection $base $extra]
}

proc _inn_merge_cells {patterns} {
    set col ""
    foreach pat $patterns {
        # Innovus SDC get_cells -hier matches leaf names only and returns 0 when combined with '/';
        # use direct get_cells for hierarchical paths and -hier only for flat/leaf patterns.
        if {[string first "/" $pat] >= 0} {
            set hit [get_cells -quiet $pat]
            if {[llength $hit] == 0} {
                set hit [get_cells -quiet -hier $pat]
            }
        } else {
            set hit [get_cells -quiet -hier $pat]
        }
        set col [_inn_add_col $col $hit]
    }
    return $col
}

proc _inn_col_count {col} {
    if {$col eq ""} { return 0 }
    set cnt 0
    if {[catch {set cnt [sizeof_collection $col]}]} {
        set cnt [llength $col]
    }
    return $cnt
}

# Define high-priority, high-effort path groups for critical feedback, ID/EX, SIMD MAC, and 5.0 ns SRAM fetch datapaths
catch {create_basic_path_groups -expanded}
catch {set_path_group_options reg2reg -effort_level high}
catch {set_path_group_options in2reg -effort_level high -weight 12}
catch {set_path_group_options reg2cgate -effort_level high -weight 10}
catch {
    set sram_clk1 [get_pins -quiet u_sram_2kb/clk1]
    set if_fetch_regs [_inn_merge_cells [list \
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
    if {[llength $sram_clk1] > 0 && [llength $if_fetch_regs] > 0} {
        group_path -name sram_imem_fetch -from $sram_clk1 -to $if_fetch_regs
        catch {set_path_group_options sram_imem_fetch -effort_level high -weight 20}
    }
    set if_pc_regs [_inn_merge_cells [list \
        "u_stage_if/r_pc_reg*" \
        "*u_stage_if_r_pc_reg*" \
    ]]
    if {[llength $sram_clk1] > 0 && [llength $if_pc_regs] > 0} {
        group_path -name sram_imem_pc -from $sram_clk1 -to $if_pc_regs
        catch {set_path_group_options sram_imem_pc -effort_level high -weight 24}
    }
    set sram_imem_in [_inn_add_col [get_pins -quiet u_sram_2kb/addr1*] [get_pins -quiet u_sram_2kb/csb1]]
    if {[llength $sram_clk1] > 0 && [llength $sram_imem_in] > 0} {
        group_path -name sram_imem_addr -from $sram_clk1 -to $sram_imem_in
        catch {set_path_group_options sram_imem_addr -effort_level high -weight 28}
    }
    puts "\[PATH_GROUP\] sram_imem_pc=[_inn_col_count $if_pc_regs] cells, sram_imem_addr=[_inn_col_count $sram_imem_in] pins, sram_imem_fetch=[_inn_col_count $if_fetch_regs] cells."
}
catch {
    set ex_res_regs [get_cells -quiet -hier *o_ex_result_reg*]
    set fwd_rs_regs [get_cells -quiet -hier *o_fwd_rs*]
    if {[llength $ex_res_regs] > 0 && [llength $fwd_rs_regs] > 0} {
        group_path -name simd_mac_crit -from $fwd_rs_regs -to $ex_res_regs
        catch {set_path_group_options simd_mac_crit -effort_level high -weight 8}
    }
}
catch {
    set _if_id_regs  [_inn_merge_cells [list "u_pipe_reg_if_id/*_reg*" "u_pipe_reg_if_id_*_reg*"]]
    set _ex_mem_regs [_inn_merge_cells [list "u_pipe_reg_ex_mem/*_reg*" "u_pipe_reg_ex_mem_*_reg*"]]
    if {[llength $_if_id_regs] > 0 && [llength $_ex_mem_regs] > 0} {
        group_path -name id_ex_crit -from $_if_id_regs -to $_ex_mem_regs
        catch {set_path_group_options id_ex_crit -effort_level high -weight 20}
    }
    set _redir_regs [_inn_merge_cells [list \
        "u_stage_if/r_redirect_target_reg*" \
        "*r_redirect_target_reg*" \
    ]]
    set _fb_src     [_inn_add_col $_if_id_regs $_ex_mem_regs]
    set _fb_dst     [_inn_add_col $_if_id_regs $_redir_regs]
    if {[llength $_fb_src] > 0 && [llength $_fb_dst] > 0} {
        group_path -name if_id_feedback -from $_fb_src -to $_fb_dst
        catch {set_path_group_options if_id_feedback -effort_level high -weight 16}
    }
    puts "\[PATH_GROUP\] id_ex_crit=[_inn_col_count $_ex_mem_regs] dst cells, if_id_feedback=[_inn_col_count $_fb_dst] dst cells (_redir_regs=[_inn_col_count $_redir_regs])."
}
catch {
    set _ex_ck [get_pins -quiet u_pipe_reg_ex_mem/*_reg*/CK]
    if {[llength $_ex_ck] == 0} {
        set _ex_ck [get_pins -quiet u_pipe_reg_ex_mem_*_reg*/CK]
    }
    set _ex_d  [get_pins -quiet u_pipe_reg_ex_mem/o_ex_result_reg*/D]
    if {[llength $_ex_d] == 0} {
        set _ex_d  [get_pins -quiet u_pipe_reg_ex_mem_o_ex_result_reg*/D]
    }
    if {[llength $_ex_ck] > 0 && [llength $_ex_d] > 0} {
        group_path -name ex_res_crit -from $_ex_ck -to $_ex_d
        catch {set_path_group_options ex_res_crit -effort_level high -weight 10}
    }
}

# Anchor ALL stage_if logic & registers + u_pipe_reg_if_id inside an L-shaped IMEM region
# aligned with Core (30..1020, 30..800) and shifted SRAM (80, 130) halo (60..783.1, 110..566.54):
# top rect starts at X=200 directly above dout1[0..31] (X=223.5..610.4, Y=545.5) and right leg extends
# down to Y=110 directly beside u_sram_2kb/addr1[2..6] (X=762, Y=198..227) and addr1[7..8] (X=696, Y=130).
catch {
    set _if_region_insts [get_db insts -if { \
        .name == u_stage_if/* || \
        .name == *u_stage_if_r_pc_reg* || \
        .name == *u_stage_if_r_fetch_addr_reg* || \
        .name == *u_stage_if_r_fifo_* || \
        .name == *u_stage_if_r_in_flight_reg* || \
        .name == *u_stage_if_r_redirect_* || \
        .name == u_pipe_reg_if_id/*_reg* || \
        .name == u_pipe_reg_if_id_*_reg* \
    }]
    set _if_region_names [get_db $_if_region_insts .name]
    if {[llength $_if_region_names] > 0} {
        set _region_rects [list {200.0 570.0 1015.0 795.0} {785.0 110.0 1015.0 570.0}]
        set _region_top   {200.0 570.0 1015.0 795.0}
        set _region_ok 0
        set _used_rects $_region_rects
        if {[llength [info commands create_group]] > 0} {
            if {![catch {create_group -name stage_if_sram_region -type region -rects $_region_rects}]} {
                set _region_ok 1
            } elseif {![catch {create_group -name stage_if_sram_region -type region -rects $_region_top}]} {
                set _region_ok 1
                set _used_rects $_region_top
            }
        }
        if {!$_region_ok && [llength [info commands eval_legacy]] > 0} {
            if {![catch {eval_legacy [list createRegion stage_if_sram_region 200.0 570.0 1015.0 795.0]}]} {
                set _region_ok 1
                set _used_rects $_region_top
            }
        }
        if {$_region_ok} {
            set _mem_cnt 0
            if {[llength [info commands update_group]] > 0} {
                catch {update_group -name stage_if_sram_region -add -objs $_if_region_names}
                set _mem_cnt [llength [get_db [get_db groups -if {.name == stage_if_sram_region}] .members]]
            }
            if {$_mem_cnt == 0 && [llength [info commands eval_legacy]] > 0} {
                catch {eval_legacy [list addInstToInstGroup stage_if_sram_region $_if_region_names]}
                set _mem_cnt [llength [get_db [get_db groups -if {.name == stage_if_sram_region}] .members]]
            }
        }
        set _grp_chk [get_db groups -if {.name == stage_if_sram_region}]
        set _mem_chk [llength [get_db $_grp_chk .members]]
        puts "\[PLACE\] stage_if_sram_region (ok=$_region_ok, db_groups=[llength $_grp_chk], members=$_mem_chk/[llength $_if_region_names]): region=$_used_rects."
    }
}

# Run placement and pre-CTS optimization (Innovus Stylus)
catch {set_db opt_useful_skew false}
catch {set_db opt_setup_target_slack 0.15}
catch {set_db opt_fix_fanout_load true}
place_opt_design

# Verification Gate: Check placement summary and pre-CTS timing
puts "\[CHECK\] Checking pre-CTS timing and design rule violations..."
time_design -pre_cts

# Save checkpoint
file mkdir "$OUTPUTS_DIR/innovus/checkpoints"
write_db "$OUTPUTS_DIR/innovus/checkpoints/placeOpt"

puts "\[STAGE 3 PASS\] Placement completed and checkpoint saved (placeOpt)."
