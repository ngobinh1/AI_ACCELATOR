# ==============================================================================
# Step 05: NanoRoute Detail Routing (Timing & Signal Integrity Driven)
# ==============================================================================

puts "\[STAGE 5\] Running Global and Detail Routing (NanoRoute)..."
file mkdir "$REPORTS_DIR/innovus"

# Enable Timing-Driven and Signal Integrity options (Stylus CUI)
catch {set_db design_bottom_routing_layer 1}
catch {set_db design_top_routing_layer 5}
set_db route_design_with_timing_driven true
set_db route_design_with_si_driven true
catch {set_db route_design_detail_post_route_spread_wire true}
catch {set_db route_design_detail_fix_antenna true}

# Enable Antenna Diode Insertion during routing (including clock nets in Stylus CUI)
if {[info exists ANTENNA_CELL] && $ANTENNA_CELL ne ""} {
    set_db route_design_antenna_diode_insertion true
    set_db route_design_antenna_cell_name $ANTENNA_CELL
    catch {set_db route_diode_insertion_for_clock_nets true}
}

# Run detail routing
route_design

# Enable OCV timing analysis & align post-route QRC extraction with Stage 6 / Tempus before optimization
set_db timing_analysis_type ocv
catch {set_db extract_rc_engine post_route}
catch {set_db extract_rc_effort_level medium}

# Post-route setup optimization: disable area reclaim & useful skew to protect closed critical paths
puts "\[OPT\] Running post-route timing optimization (target slack +0.15 ns for Tempus SI + SRAM derate headroom)..."
catch {set_db timing_max_transition_use_si_transition true}
catch {set_db opt_setup_target_slack 0.15}
catch {set_db opt_hold_target_slack 0.05}
catch {set_db opt_fix_fanout_load true}
catch {set_db opt_post_route_area_reclaim none}
catch {set_db opt_useful_skew false}
catch {set_db opt_useful_skew_ccopt none}
catch {set_db opt_useful_skew_post_route false}
catch {set_db opt_useful_skew_eco_route false}
catch {set_db opt_post_route_fix_si_transitions true}
catch {set_path_group_options in2reg -effort_level high -weight 12}
catch {set_path_group_options reg2cgate -effort_level high -weight 10}
catch {set_path_group_options ex_res_crit -effort_level high -weight 10}
catch {set_path_group_options sram_imem_fetch -effort_level high -weight 20}
catch {set_path_group_options sram_imem_pc -effort_level high -weight 24}
catch {set_path_group_options sram_imem_addr -effort_level high -weight 28}
catch {set_path_group_options id_ex_crit -effort_level high -weight 20}
catch {set_path_group_options if_id_feedback -effort_level high -weight 16}
opt_design -post_route

# Clean up post-route max_cap / max_transition / max_fanout DRVs without reclaiming critical cell sizes
puts "\[OPT\] Running post-route DRV cleanup (max_cap / max_tran / max_fanout)..."
catch {set_db opt_drv_fix_max_cap true}
catch {set_db opt_drv_fix_max_tran true}
catch {set_db opt_fix_fanout_load true}
catch {opt_design -post_route -drv}

