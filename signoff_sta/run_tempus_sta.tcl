# ==============================================================================
# Standalone Signoff Static Timing Analysis (Cadence Tempus - Stylus Common UI)
# Design: riscv_core_top @ 100 MHz (10.0 ns)
# ==============================================================================

set STA_DIR      [file dirname [file normalize [info script]]]
set PROJECT_ROOT [file normalize "$STA_DIR/.."]
set REPORTS_STA  "$STA_DIR/reports"

file mkdir $REPORTS_STA

source "$PROJECT_ROOT/backend_flow/common/project_config.tcl"
source "$PROJECT_ROOT/backend_flow/common/environment_config.tcl"

set POSTROUTE_NETLIST "$OUTPUTS_DIR/innovus/${DESIGN_NAME}_postroute.v"
set POSTROUTE_SPEF    "$OUTPUTS_DIR/innovus/${DESIGN_NAME}.spef"

if {![file exists $POSTROUTE_NETLIST]} {
    error "\[ERROR\] Missing post-route netlist: $POSTROUTE_NETLIST"
}
if {![file exists $POSTROUTE_SPEF]} {
    error "\[ERROR\] Missing SPEF parasitics: $POSTROUTE_SPEF"
}

# Multi-threading
catch {set_multi_cpu_usage -local_cpu $NUM_CPUS}

# 1. Read Physical LEFs (resolves physical-only cells like ANTENNA so SPEF pins match 100%),
#    MMMC Corners/Constraints & Post-Route Netlist
set_db init_read_netlist_allow_undefined_cells true

if {[catch {
    if {[info exists ALL_LEF_FILES] && [llength $ALL_LEF_FILES] > 0} {
        puts "\[TEMPUS\] Loading physical LEF libraries..."
        if {[catch {read_physical -lefs $ALL_LEF_FILES} _phys_err]} {
            puts "\[TEMPUS WARN\] read_physical -lefs skipped/failed: $_phys_err"
        }
    }

    read_mmmc "$STA_DIR/mmmc_tempus.tcl"
    read_netlist $POSTROUTE_NETLIST
    init_design

    # 2. Read Post-Route Parasitics (SPEF)
    read_spef -rc_corner rc_corner_nominal $POSTROUTE_SPEF

    # 3. Signoff Analysis Settings (OCV + CPPR + Crosstalk SI)
    set_db timing_analysis_type ocv
    set_db timing_analysis_cppr both
    set_db delaycal_enable_si true
    catch {set_db si_glitch_enable_report true}

    # Enforce clock-level propagated mode so check_timing does not flag VCLK as ideal_clock_waveform
    # (post-route SDC sets port-level set_propagated_clock [get_ports i_clk] alongside set_clock_transition)
    catch {
        set_interactive_constraint_modes [all_constraint_modes -active]
        set_propagated_clock [get_clocks VCLK]
        set_interactive_constraint_modes {}
    }

    update_timing -full

    # 4. Generate Signoff STA Reports (OCV + CPPR + SI)
    puts "\[TEMPUS\] Generating Signoff Timing, SI & Constraint Reports in $REPORTS_STA..."

    check_timing -verbose > "$REPORTS_STA/check_timing.rpt"
    catch {report_timing_summary > "$REPORTS_STA/timing_summary.rpt"}
    catch {report_analysis_summary > "$REPORTS_STA/analysis_summary.rpt"}
    catch {report_noise > "$REPORTS_STA/si_noise.rpt"}

    report_timing -late  -max_paths 50 -path_type full_clock > "$REPORTS_STA/setup_late_max50.rpt"
    report_timing -early -max_paths 50 -path_type full_clock > "$REPORTS_STA/hold_early_max50.rpt"

    # Check I/O APB paths & Reset path
    catch {report_timing -from [get_ports {i_apb_*}] -late -max_paths 20 > "$REPORTS_STA/io_apb_in_setup.rpt"}
    catch {report_timing -to   [get_ports {o_apb_*}] -late -max_paths 20 > "$REPORTS_STA/io_apb_out_setup.rpt"}
    catch {report_timing -from [get_ports i_rst_n] -unconstrained -max_paths 10 > "$REPORTS_STA/reset_path_check.rpt"}

    report_constraint -all_violators > "$REPORTS_STA/all_violators.rpt"

    # 5. SRAM TT-Only Corner Sensitivity Check (+10% Late / -10% Early derate on u_sram_2kb)
    set _sram_cell [get_cells -quiet u_sram_2kb]
    if {[llength $_sram_cell] > 0} {
        puts "\[TEMPUS\] Running SRAM corner sensitivity (+10% late / -10% early derate on u_sram_2kb)..."
        set_timing_derate -delay_corner delay_corner_max -late  1.10 -cell_delay -cell_check $_sram_cell
        set_timing_derate -delay_corner delay_corner_min -early 0.90 -cell_delay -cell_check $_sram_cell
        update_timing -full
        catch {report_timing_summary > "$REPORTS_STA/timing_summary_sram_derated.rpt"}
        report_timing -late  -max_paths 20 -path_type full_clock > "$REPORTS_STA/setup_late_sram_derated.rpt"
        report_timing -early -max_paths 20 -path_type full_clock > "$REPORTS_STA/hold_early_sram_derated.rpt"
        reset_timing_derate
    }

    puts "\[TEMPUS PASS\] Signoff STA complete. Reports written to $REPORTS_STA"
} err]} {
    puts stderr "\[TEMPUS ERROR\] $err"
    exit 1
}
exit 0
