# ==============================================================================
# Step 08: Generate Final Physical Design Reports & Export Deliverables
# ==============================================================================

puts "\[STAGE 8\] Generating Signoff Reports and Physical Outputs..."

file mkdir "$REPORTS_DIR/innovus"
file mkdir "$OUTPUTS_DIR/innovus"

# 1. Export Reports
puts "\[REPORT\] Exporting Timing, Area, Power, and Clock Tree Reports..."
report_timing -late  -max_paths 50 > "$REPORTS_DIR/innovus/report_timing_postroute.rpt"
report_timing -early -max_paths 20 > "$REPORTS_DIR/innovus/report_timing_postroute_hold.rpt"
report_area   > "$REPORTS_DIR/innovus/report_area_postroute.rpt"
report_power  > "$REPORTS_DIR/innovus/report_power_postroute.rpt"
catch {report_clock_trees > "$REPORTS_DIR/innovus/report_clock_trees.rpt"}
catch {report_skew_groups > "$REPORTS_DIR/innovus/report_skew_groups.rpt"}

# report_qor in Innovus Stylus calls report_metric which may hang without GUI/Dashboard; wrap in catch
catch {
    report_metric -format text -file "$REPORTS_DIR/innovus/report_qor_postroute.rpt"
}

# 2. Save Final Database Checkpoint
puts "\[CHECKPOINT\] Saving final Innovus database (postRoute)..."
write_db "$OUTPUTS_DIR/innovus/checkpoints/postRoute"

# 3. Export Post-Route Netlist & DEF for Signoff
set POSTROUTE_NETLIST "$OUTPUTS_DIR/innovus/${DESIGN_NAME}_postroute.v"
set POSTROUTE_DEF     "$OUTPUTS_DIR/innovus/${DESIGN_NAME}_postroute.def"

puts "\[EXPORT\] Writing post-route netlist to $POSTROUTE_NETLIST..."
write_netlist $POSTROUTE_NETLIST

puts "\[EXPORT\] Writing post-route DEF to $POSTROUTE_DEF..."
write_def $POSTROUTE_DEF

# 4. Export Additional Signoff Deliverables (SDF, LVS Netlist, SDC, GDSII, Summary)
source "$INNOVUS_DIR/scripts/export_signoff_extras.tcl"

puts "\[STAGE 8 PASS\] Final signoff deliverables exported successfully."
