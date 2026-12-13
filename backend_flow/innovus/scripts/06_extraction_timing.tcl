# ==============================================================================
# Step 06: Parasitic Extraction (QRC) & Signoff Timing Analysis
# ==============================================================================

puts "\[STAGE 6\] Extracting Parasitics & Running Post-Route Timing..."

# 1. Post-route RC Extraction using SkyWater 130nm QRC Technology
catch {set_db extract_rc_engine post_route}
catch {set_db extract_rc_effort_level medium}
reset_parasitics
extract_rc

# Export intermediate post-route SPEF (final signoff SPEF is re-extracted after fillers/ECO in Stage 7)
file mkdir "$OUTPUTS_DIR/innovus"
set SPEF_FILE "$OUTPUTS_DIR/innovus/${DESIGN_NAME}.spef"
puts "\[EXPORT\] Writing parasitics to $SPEF_FILE..."
write_parasitics -spef_file $SPEF_FILE -rc_corner rc_corner_nominal

# 2. Enable On-Chip Variation (OCV) Timing Analysis
set_db timing_analysis_type ocv

# 3. Post-Route Setup and Hold Signoff Timing Checks
puts "\[TIMING\] Running Post-Route Setup Timing..."
time_design -post_route

puts "\[TIMING\] Running Post-Route Hold Timing..."
time_design -post_route -hold

puts "\[STAGE 6 PASS\] Extraction and post-route timing analysis complete."
