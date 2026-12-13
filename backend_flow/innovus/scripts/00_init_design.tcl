# ==============================================================================
# Step 00: Design Initialization in Innovus (Stylus Common UI v23+)
# ==============================================================================

puts "\[STAGE 0\] Initializing Design..."

# 1. Set Process Node & Timing Analysis Mode
set_db design_process_node $PROCESS_NODE_NM

# Enable On-Chip Variation (OCV) timing analysis early so CTS & post-CTS hold optimization
# are aware of OCV clock skew and fix hold violations before routing
set_db timing_analysis_type ocv

# 2. Configure Power and Ground Nets
set_db init_power_nets  $POWER_NET
set_db init_ground_nets $GROUND_NET

# 3. Read MMMC Views (Skip if session already has active analysis views)
if {[get_db analysis_views] eq "" || [llength [get_db analysis_views]] == 0} {
    puts "\[MMMC\] Reading MMMC view configuration: $INNOVUS_DIR/mmmc.tcl..."
    read_mmmc "$INNOVUS_DIR/mmmc.tcl"
} else {
    puts "\[MMMC\] Active analysis views detected: [get_db analysis_views .name]. Skipping redundant read_mmmc."
}

# 4. Read Physical LEF Files (STRICT ORDER: .tlef FIRST, then stdcell, phy, macro)
if {[get_db layers] eq "" || [llength [get_db layers]] == 0} {
    puts "\[LEF\] Reading LEF files in strict order:"
    foreach lef_file $ALL_LEF_FILES {
        puts "  -> $lef_file"
    }
    read_physical -lef $ALL_LEF_FILES
} else {
    puts "\[LEF\] Physical LEFs already loaded in active session."
}

# 5. Read Gate-Level Verilog Netlist & Initialize Database
set SYNTH_NETLIST "$OUTPUTS_DIR/genus/${DESIGN_NAME}_netlist.v"
if {![file exists $SYNTH_NETLIST]} {
    error "\[ERROR\] Synthesized netlist not found: $SYNTH_NETLIST. Please run Genus synthesis first!"
}

if {[get_db current_design] eq ""} {
    puts "\[NETLIST\] Reading netlist: $SYNTH_NETLIST..."
    if {[catch {read_netlist $SYNTH_NETLIST -top $DESIGN_NAME} err]} {
        puts "\[INFO\] Retrying read_netlist without -top flag: $err"
        read_netlist $SYNTH_NETLIST
    }

    # 6. Initialize Design Database
    puts "\[INIT\] Initializing design database (init_design)..."
    init_design
} else {
    puts "\[INIT\] Design '[get_db current_design .name]' already initialized."
}

# Configure optimization options after design is loaded in memory
# Keep useful skew disabled by default so CTS/post-route does not skew cyclic EX feedback paths
catch {set_db opt_useful_skew false}
catch {set_db opt_setup_target_slack 0.12}
catch {set_db design_bottom_routing_layer 1}
catch {set_db design_top_routing_layer 5}

# 7. Verification Gate: Check for unresolved blackbox modules [IMPVL-346 / IMPDB-2504]
puts "\[CHECK\] Checking for empty/unresolved modules in design database..."
check_design -type netlist

# 8. Initial Timing Intent Check
puts "\[CHECK\] Checking timing intent and initial slack..."
check_timing
report_timing -max_paths 1

puts "\[STAGE 0 PASS\] Design initialized cleanly."
