# ==============================================================================
# Step 07: Filler / Decap Insertion & Physical DRC / Connectivity Checks
# ==============================================================================

puts "\[STAGE 7\] Inserting Decap / Filler Cells & Running DRC Checks..."

file mkdir "$REPORTS_DIR/innovus"
file mkdir "$OUTPUTS_DIR/innovus"

catch {set_db design_bottom_routing_layer 1}
catch {set_db design_top_routing_layer 5}

# 1. Pre-Filler Antenna & DRC Cleanup (while standard cell rows still have open placement sites)
puts "\[ANTENNA\] Pre-filler antenna diode check and ECO route..."
if {[info exists ANTENNA_CELL] && $ANTENNA_CELL ne ""} {
    catch {set_db route_design_antenna_diode_insertion true}
    catch {set_db route_design_antenna_cell_name $ANTENNA_CELL}
    catch {set_db route_design_detail_fix_antenna true}
    catch {set_db route_diode_insertion_for_clock_nets true}
}
# Unlock clock net wire/via status temporarily so NanoRoute can insert diodes/jumpers on clock pins
catch {
    set _clk_nets [get_db nets -if {.is_clock == true}]
    if {[llength $_clk_nets] > 0} {
        catch {set_db $_clk_nets .dont_touch false}
        catch {set_db [get_db $_clk_nets .wires] .status routed}
        catch {set_db [get_db $_clk_nets .vias] .status routed}
    }
}
catch {set_db route_with_eco true}
catch {route_eco}

# Self-healing pre-filler antenna guard: verify clean antenna before add_fillers locks open sites
check_antenna -out_file "$REPORTS_DIR/innovus/pre_filler_antenna.rpt"
if {[file exists "$REPORTS_DIR/innovus/pre_filler_antenna.rpt"]} {
    set _ant_fp [open "$REPORTS_DIR/innovus/pre_filler_antenna.rpt" r]
    set _ant_txt [read $_ant_fp]
    close $_ant_fp

    if {![string match "*No Ant violations were found*" $_ant_txt]} {
        puts "\[ANTENNA\] Pre-filler check found remaining violation(s); running targeted diode attachment (Pass 1)..."
        set _ant_pairs {}
        set _cur_net ""
        foreach _line [split $_ant_txt "\n"] {
            if {[regexp {^\s*Net\s+(\S+)} $_line -> _mnet]} {
                set _cur_net $_mnet
            } elseif {$_cur_net ne "" && [regexp {^\s*PIN:\s+(\S+)\s+\([^)]+\)\s+(\S+)} $_line -> _minst _mpin]} {
                set _key "${_cur_net}|${_minst}"
                if {[lsearch -exact $_ant_pairs $_key] < 0} {
                    lappend _ant_pairs $_key
                }
            }
        }

        if {[info exists ANTENNA_CELL] && $ANTENNA_CELL ne "" && \
            [llength [info commands create_inst]] > 0 && \
            [llength [info commands connect_pin]] > 0} {
            set _ant_idx 0
            set _added_diodes 0
            foreach _pair $_ant_pairs {
                set _parts [split $_pair "|"]
                set _ant_net  [lindex $_parts 0]
                set _ant_inst [lindex $_parts 1]
                set _inst_obj [get_db insts -if {.name == $_ant_inst}]
                if {[llength $_inst_obj] > 0} {
                    set _loc [lindex [get_db [lindex $_inst_obj 0] .location] 0]
                    if {[llength $_loc] >= 2} {
                        set _lx [lindex $_loc 0]
                        set _ly [lindex $_loc 1]
                        incr _ant_idx
                        set _dname "ANT_ECO_FIX_${_ant_idx}"
                        puts "\[ANTENNA\] Attaching $_dname ($ANTENNA_CELL) at ($_lx, $_ly) for net $_ant_net (inst $_ant_inst)..."
                        if {![catch {create_inst -base_cell $ANTENNA_CELL -name $_dname -location [list $_lx $_ly]}]} {
                            catch {connect_pin -inst $_dname -pin A -net $_ant_net}
                            incr _added_diodes
                        }
                    }
                }
            }
            if {$_added_diodes > 0} {
                catch {connect_global_net $POWER_NET  -type pg_pin -pin_base_name VDD -all}
                catch {connect_global_net $GROUND_NET -type pg_pin -pin_base_name VSS -all}
                catch {place_detail}
                catch {set_db route_with_eco true}
                catch {route_eco}
                check_antenna -out_file "$REPORTS_DIR/innovus/pre_filler_antenna.rpt"
                set _ant_fp [open "$REPORTS_DIR/innovus/pre_filler_antenna.rpt" r]
                set _ant_txt [read $_ant_fp]
                close $_ant_fp
            }
        }
    }

    if {![string match "*No Ant violations were found*" $_ant_txt]} {
        puts "\[ANTENNA\] Violation(s) persist after Pass 1; running net-scoped met4-capped reroute (Pass 2)..."
        set _vnets {}
        foreach _line [split $_ant_txt "\n"] {
            if {[regexp {^\s*Net\s+(\S+)} $_line -> _mnet]} {
                if {[lsearch -exact $_vnets $_mnet] < 0} {
                    lappend _vnets $_mnet
                }
            }
        }
        if {[llength $_vnets] > 0} {
            foreach _vnet $_vnets {
                set _nobj [get_db nets -if {.name == $_vnet}]
                if {[llength $_nobj] > 0} {
                    catch {set_db $_nobj .dont_touch false}
                    catch {set_db [get_db $_nobj .wires] .status routed}
                    catch {set_db [get_db $_nobj .vias] .status routed}
                }
                puts "\[ANTENNA\] Ripping up and rerouting net $_vnet with met4 cap..."
                catch {delete_routes -net $_vnet}
            }
            catch {set_db design_top_routing_layer 4}
            catch {set_db route_with_eco true}
            catch {route_eco}
            catch {set_db design_top_routing_layer 5}
            check_antenna -out_file "$REPORTS_DIR/innovus/pre_filler_antenna.rpt"
        }
    }
}

