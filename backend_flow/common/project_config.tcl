# ==============================================================================
# Central Project Configuration: RISC-V 32-bit Core with Sky130 SRAM
# ==============================================================================
# All paths are specified relative to PROJECT_ROOT or backend_flow workdir.
# ==============================================================================

# 1. Project Identification
set DESIGN_NAME         "riscv_core_top"
set CLOCK_PORT          "i_clk"
set RESET_PORT          "i_rst_n"

# Clock Target: Baseline 100 MHz (10.0 ns), verified from simulation testbenches
set CLOCK_PERIOD        10.0
set CLOCK_UNCERTAINTY   0.20
set CLOCK_TRANSITION    0.10

# 2. Directory Hierarchy (auto-detect root without polluting SCRIPT_DIR)
if {![info exists PROJECT_ROOT]} {
    set _CFG_DIR [file dirname [file normalize [info script]]]
    set PROJECT_ROOT [file normalize "$_CFG_DIR/../.."]
    unset _CFG_DIR
}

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

# 3. Technology & Standard Cell Libraries (SkyWater 130nm 9-Track)
# Liberty timing models
set LIB_SLOW_SS         "$LIB_DIR/sky130_ss_1.62_125_nldm.lib"
set LIB_TYPICAL_TT      "$LIB_DIR/sky130_tt_1.8_25_nldm.lib"
set LIB_FAST_FF         "$LIB_DIR/sky130_ff_1.98_0_nldm.lib"

# SRAM Macro Liberty (OpenRAM characterized at TT 1.8V 25C)
set LIB_SRAM_TT         "$LIB_DIR/sky130_sram_2kbyte_1rw1r_32x512_8_TT_1p8V_25C.lib"

# Synthesis Target & Link Libraries
set SYNTH_TARGET_LIBS   [list $LIB_SLOW_SS $LIB_SRAM_TT]

# 4. Physical Layout LEF Files (STRICT ORDER: .tlef FIRST, then stdcell, phy, macro)
set TECH_LEF            "$LEF_DIR/sky130_scl_9T.tlef"
set STDCELL_LEF         "$LEF_DIR/sky130_scl_9T.lef"
set PHYCELL_LEF         "$LEF_DIR/sky130_scl_9T_phyCells.lef"
set SRAM_LEF            "$LEF_DIR/sky130_sram_2kbyte_1rw1r_32x512_8.lef"

set ALL_LEF_FILES       [list $TECH_LEF $STDCELL_LEF $PHYCELL_LEF $SRAM_LEF]

# 5. Parasitic Extraction Technology
set QRC_TECH_FILE       "$QRC_DIR/qrcTechFile_RCgen"

# 6. Power & Ground Definitions
set POWER_NET           "VDD"
set GROUND_NET          "VSS"
# SRAM Macro uses OpenRAM native power pin names
set SRAM_POWER_PIN      "vccd1"
set SRAM_GROUND_PIN     "vssd1"

# 7. Preferred Routing Layers & Directions (from sky130_scl_9T.tlef)
# met1: Horizontal (0.46 um pitch)
# met2: Vertical   (0.46 um pitch)
# met3: Horizontal (0.69 um pitch)
# met4: Vertical   (0.69 um pitch)
# met5: Horizontal (3.22 um pitch)
set PIN_LAYER_HORIZ     "met3"
set PIN_LAYER_VERT      "met4"
set POWER_RING_HORIZ    "met5"
set POWER_RING_VERT     "met4"
set POWER_STRIPE_VERT   "met4"
set POWER_STRIPE_HORIZ  "met5"

# 8. Physical Cells Lists (sky130_scl_9T)
# Exclude X1/X2/X4 weak clock buffers so CCOpt meets <=0.140ns clock slew targets without IMPCCOPT-2441 relax
set CTS_BUFFER_CELLS    [list CLKBUFX8 BUFX8 BUFX16]
set CTS_INVERTER_CELLS  [list CLKINVX4 CLKINVX8 INVX4 INVX8 INVX16]
set FILLER_CELLS        [list FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1]
set DECAP_CELLS         [list FILL_DECAP16 FILL_DECAP8]
set TIE_HI_CELL         "TIEHI"
set TIE_LO_CELL         "TIELO"
set ANTENNA_CELL        "ANTENNA"

# 9. Floorplan Targets (accounting for 683.1 x 416.54 um SRAM macro)
# Die width: 1050 um, height: 830 um (-13.6% die area vs 1160x870). Core: 990 x 770 um (~53-54% stdcell density with ICG).
# Shifts SRAM to (80, 130) alongside 30 um margins (-20,-20) to preserve identical met4 (X=60/780) & met5 (Y=540) PG stripe clearances, full 233.5 um top channel, and 236.9 um right channel.
set DIE_BOX             [list 0 0 1050 830]
set CORE_MARGINS        [list 30 30 30 30] ;# Left Bottom Right Top margins in um (10 um PG ring centered -> 10 um each side)
set SRAM_ORIGIN         [list 80.0 130.0]
set SRAM_ORIENT         "R0"

puts "\[INFO\] Project configuration loaded successfully for $DESIGN_NAME."
