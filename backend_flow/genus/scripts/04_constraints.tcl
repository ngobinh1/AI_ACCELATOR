# ==============================================================================
# Step 04: Read & Validate Timing Constraints (SDC)
# ==============================================================================

puts "\[STAGE 4\] Applying Timing Constraints from $SDC_DIR/functional.sdc..."

# Read SDC
read_sdc "$SDC_DIR/functional.sdc"

# Verification Gate: Check timing intent for unconstrained paths or missing clocks
puts "\[CHECK\] Checking timing intent..."
check_timing_intent

puts "\[STAGE 4 PASS\] SDC applied successfully."
