# ==============================================================================
# Standalone 100 MHz Signoff Deliverables Export (No P&R Rerun Required)
# Loads the closed checkpoints/postRoute DB and exports SDF, LVS netlist,
# post-route SDC, GDSII streamout, and signoff_summary_100MHz.rpt (~20-30s).
# Usage:
#   innovus -stylus -files backend_flow/innovus/run_signoff_export.tcl \
#           -log backend_flow/logs/innovus/signoff_export.log
# ==============================================================================

set INNOVUS_RUN_DIR [file dirname [file normalize [info script]]]
set BACKEND_DIR     [file normalize "$INNOVUS_RUN_DIR/.."]

source "$BACKEND_DIR/common/project_config.tcl"
source "$BACKEND_DIR/common/environment_config.tcl"

set POSTROUTE_DB "$OUTPUTS_DIR/innovus/checkpoints/postRoute"
if {![file exists $POSTROUTE_DB]} {
    error "\[ERROR\] Checkpoint not found: $POSTROUTE_DB. Run run_innovus.tcl first."
}

if {[get_db current_design] eq ""} {
    puts "\[SIGNOFF\] Loading closed postRoute database: $POSTROUTE_DB..."
    read_db $POSTROUTE_DB
}

set_db timing_analysis_type ocv
catch {set_db extract_rc_engine post_route}

# Ensure logic netlist & DEF exist alongside extra signoff outputs
set POSTROUTE_NETLIST "$OUTPUTS_DIR/innovus/${DESIGN_NAME}_postroute.v"
set POSTROUTE_DEF     "$OUTPUTS_DIR/innovus/${DESIGN_NAME}_postroute.def"
if {![file exists $POSTROUTE_NETLIST]} {
    write_netlist $POSTROUTE_NETLIST
}
if {![file exists $POSTROUTE_DEF]} {
    write_def $POSTROUTE_DEF
}

source "$INNOVUS_DIR/scripts/export_signoff_extras.tcl"

puts "\[SIGNOFF PASS\] Standalone 100 MHz signoff export complete."
