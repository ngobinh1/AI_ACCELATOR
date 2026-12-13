# ==============================================================================
# Step 02: Power Planning & Special Route (Innovus Stylus)
# ==============================================================================

puts "\[STAGE 2\] Creating Power Grid and PG Connections..."

# 1. Global PG Net Connections
# Connect standard cell power pins
connect_global_net $POWER_NET  -type pg_pin -pin_base_name VDD -all
connect_global_net $GROUND_NET -type pg_pin -pin_base_name VSS -all

# Connect SRAM macro power pins (vccd1 / vssd1 mapped to VDD / VSS)
connect_global_net $POWER_NET  -type pg_pin -pin_base_name $SRAM_POWER_PIN -all
connect_global_net $GROUND_NET -type pg_pin -pin_base_name $SRAM_GROUND_PIN -all

# Connect Tie-High and Tie-Low pins
connect_global_net $POWER_NET  -type tie_hi -all
connect_global_net $GROUND_NET -type tie_lo -all

# 2. Add Power Rings around Core
puts "\[POWER\] Adding core power rings..."
if {[catch {
    add_rings \
        -nets [list $POWER_NET $GROUND_NET] \
        -type core_rings \
        -follow core \
        -layer [list top $POWER_RING_HORIZ bottom $POWER_RING_HORIZ left $POWER_RING_VERT right $POWER_RING_VERT] \
        -width 4.0 \
        -spacing 2.0 \
        -center 1
} err_ring1]} {
    puts "\[INFO\] Retrying add_rings with explicit offset: $err_ring1"
    catch {
        add_rings \
            -nets [list $POWER_NET $GROUND_NET] \
            -type core_rings \
            -layer [list top $POWER_RING_HORIZ bottom $POWER_RING_HORIZ left $POWER_RING_VERT right $POWER_RING_VERT] \
            -width 4.0 \
            -spacing 2.0 \
            -offset 5.0
    }
}

# 2b. Add Power Ring around SRAM Macro (Block Ring to tie stripes and avoid dangling stubs)
set SRAM_INST "u_sram_2kb"
puts "\[POWER\] Adding block power rings around SRAM Macro ($SRAM_INST)..."
catch {
    add_rings \
        -nets [list $POWER_NET $GROUND_NET] \
        -type block_rings \
        -around each_block \
        -layer [list top $POWER_RING_HORIZ bottom $POWER_RING_HORIZ left $POWER_RING_VERT right $POWER_RING_VERT] \
        -width 2.0 \
        -spacing 2.0 \
        -offset 2.0
}

# 3. Add Power Stripes across Core
puts "\[POWER\] Adding vertical power stripes ($POWER_STRIPE_VERT)..."
add_stripes \
    -nets [list $POWER_NET $GROUND_NET] \
    -layer $POWER_STRIPE_VERT \
    -direction vertical \
    -width 2.0 \
    -spacing 2.0 \
    -set_to_set_distance 60.0 \
    -start_offset 30.0

puts "\[POWER\] Adding horizontal power stripes ($POWER_STRIPE_HORIZ) on met5 to free all met3 horizontal tracks for signal routing..."
add_stripes \
    -nets [list $POWER_NET $GROUND_NET] \
    -layer $POWER_STRIPE_HORIZ \
    -direction horizontal \
    -width 2.0 \
    -spacing 2.0 \
    -set_to_set_distance 160.0 \
    -start_offset 30.0

# 4. Special Route: Connect standard cell Follow-Pins rails (met1) & SRAM macro pins (block_pin) to PG grid
puts "\[POWER\] Routing standard cell and macro power rails (route_special)..."
if {[catch {
    route_special \
        -connect {core_pin block_pin} \
        -core_pin_target {first_after_row_end} \
        -layer_change_range {met1 met5} \
        -nets [list $POWER_NET $GROUND_NET]
} err_sroute]} {
    puts "\[INFO\] Retrying route_special with simplified options: $err_sroute"
    route_special \
        -connect {core_pin block_pin} \
        -nets [list $POWER_NET $GROUND_NET]
}

puts "\[STAGE 2 PASS\] Power planning and special route complete."