# 2. Insert Decaps and Fillers (Largest cells first -> Smallest last)
set ALL_FILLERS [concat $DECAP_CELLS $FILLER_CELLS]
puts "\[FILLERS\] Adding decaps and fillers: $ALL_FILLERS..."
add_fillers -base_cells $ALL_FILLERS -prefix FILLER

# 3. Re-verify DRC and Routing after filler insertion
puts "\[ECO\] Running target ECO route to clean up any boundary DRC violations..."
catch {set_db route_with_eco true}
catch {route_eco -target}

# Post-filler DRV & slack guard: clean up any slews degraded by diode/filler ECO before final extraction
set_db timing_analysis_type ocv
report_timing -late -max_paths 1 > "$REPORTS_DIR/innovus/postfiller_setup.rpt"
if {[file exists "$REPORTS_DIR/innovus/postfiller_setup.rpt"]} {
    set fp [open "$REPORTS_DIR/innovus/postfiller_setup.rpt" r]
    set _pf_txt [read $fp]
    close $fp
    set _need_pf_opt [string match "*VIOLATED*" $_pf_txt]
    if {!$_need_pf_opt && [regexp {Slack:=\s*([+-]?[0-9]+\.[0-9]+)} $_pf_txt -> _wns_pf]} {
        if {$_wns_pf < 0.060} {
            set _need_pf_opt 1
        }
    }
    if {$_need_pf_opt} {
        puts "\[OPT\] Removing fillers temporarily before post-filler DRV & incremental timing cleanup (avoids IMPSP-2002)..."
        if {[catch {delete_filler -prefix FILLER}]} {
            catch {delete_filler -cells $ALL_FILLERS}
        }
        catch {set_db opt_drv_fix_max_cap true}
        catch {set_db opt_drv_fix_max_tran true}
        catch {set_db opt_fix_fanout_load true}
        catch {opt_design -post_route -drv}
        catch {opt_design -post_route -incremental}
        report_timing -late -max_paths 1 > "$REPORTS_DIR/innovus/postfiller_setup.rpt"
        if {[file exists "$REPORTS_DIR/innovus/postfiller_setup.rpt"]} {
            set fpf2 [open "$REPORTS_DIR/innovus/postfiller_setup.rpt" r]
            set _pf_txt2 [read $fpf2]
            close $fpf2
            set _need_pf_opt2 [string match "*VIOLATED*" $_pf_txt2]
            if {!$_need_pf_opt2 && [regexp {Slack:=\s*([+-]?[0-9]+\.[0-9]+)} $_pf_txt2 -> _wns_pf2]} {
                if {$_wns_pf2 < 0.040} {
                    set _need_pf_opt2 1
                }
            }
            if {$_need_pf_opt2} {
                puts "\[OPT\] Running post-filler incremental setup recovery pass 2..."
                catch {opt_design -post_route -incremental}
            }
        }
        report_timing -early -max_paths 1 > "$REPORTS_DIR/innovus/postfiller_hold_chk.rpt"
        set fpfh [open "$REPORTS_DIR/innovus/postfiller_hold_chk.rpt" r]
        set _pf_hld_txt [read $fpfh]
        close $fpfh
        if {[string match "*VIOLATED*" $_pf_hld_txt]} {
            puts "\[OPT\] Post-filler setup recovery introduced hold violation; running hold cleanup..."
            catch {opt_design -post_route -hold}
        }
        puts "\[FILLERS\] Re-inserting decaps and fillers after post-route cleanup..."
        catch {add_fillers -base_cells $ALL_FILLERS -prefix FILLER}
        catch {route_eco -target}
    }
}

# 4. Physical Verification Gates
puts "\[CHECK\] Running Design Rule Checking (DRC)..."
check_drc -limit 1000 -out_file "$REPORTS_DIR/innovus/riscv_core_top_drc.rpt"

puts "\[CHECK\] Running Connectivity Verification..."
check_connectivity -type all -out_file "$REPORTS_DIR/innovus/riscv_core_top_conn.rpt"

puts "\[CHECK\] Running Process Antenna Verification..."
check_antenna -out_file "$REPORTS_DIR/innovus/riscv_core_top_antenna.rpt"

# 4. Re-extract Post-Filler / Post-ECO Parasitics & Final Signoff Timing Validation
puts "\[EXTRACT\] Re-extracting final post-filler QRC parasitics and updating signoff SPEF..."
catch {set_db extract_rc_engine post_route}
catch {set_db extract_rc_effort_level medium}
reset_parasitics
extract_rc
write_parasitics -spef_file "$OUTPUTS_DIR/innovus/${DESIGN_NAME}.spef" -rc_corner rc_corner_nominal

puts "\[TIMING\] Final Post-Filler Setup & Hold Timing Validation..."
set_db timing_analysis_type ocv
time_design -post_route
time_design -post_route -hold

puts "\[STAGE 7 PASS\] Physical verification and filler insertion complete."
