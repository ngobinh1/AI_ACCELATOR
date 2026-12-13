# ==============================================================================
# Vector-Based Power Analysis using GLS VCD Switching Activity (Innovus Stylus)
# Loads closed checkpoints/postRoute DB and computes dynamic + leakage power.
# ==============================================================================

set PWR_DIR      [file dirname [file normalize [info script]]]
set PROJECT_ROOT [file normalize "$PWR_DIR/.."]
set REPORTS_PWR  "$PWR_DIR/reports"
set VCD_FILE     "$PWR_DIR/activity/ai_100MHz.vcd"

file mkdir $REPORTS_PWR

source "$PROJECT_ROOT/backend_flow/common/project_config.tcl"
source "$PROJECT_ROOT/backend_flow/common/environment_config.tcl"

if {[catch {
    set POSTROUTE_DB "$OUTPUTS_DIR/innovus/checkpoints/postRoute"
    if {![file exists $POSTROUTE_DB]} {
        error "\[ERROR\] Post-route Innovus DB not found: $POSTROUTE_DB"
    }
    if {![file exists $VCD_FILE]} {
        error "\[ERROR\] VCD activity file not found: $VCD_FILE"
    }

    read_db $POSTROUTE_DB

    # Configure power analysis (Stylus Common UI) & annotate VCD switching activity
    catch {set_db power_method static}
    catch {set_db power_view view_setup}

    read_activity_file -reset
    read_activity_file -format VCD -scope tb_gls_power_ai/u_CPU $VCD_FILE

    report_power -out_file "$REPORTS_PWR/power_ai_100MHz_vcd.rpt"
    puts "\[POWER PASS\] Vector-based power report generated: $REPORTS_PWR/power_ai_100MHz_vcd.rpt"
} err]} {
    puts stderr "\[POWER FATAL\] $err"
    exit 1
}
exit 0
