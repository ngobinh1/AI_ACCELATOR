if {![namespace exists ::IMEX]} { namespace eval ::IMEX {} }
set ::IMEX::dataVar [file dirname [file normalize [info script]]]
set ::IMEX::libVar ${::IMEX::dataVar}/libs

create_library_set -name lib_fast_ff\
   -timing\
    [list ${::IMEX::libVar}/mmmc/sky130_ff_1.98_0_nldm.lib\
    ${::IMEX::libVar}/mmmc/sky130_sram_2kbyte_1rw1r_32x512_8_TT_1p8V_25C.lib]
create_library_set -name lib_typical_tt\
   -timing\
    [list ${::IMEX::libVar}/mmmc/sky130_tt_1.8_25_nldm.lib\
    ${::IMEX::libVar}/mmmc/sky130_sram_2kbyte_1rw1r_32x512_8_TT_1p8V_25C.lib]
create_library_set -name lib_slow_ss\
   -timing\
    [list ${::IMEX::libVar}/mmmc/sky130_ss_1.62_125_nldm.lib\
    ${::IMEX::libVar}/mmmc/sky130_sram_2kbyte_1rw1r_32x512_8_TT_1p8V_25C.lib]
create_timing_condition -name tc_min\
   -library_sets [list lib_fast_ff]
create_timing_condition -name tc_max\
   -library_sets [list lib_slow_ss]
create_rc_corner -name rc_corner_nominal\
   -pre_route_res 1\
   -post_route_res 1\
   -pre_route_cap 1\
   -post_route_cap 1\
   -post_route_cross_cap 1\
   -pre_route_clock_res 0\
   -pre_route_clock_cap 0\
   -temperature 25\
   -qrc_tech ${::IMEX::libVar}/mmmc/rc_corner_nominal/qrcTechFile_RCgen
create_delay_corner -name delay_corner_max\
   -timing_condition {tc_max}\
   -rc_corner rc_corner_nominal
create_delay_corner -name delay_corner_min\
   -timing_condition {tc_min}\
   -rc_corner rc_corner_nominal
create_constraint_mode -name constraint_func\
   -sdc_files\
    [list ${::IMEX::dataVar}/mmmc/modes/constraint_func/constraint_func.sdc]
create_analysis_view -name view_hold -constraint_mode constraint_func -delay_corner delay_corner_min -latency_file ${::IMEX::dataVar}/mmmc/views/view_hold/latency.sdc
create_analysis_view -name view_setup -constraint_mode constraint_func -delay_corner delay_corner_max -latency_file ${::IMEX::dataVar}/mmmc/views/view_setup/latency.sdc
set_analysis_view -setup [list view_setup] -hold [list view_hold]
