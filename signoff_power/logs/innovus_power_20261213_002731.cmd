#######################################################
#                                                     
#  Innovus Command Logging File                     
#  Created on Sun Dec 13 00:28:03 2026                
#                                                     
#######################################################

#@(#)CDS: Innovus v23.10-p003_1 (64bit) 02/01/2024 13:54 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: NanoRoute 23.10-p003_1 NR240109-1512/23_10-UB (database version 18.20.618) {superthreading v2.20}
#@(#)CDS: AAE 23.10-p002 (64bit) 02/01/2024 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: CTE 23.10-p003_1 () Dec  5 2023 19:42:23 ( )
#@(#)CDS: SYNTECH 23.10-p002_1 () Nov 29 2023 02:17:21 ( )
#@(#)CDS: CPE v23.10-p004
#@(#)CDS: IQuantus/TQuantus 22.1.1-s215 (64bit) Mon Nov 20 10:05:08 PST 2023 (Linux 3.10.0-693.el7.x86_64)

#@ source /home/icdlab05/Desktop/riscv_project/signoff_power/run_power_analysis.tcl
#@ Begin verbose source (pre): source /home/icdlab05/Desktop/riscv_project/signoff_power/run_power_analysis.tcl
set PWR_DIR      [file dirname [file normalize [info script]]]
set PROJECT_ROOT [file normalize "$PWR_DIR/.."]
set REPORTS_PWR  "$PWR_DIR/reports"
set VCD_FILE     "$PWR_DIR/activity/ai_100MHz.vcd"
file mkdir $REPORTS_PWR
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
if {[catch {    set POSTROUTE_DB "$OUTPUTS_DIR/innovus/checkpoints/postRoute"    if {![file exists $POSTROUTE_DB]} {        error "\[ERROR\] Post-route Innovus DB not found: $POSTROUTE_DB"    }    if {![file exists $VCD_FILE]} {        error "\[ERROR\] VCD activity file not found: $VCD_FILE"    }    read_db $POSTROUTE_DB    # Configure power analysis (Stylus Common UI) & annotate VCD switching activity    catch {set_db power_method static}    catch {set_db power_view view_setup}    read_activity_file -reset    read_activity_file -format VCD -scope tb_gls_power_ai/u_CPU $VCD_FILE    report_power -out_file "$REPORTS_PWR/power_ai_100MHz_vcd.rpt"    puts "\[POWER PASS\] Vector-based power report generated: $REPORTS_PWR/power_ai_100MHz_vcd.rpt"} err]} {...}
exit 0
