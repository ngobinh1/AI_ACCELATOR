# ==============================================================================
# Step 06: Generate Synthesis Reports & Hand-Off Netlist / SDC
# ==============================================================================

puts "\[STAGE 6\] Writing Synthesis Reports and Outputs..."

file mkdir "$REPORTS_DIR/genus"
file mkdir "$OUTPUTS_DIR/genus"

# Restore golden signoff SDC (10.0 ns / 0.20 ns uncertainty) before final reports & SDC export
puts "\[EXPORT\] Restoring signoff constraints from $SDC_DIR/functional.sdc..."
catch {read_sdc "$SDC_DIR/functional.sdc"}

# 1. Export synthesis quality reports
report_timing > "$REPORTS_DIR/genus/report_timing.rpt"
report_area   > "$REPORTS_DIR/genus/report_area.rpt"
report_power  > "$REPORTS_DIR/genus/report_power.rpt"
report_qor    > "$REPORTS_DIR/genus/report_qor.rpt"
catch {report_gates > "$REPORTS_DIR/genus/report_gates.rpt"}
catch {report_clock_gating > "$REPORTS_DIR/genus/report_clock_gating.rpt"}
catch {check_timing_intent -verbose > "$REPORTS_DIR/genus/check_timing_intent.rpt"}

# 2. Export synthesized gate-level netlist for Innovus
set SYNTH_NETLIST "$OUTPUTS_DIR/genus/${DESIGN_NAME}_netlist.v"
puts "\[EXPORT\] Writing netlist to $SYNTH_NETLIST..."
write_hdl > $SYNTH_NETLIST

# 3. Export synthesized SDC for Innovus
set SYNTH_SDC "$OUTPUTS_DIR/genus/${DESIGN_NAME}_sdc.sdc"
puts "\[EXPORT\] Writing SDC to $SYNTH_SDC..."
write_sdc > $SYNTH_SDC

puts "\[STAGE 6 PASS\] Netlist and SDC exported successfully for Innovus P&R."
