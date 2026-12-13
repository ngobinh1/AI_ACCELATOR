# ==============================================================================
# MMMC Configuration for Standalone Tempus Signoff STA (100 MHz)
# Prefers exported post-route SDC (propagated clocks) if present.
# ==============================================================================

create_library_set -name lib_slow_ss \
    -timing [list $LIB_SLOW_SS $LIB_SRAM_TT]

create_library_set -name lib_fast_ff \
    -timing [list $LIB_FAST_FF $LIB_SRAM_TT]

create_library_set -name lib_typical_tt \
    -timing [list $LIB_TYPICAL_TT $LIB_SRAM_TT]

create_rc_corner -name rc_corner_nominal \
    -qrc_tech $QRC_TECH_FILE \
    -temperature 25.0

create_timing_condition -name tc_max -library_sets [list lib_slow_ss]
create_timing_condition -name tc_min -library_sets [list lib_fast_ff]

create_delay_corner -name delay_corner_max \
    -timing_condition tc_max \
    -rc_corner        rc_corner_nominal

create_delay_corner -name delay_corner_min \
    -timing_condition tc_min \
    -rc_corner        rc_corner_nominal

set SIGNOFF_SDC "$OUTPUTS_DIR/innovus/${DESIGN_NAME}_postroute.sdc"
if {![file exists $SIGNOFF_SDC]} {
    set SIGNOFF_SDC "$SDC_DIR/functional.sdc"
}

create_constraint_mode -name constraint_func \
    -sdc_files [list $SIGNOFF_SDC]

create_analysis_view -name view_setup \
    -constraint_mode constraint_func \
    -delay_corner    delay_corner_max

create_analysis_view -name view_hold \
    -constraint_mode constraint_func \
    -delay_corner    delay_corner_min

set_analysis_view -setup [list view_setup] -hold [list view_hold]

puts "\[TEMPUS MMMC\] Loaded SDC: $SIGNOFF_SDC"
