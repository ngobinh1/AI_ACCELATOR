#######################################################
#                                                     
#  Tempus Timing Solution Command Logging File                     
#  Created on Sun Dec 13 00:26:19 2026                
#                                                     
#######################################################

#@(#)CDS: Tempus Timing Solution v23.10-p001_1 (64bit) 11/29/2023 19:09 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: NanoRoute 23.10-p001_1 NR231114-2051/23_10-UB (database version 18.20.618) {superthreading v2.20}
#@(#)CDS: AAE 23.10-p001 (64bit) 11/29/2023 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: CTE 23.10-p002_1 () Nov 19 2023 21:41:46 ( )
#@(#)CDS: SYNTECH 23.10-p001_1 () Nov 17 2023 11:21:41 ( )
#@(#)CDS: CPE v23.10-p002

#@ Begin verbose source /home/icdlab05/Desktop/riscv_project/signoff_sta/run_tempus_sta.tcl (pre)
set STA_DIR      [file dirname [file normalize [info script]]]
set PROJECT_ROOT [file normalize "$STA_DIR/.."]
set REPORTS_STA  "$STA_DIR/reports"
file mkdir $REPORTS_STA
#@ source "$PROJECT_ROOT/backend_flow/common/project_config.tcl"
#@ Begin verbose source /home/icdlab05/Desktop/riscv_project/backend_flow/common/project_config.tcl (pre)
set DESIGN_NAME         "riscv_core_top"
set CLOCK_PORT          "i_clk"
set RESET_PORT          "i_rst_n"
set CLOCK_PERIOD        10.0
set CLOCK_UNCERTAINTY   0.20
set CLOCK_TRANSITION    0.10
if {![info exists PROJECT_ROOT]} {...}
set RTL_DIR             "$PROJECT_ROOT/rtl"
set LEF_DIR             "$PROJECT_ROOT/lef"
set LIB_DIR             "$PROJECT_ROOT/lib"
set QRC_DIR             "$PROJECT_ROOT/qrc"
set SRAM_DIR            "$PROJECT_ROOT/sram/sky130_sram_2kbyte_1rw1r_32x512_8"
set FLOW_DIR            "$PROJECT_ROOT/backend_flow"
set SDC_DIR             "$FLOW_DIR/constraints"
set GENUS_DIR           "$FLOW_DIR/genus"
set INNOVUS_DIR         "$FLOW_DIR/innovus"
set OUTPUTS_DIR         "$FLOW_DIR/outputs"
set REPORTS_DIR         "$FLOW_DIR/reports"
set LOGS_DIR            "$FLOW_DIR/logs"
set LIB_SLOW_SS         "$LIB_DIR/sky130_ss_1.62_125_nldm.lib"
set LIB_TYPICAL_TT      "$LIB_DIR/sky130_tt_1.8_25_nldm.lib"
set LIB_FAST_FF         "$LIB_DIR/sky130_ff_1.98_0_nldm.lib"
set LIB_SRAM_TT         "$LIB_DIR/sky130_sram_2kbyte_1rw1r_32x512_8_TT_1p8V_25C.lib"
set SYNTH_TARGET_LIBS   [list $LIB_SLOW_SS $LIB_SRAM_TT]
set TECH_LEF            "$LEF_DIR/sky130_scl_9T.tlef"
set STDCELL_LEF         "$LEF_DIR/sky130_scl_9T.lef"
set PHYCELL_LEF         "$LEF_DIR/sky130_scl_9T_phyCells.lef"
set SRAM_LEF            "$LEF_DIR/sky130_sram_2kbyte_1rw1r_32x512_8.lef"
set ALL_LEF_FILES       [list $TECH_LEF $STDCELL_LEF $PHYCELL_LEF $SRAM_LEF]
set QRC_TECH_FILE       "$QRC_DIR/qrcTechFile_RCgen"
set POWER_NET           "VDD"
set GROUND_NET          "VSS"
set SRAM_POWER_PIN      "vccd1"
set SRAM_GROUND_PIN     "vssd1"
set PIN_LAYER_HORIZ     "met3"
set PIN_LAYER_VERT      "met4"
set POWER_RING_HORIZ    "met5"
set POWER_RING_VERT     "met4"
set POWER_STRIPE_VERT   "met4"
set POWER_STRIPE_HORIZ  "met5"
set CTS_BUFFER_CELLS    [list CLKBUFX8 BUFX8 BUFX16]
set CTS_INVERTER_CELLS  [list CLKINVX4 CLKINVX8 INVX4 INVX8 INVX16]
set FILLER_CELLS        [list FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1]
set DECAP_CELLS         [list FILL_DECAP16 FILL_DECAP8]
set TIE_HI_CELL         "TIEHI"
set TIE_LO_CELL         "TIELO"
set ANTENNA_CELL        "ANTENNA"
set DIE_BOX             [list 0 0 1050 830]
set CORE_MARGINS        [list 30 30 30 30] ;
set SRAM_ORIGIN         [list 80.0 130.0]
set SRAM_ORIENT         "R0"
puts "\[INFO\] Project configuration loaded successfully for $DESIGN_NAME."
#@ End verbose source /home/icdlab05/Desktop/riscv_project/backend_flow/common/project_config.tcl
#@ source "$PROJECT_ROOT/backend_flow/common/environment_config.tcl"
#@ Begin verbose source /home/icdlab05/Desktop/riscv_project/backend_flow/common/environment_config.tcl (pre)
set NUM_CPUS 4
set GENUS_EFFORT_GENERIC  "medium"
set GENUS_EFFORT_MAP      "high"
set GENUS_EFFORT_OPT      "high"
set PROCESS_NODE_NM       130
if {[info commands syn_generic] ne ""} {...}
if {[info commands set_multi_cpu_usage] ne ""} {
catch {set_multi_cpu_usage -local_cpu $NUM_CPUS}
}
puts "\[INFO\] Environment configuration initialized (CPUs: $NUM_CPUS, Node: ${PROCESS_NODE_NM}nm)."
#@ End verbose source /home/icdlab05/Desktop/riscv_project/backend_flow/common/environment_config.tcl
set POSTROUTE_NETLIST "$OUTPUTS_DIR/innovus/${DESIGN_NAME}_postroute.v"
set POSTROUTE_SPEF    "$OUTPUTS_DIR/innovus/${DESIGN_NAME}.spef"
if {![file exists $POSTROUTE_NETLIST]} {...}
if {![file exists $POSTROUTE_SPEF]} {...}
catch {set_multi_cpu_usage -local_cpu $NUM_CPUS}
set_db init_read_netlist_allow_undefined_cells true
#@ Begin verbose source /home/icdlab05/Desktop/riscv_project/signoff_sta/mmmc_tempus.tcl (pre)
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
if {![file exists $SIGNOFF_SDC]} {...}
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
#@ End verbose source /home/icdlab05/Desktop/riscv_project/signoff_sta/mmmc_tempus.tcl
if {[catch {    if {[info exists ALL_LEF_FILES] && [llength $ALL_LEF_FILES] > 0} {        puts "\[TEMPUS\] Loading physical LEF libraries..."        if {[catch {read_physical -lefs $ALL_LEF_FILES} _phys_err]} {            puts "\[TEMPUS WARN\] read_physical -lefs skipped/failed: $_phys_err"        }    }    read_mmmc "$STA_DIR/mmmc_tempus.tcl"    read_netlist $POSTROUTE_NETLIST    init_design    # 2. Read Post-Route Parasitics (SPEF)    read_spef -rc_corner rc_corner_nominal $POSTROUTE_SPEF    # 3. Signoff Analysis Settings (OCV + CPPR + Crosstalk SI)    set_db timing_analysis_type ocv    set_db timing_analysis_cppr both    set_db delaycal_enable_si true    catch {set_db si_glitch_enable_report true}    # Enforce clock-level propagated mode so check_timing does not flag VCLK as ideal_clock_waveform    # (post-route SDC sets port-level set_propagated_clock [get_ports i_clk] alongside set_clock_transition)    catch {        set_interactive_constraint_modes [all_constraint_modes -active]        set_propagated_clock [get_clocks VCLK]        set_interactive_constraint_modes {}    }    update_timing -full    # 4. Generate Signoff STA Reports (OCV + CPPR + SI)    puts "\[TEMPUS\] Generating Signoff Timing, SI & Constraint Reports in $REPORTS_STA..."    check_timing -verbose > "$REPORTS_STA/check_timing.rpt"    catch {report_timing_summary > "$REPORTS_STA/timing_summary.rpt"}    catch {report_analysis_summary > "$REPORTS_STA/analysis_summary.rpt"}    catch {report_noise > "$REPORTS_STA/si_noise.rpt"}    report_timing -late  -max_paths 50 -path_type full_clock > "$REPORTS_STA/setup_late_max50.rpt"    report_timing -early -max_paths 50 -path_type full_clock > "$REPORTS_STA/hold_early_max50.rpt"    # Check I/O APB paths & Reset path    catch {report_timing -from [get_ports {i_apb_*}] -late -max_paths 20 > "$REPORTS_STA/io_apb_in_setup.rpt"}    catch {report_timing -to   [get_ports {o_apb_*}] -late -max_paths 20 > "$REPORTS_STA/io_apb_out_setup.rpt"}    catch {report_timing -from [get_ports i_rst_n] -unconstrained -max_paths 10 > "$REPORTS_STA/reset_path_check.rpt"}    report_constraint -all_violators > "$REPORTS_STA/all_violators.rpt"    # 5. SRAM TT-Only Corner Sensitivity Check (+10% Late / -10% Early derate on u_sram_2kb)    set _sram_cell [get_cells -quiet u_sram_2kb]    if {[llength $_sram_cell] > 0} {        puts "\[TEMPUS\] Running SRAM corner sensitivity (+10% late / -10% early derate on u_sram_2kb)..."        set_timing_derate -delay_corner delay_corner_max -late  1.10 -cell_delay -cell_check $_sram_cell        set_timing_derate -delay_corner delay_corner_min -early 0.90 -cell_delay -cell_check $_sram_cell        update_timing -full        catch {report_timing_summary > "$REPORTS_STA/timing_summary_sram_derated.rpt"}        report_timing -late  -max_paths 20 -path_type full_clock > "$REPORTS_STA/setup_late_sram_derated.rpt"        report_timing -early -max_paths 20 -path_type full_clock > "$REPORTS_STA/hold_early_sram_derated.rpt"        reset_timing_derate    }    puts "\[TEMPUS PASS\] Signoff STA complete. Reports written to $REPORTS_STA"} err]} {...}
exit 0