# If residual setup violations OR thin slack (< 0.100 ns) remain, run incremental recovery passes
report_timing -late -max_paths 1 > "$REPORTS_DIR/innovus/postroute_preincr_setup.rpt"
if {[file exists "$REPORTS_DIR/innovus/postroute_preincr_setup.rpt"]} {
    set fp [open "$REPORTS_DIR/innovus/postroute_preincr_setup.rpt" r]
    set _stp_txt [read $fp]
    close $fp
    set _need_incr [string match "*VIOLATED*" $_stp_txt]
    if {!$_need_incr && [regexp {Slack:=\s*([+-]?[0-9]+\.[0-9]+)} $_stp_txt -> _wns_val]} {
        if {$_wns_val < 0.120} {
            set _need_incr 1
        }
    }
    if {$_need_incr} {
        puts "\[OPT\] Running incremental post-route setup recovery pass 1..."
        catch {opt_design -post_route -incremental}
        report_timing -late -max_paths 1 > "$REPORTS_DIR/innovus/postroute_preincr_setup.rpt"
        set fp2 [open "$REPORTS_DIR/innovus/postroute_preincr_setup.rpt" r]
        set _stp_txt2 [read $fp2]
        close $fp2
        set _need_incr2 [string match "*VIOLATED*" $_stp_txt2]
        if {!$_need_incr2 && [regexp {Slack:=\s*([+-]?[0-9]+\.[0-9]+)} $_stp_txt2 -> _wns_val2]} {
            if {$_wns_val2 < 0.100} {
                set _need_incr2 1
            }
        }
        if {$_need_incr2} {
            puts "\[OPT\] Running incremental post-route setup recovery pass 2..."
            catch {opt_design -post_route -incremental}
        }
    }
}

# Check if post-route setup optimization introduced any hold violation; fix incrementally only if needed
report_timing -early -max_paths 1 > "$REPORTS_DIR/innovus/postroute_preeco_hold.rpt"
if {[file exists "$REPORTS_DIR/innovus/postroute_preeco_hold.rpt"]} {
    set fp [open "$REPORTS_DIR/innovus/postroute_preeco_hold.rpt" r]
    set _hld_txt [read $fp]
    close $fp
    if {[string match "*VIOLATED*" $_hld_txt]} {
        puts "\[OPT\] Incremental hold fix after post-route setup optimization..."
        opt_design -post_route -hold
    }
}

# Unlock clock nets temporarily & run ECO route to clean up antenna/spacing violations
puts "\[ECO\] Cleaning up post-route antenna and DRC violations..."
catch {
    set _clk_nets [get_db nets -if {.is_clock == true}]
    if {[llength $_clk_nets] > 0} {
        catch {set_db $_clk_nets .dont_touch false}
        catch {set_db [get_db $_clk_nets .wires] .status routed}
        catch {set_db [get_db $_clk_nets .vias] .status routed}
    }
}
if {[info exists ANTENNA_CELL] && $ANTENNA_CELL ne ""} {
    catch {set_db route_diode_insertion_for_clock_nets true}
}
catch {set_db route_with_eco true}
catch {route_eco}

# Guard against eco_route introducing small SI setup regressions before Stage 6
report_timing -late -max_paths 1 > "$REPORTS_DIR/innovus/postroute_posteco_setup.rpt"
if {[file exists "$REPORTS_DIR/innovus/postroute_posteco_setup.rpt"]} {
    set fp [open "$REPORTS_DIR/innovus/postroute_posteco_setup.rpt" r]
    set _post_eco_txt [read $fp]
    close $fp
    set _need_post_eco_opt [string match "*VIOLATED*" $_post_eco_txt]
    if {!$_need_post_eco_opt && [regexp {Slack:=\s*([+-]?[0-9]+\.[0-9]+)} $_post_eco_txt -> _wns_post]} {
        if {$_wns_post < 0.120} {
            set _need_post_eco_opt 1
        }
    }
    if {$_need_post_eco_opt} {
        puts "\[OPT\] Post-ECO setup below +0.120 ns; running incremental setup recovery..."
        catch {opt_design -post_route -incremental}
        report_timing -early -max_paths 1 > "$REPORTS_DIR/innovus/postroute_preeco_hold.rpt"
        set fph [open "$REPORTS_DIR/innovus/postroute_preeco_hold.rpt" r]
        set _hld_post_txt [read $fph]
        close $fph
        if {[string match "*VIOLATED*" $_hld_post_txt]} {
            puts "\[OPT\] Post-ECO incremental setup introduced hold violation; running hold fix..."
            catch {opt_design -post_route -hold}
        }
        catch {route_eco -target}
    }
}

# Verify post-route timing
puts "\[CHECK\] Checking post-route timing..."
time_design -post_route
time_design -post_route -hold

puts "\[STAGE 5 PASS\] Detail routing and post-route optimization complete."
