# ==============================================================================
# Master Synthesis Script for Cadence Genus (Stylus Common UI)
# Design: riscv_core_top (RISC-V 32-bit Core with Sky130 2KB SRAM)
# ==============================================================================

set GENUS_RUN_DIR [file dirname [file normalize [info script]]]
set BACKEND_DIR   [file normalize "$GENUS_RUN_DIR/.."]

if {[catch {
    # 1. Load Common Configurations
    source "$BACKEND_DIR/common/project_config.tcl"
    source "$BACKEND_DIR/common/environment_config.tcl"

    # 2. Execute Synthesis Stages Sequentially
    source "$GENUS_DIR/scripts/01_read_libs.tcl"
    source "$GENUS_DIR/scripts/02_read_hdl.tcl"
    source "$GENUS_DIR/scripts/03_elaborate.tcl"
    source "$GENUS_DIR/scripts/04_constraints.tcl"
    source "$GENUS_DIR/scripts/05_synthesis.tcl"
    source "$GENUS_DIR/scripts/06_write_outputs.tcl"

    puts "=============================================================================="
    puts "  GENUS SYNTHESIS COMPLETED SUCCESSFULLY FOR $DESIGN_NAME"
    puts "  Outputs:"
    puts "    - Netlist: $OUTPUTS_DIR/genus/${DESIGN_NAME}_netlist.v"
    puts "    - SDC:     $OUTPUTS_DIR/genus/${DESIGN_NAME}_sdc.sdc"
    puts "    - Reports: $REPORTS_DIR/genus/"
    puts "=============================================================================="
} err]} {
    puts stderr "\[GENUS FATAL\] $err"
    exit 1
}

exit 0
