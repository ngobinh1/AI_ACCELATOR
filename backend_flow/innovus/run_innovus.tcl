# ==============================================================================
# Master Physical Design Script for Cadence Innovus (Stylus Common UI)
# Design: riscv_core_top (RISC-V 32-bit Core with Sky130 2KB SRAM)
# ==============================================================================

set INNOVUS_RUN_DIR [file dirname [file normalize [info script]]]
set BACKEND_DIR     [file normalize "$INNOVUS_RUN_DIR/.."]

if {[catch {
    # 1. Load Common Configurations
    source "$BACKEND_DIR/common/project_config.tcl"
    source "$BACKEND_DIR/common/environment_config.tcl"

    # 2. Execute Physical Design Stages Sequentially
    source "$INNOVUS_DIR/scripts/00_init_design.tcl"
    source "$INNOVUS_DIR/scripts/01_floorplan.tcl"
    source "$INNOVUS_DIR/scripts/02_power_plan.tcl"
    source "$INNOVUS_DIR/scripts/03_placement.tcl"
    source "$INNOVUS_DIR/scripts/04_cts.tcl"
    source "$INNOVUS_DIR/scripts/05_routing.tcl"
    source "$INNOVUS_DIR/scripts/06_extraction_timing.tcl"
    source "$INNOVUS_DIR/scripts/07_fillers_drc.tcl"
    source "$INNOVUS_DIR/scripts/08_final_reports.tcl"

    puts "=============================================================================="
    puts "  INNOVUS PHYSICAL DESIGN COMPLETED SUCCESSFULLY FOR $DESIGN_NAME"
    puts "  Outputs:"
    puts "    - Checkpoints: $OUTPUTS_DIR/innovus/checkpoints/ (placeOpt, postCTS, postRoute)"
    puts "    - Netlist:     $OUTPUTS_DIR/innovus/${DESIGN_NAME}_postroute.v"
    puts "    - DEF:         $OUTPUTS_DIR/innovus/${DESIGN_NAME}_postroute.def"
    puts "    - SPEF:        $OUTPUTS_DIR/innovus/${DESIGN_NAME}.spef"
    puts "    - Reports:     $REPORTS_DIR/innovus/"
    puts "=============================================================================="
} err]} {
    puts stderr "\[INNOVUS FATAL\] $err"
    exit 1
}

exit 0