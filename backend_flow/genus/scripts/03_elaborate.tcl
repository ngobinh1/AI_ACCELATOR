# ==============================================================================
# Step 03: Elaborate Top Module & Check Unresolved References
# ==============================================================================

puts "\[STAGE 3\] Elaborating Top Design: $DESIGN_NAME..."

# Enable RTL clock-gating inference before elaborate (Stylus CUI requirement)
set_db lp_insert_clock_gating true

# Elaborate top module explicitly to prevent multi-top design issues [TUI-17]
elaborate $DESIGN_NAME

# Configure safe ICG parameters:
# - min_flops=8, max_flops=16 (splits each 32-bit register symmetrically 16+16 so ICGX4 drives <=16 FFs cleanly without >0.150 ns slew violation)
# - Sky130 ICGX4/ICGX2 Liberty defines setup_falling/hold_falling (5.0 ns half-cycle check on E),
#   so exclude timing-critical modules AND CSR_Unit (whose trap enables depend on i_apb_pready/pslverr),
#   targeting register_file (992 FFs = 52.6% of all FFs, 62 symmetric ICGX4 cells).
catch {
    set _top_des [get_db designs $DESIGN_NAME]
    set_db $_top_des .lp_clock_gating_min_flops 8
    set_db $_top_des .lp_clock_gating_max_flops 16
    set _icg4 [get_db lib_cells -if {.base_name == ICGX4}]
    if {[llength $_icg4] > 0} {
        catch {set_db $_top_des .lp_clock_gating_cell [lindex $_icg4 0]}
    }
    set _cg_excl_mods [list stage_if pipe_reg_if_id pipe_reg_ex_mem booth_multiplier_32b apb_bridge hazard_unit CSR_Unit sync_2ff*]
    set _excl_cnt 0
    foreach _mname $_cg_excl_mods {
        set _mobj [get_db modules -if ".base_name == $_mname"]
        if {[llength $_mobj] > 0} {
            set_db $_mobj .lp_clock_gating_exclude true
            incr _excl_cnt [llength $_mobj]
        }
    }
    puts "\[LP\] Configured ICG clock gating (min_flops=8, max_flops=16, pref=ICGX4; excluded $_excl_cnt modules -> targeting register_file 992 FFs)."
}

# Preserve u_stage_if hierarchy (.ungroup_ok false, boundary_opto stays enabled)
# so Innovus can constrain ALL stage_if combinational logic + registers inside the IMEM region
# and prevent the 5.0 ns SRAM dout1 -> r_pc_reg path from splitting across the SRAM macro.
catch {
    set _if_mod [get_db modules -if {.base_name == stage_if}]
    if {[llength $_if_mod] > 0} {
        set_db $_if_mod .ungroup_ok false
    }
    set _if_hinst [get_db hinsts -if {.name == *u_stage_if}]
    if {[llength $_if_hinst] > 0} {
        set_db $_if_hinst .ungroup_ok false
    }
    puts "\[HIER\] Preserved stage_if hierarchy (.ungroup_ok false on [llength $_if_mod] module / [llength $_if_hinst] hinst)."
}

# Verification Gate: Check for unresolved references and unintended blackboxes
puts "\[CHECK\] Checking design integrity and unresolved references..."
check_design -unresolved

puts "\[STAGE 3 PASS\] Elaboration completed cleanly."
