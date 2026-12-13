# ==============================================================================
# Multi-Mode Multi-Corner (MMMC) Configuration for Innovus
# Design: riscv_core_top (SkyWater 130nm)
# ==============================================================================

# 1. Create Library Sets
# Worst-case Slow-Slow corner (1.62V, 125C) for Setup
create_library_set -name lib_slow_ss \
    -timing [list $LIB_SLOW_SS $LIB_SRAM_TT]

# Best-case Fast-Fast corner (1.98V, 0C) for Hold
create_library_set -name lib_fast_ff \
    -timing [list $LIB_FAST_FF $LIB_SRAM_TT]

# Typical nominal corner (1.80V, 25C)
create_library_set -name lib_typical_tt \
    -timing [list $LIB_TYPICAL_TT $LIB_SRAM_TT]

# 2. Create RC Extraction Corners
create_rc_corner -name rc_corner_nominal \
    -qrc_tech $QRC_TECH_FILE \
    -temperature 25.0

# 3. Create Timing Conditions & Delay Corners (Stylus Common UI)
create_timing_condition -name tc_max -library_sets [list lib_slow_ss]
create_timing_condition -name tc_min -library_sets [list lib_fast_ff]

create_delay_corner -name delay_corner_max \
    -timing_condition tc_max \
    -rc_corner        rc_corner_nominal

create_delay_corner -name delay_corner_min \
    -timing_condition tc_min \
    -rc_corner        rc_corner_nominal

# 5. Create Constraint Mode
# Prefer golden functional SDC which contains architectural false paths and complete I/O budgets
set SDC_FILE "$SDC_DIR/functional.sdc"
if {![file exists $SDC_FILE]} {
    set SDC_FILE "$OUTPUTS_DIR/genus/${DESIGN_NAME}_sdc.sdc"
}

create_constraint_mode -name constraint_func \
    -sdc_files [list $SDC_FILE]

# 6. Create Analysis Views
create_analysis_view -name view_setup \
    -constraint_mode constraint_func \
    -delay_corner    delay_corner_max

create_analysis_view -name view_hold \
    -constraint_mode constraint_func \
    -delay_corner    delay_corner_min

# 7. Set Active Analysis Views
set_analysis_view -setup [list view_setup] -hold [list view_hold]

puts "\[INFO\] MMMC configured: Setup (Slow SS + SRAM TT) & Hold (Fast FF + SRAM TT)."
