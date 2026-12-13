# ==============================================================================
# Step 01: Floorplan, Macro Placement & I/O Pin Assignment
# ==============================================================================

puts "\[STAGE 1\] Creating Floorplan..."

# 1. Create Core & Die Boundary from project_config.tcl
set _die_w [expr {double([lindex $DIE_BOX 2])}]
set _die_h [expr {double([lindex $DIE_BOX 3])}]
set _m_l   [expr {double([lindex $CORE_MARGINS 0])}]
set _m_b   [expr {double([lindex $CORE_MARGINS 1])}]
set _m_r   [expr {double([lindex $CORE_MARGINS 2])}]
set _m_t   [expr {double([lindex $CORE_MARGINS 3])}]
create_floorplan \
    -site CoreSite \
    -core_margins_by die \
    -die_size [list $_die_w $_die_h $_m_l $_m_b $_m_r $_m_t]

# 2. Place SRAM Macro Instance (u_sram_2kb)
# Macro dimension: 683.10 x 416.54 um
# Open all 3 active pin edges (bottom Port 0 din0/dout0/addr0, top Port 1 dout1/addr1/clk1, left clk0/web0)
# directly into stdcell rows while keeping blank right edge bordering main logic (~54-58% stdcell density).
set SRAM_INST "u_sram_2kb"
if {[get_db [get_db insts -if {.name == $SRAM_INST}] .name] ne ""} {
    set _sram_x [expr {double([lindex $SRAM_ORIGIN 0])}]
    set _sram_y [expr {double([lindex $SRAM_ORIGIN 1])}]
    set _sram_w 683.10
    set _sram_h 416.54
    puts "\[INFO\] Placing SRAM Macro $SRAM_INST at ($_sram_x, $_sram_y) orient $SRAM_ORIENT..."
    set_db [get_db insts $SRAM_INST] .location [list $_sram_x $_sram_y]
    set_db [get_db insts $SRAM_INST] .orient $SRAM_ORIENT
    set_db [get_db insts $SRAM_INST] .place_status fixed
    
    # Add placement halo around the macro (20 um) to prevent routing congestion
    catch {create_halo -insts $SRAM_INST -left 20.0 -bottom 20.0 -right 20.0 -top 20.0}
    # Add routing halo (6.0 um scalar double required by Innovus Stylus create_route_halo -space)
    catch {create_route_halo -bottom_layer met1 -top_layer met5 -space 6.0 -insts $SRAM_INST}
    # Prohibit signal met5 routing over the SRAM macro + block ring (+15 um margin prevents met5 parallel-run spacing DRC to VDD ring)
    set _m5_x1 [expr {$_sram_x - 15.0}]
    set _m5_y1 [expr {$_sram_y - 15.0}]
    set _m5_x2 [expr {$_sram_x + $_sram_w + 15.0}]
    set _m5_y2 [expr {$_sram_y + $_sram_h + 15.0}]
    if {[catch {create_route_blockage -layers met5 -rects [list [list $_m5_x1 $_m5_y1 $_m5_x2 $_m5_y2]] -except_pg_nets -name sram_met5_blockage}]} {
        catch {create_route_blockage -layers met5 -area [list $_m5_x1 $_m5_y1 $_m5_x2 $_m5_y2] -except_pg_nets -name sram_met5_blockage}
    }
    set _m5_blk_cnt [llength [get_db route_blockages -if {.name == sram_met5_blockage}]]
    puts "\[INFO\] SRAM Macro anchored at ($_sram_x, $_sram_y) with 20 um placement halo, 6 um routing halo, and met5 blockage (count=$_m5_blk_cnt)."
} else {
    puts "\[WARN\] Macro instance $SRAM_INST not found in current hierarchy."
}

# 3. I/O Pin Placement (Strictly conforming to PDK routing layer directions)
# met3 (Horizontal tracks): Left and Right edges
# met4 (Vertical tracks):   Top and Bottom edges
# Note: Innovus edit_pin syntax uses -side TOP/BOTTOM/LEFT/RIGHT (-edge requires integer index)
puts "\[PINS\] Assigning I/O pin layers and locations..."

# APB Address & Write Data -> Top edge (met4 vertical)
set TOP_PINS [get_db [get_db ports -if {.name == *paddr* || .name == *pwdata*}] .name]
if {[llength $TOP_PINS] > 0} {
    edit_pin -pin $TOP_PINS \
        -layer $PIN_LAYER_VERT \
        -side TOP \
        -spread_type center \
        -spacing 5.0
}

# APB Read Data -> Bottom edge (met4 vertical)
set BOTTOM_PINS [get_db [get_db ports -if {.name == *prdata*}] .name]
if {[llength $BOTTOM_PINS] > 0} {
    edit_pin -pin $BOTTOM_PINS \
        -layer $PIN_LAYER_VERT \
        -side BOTTOM \
        -spread_type center \
        -spacing 5.0
}

# Reset and Interrupts -> Left edge (met3 horizontal)
# (i_clk is moved to Right edge to avoid 900-1100 um met4 detour around SRAM & eliminate clock antenna/skew)
set LEFT_PINS [get_db [get_db ports -if {.name == *rst* || .name == *irq*}] .name]
if {[llength $LEFT_PINS] > 0} {
    edit_pin -pin $LEFT_PINS \
        -layer $PIN_LAYER_HORIZ \
        -side LEFT \
        -spread_type center \
        -spacing 15.0
}

# Clock + APB Control & Handshake -> Right edge (met3 horizontal, direct access to main logic channel)
set RIGHT_PINS [get_db [get_db ports -if {.name == *clk* || .name == *psel* || .name == *penable* || .name == *pwrite* || .name == *pstrb* || .name == *pready* || .name == *pslverr*}] .name]
if {[llength $RIGHT_PINS] > 0} {
    edit_pin -pin $RIGHT_PINS \
        -layer $PIN_LAYER_HORIZ \
        -side RIGHT \
        -spread_type center \
        -spacing 10.0
}

# 4. Verification Gate: Check pin assignment
puts "\[CHECK\] Checking pin legal placement..."
check_pin_assignment

puts "\[STAGE 1 PASS\] Floorplan and pin placement complete."
