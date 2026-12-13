# ==============================================================================
# Interactive Post-Route Layout Viewer for Cadence Innovus (Stylus Common UI)
# Loads checkpoints/postRoute DB, opens GUI in Physical View, and stays open.
# ==============================================================================

set VIEW_DIR     [file dirname [file normalize [info script]]]
set PROJECT_ROOT [file normalize "$VIEW_DIR/../.."]

source "$PROJECT_ROOT/backend_flow/common/project_config.tcl"

set POSTROUTE_DB "$OUTPUTS_DIR/innovus/checkpoints/postRoute"
if {![file exists $POSTROUTE_DB]} {
    puts stderr "\[VIEW ERROR\] Post-route Innovus DB not found: $POSTROUTE_DB"
    exit 1
}

read_db $POSTROUTE_DB

gui_show
catch {gui_set_draw_view place}
catch {gui_fit}

puts "=============================================================================="
puts " Innovus Layout Viewer ready (postRoute: $DESIGN_NAME)"
puts " Useful GUI/screenshot commands in Innovus console:"
puts "   gui_set_draw_view place   ;# Physical view (all stdcells, routing, PG)"
puts "   gui_set_draw_view amoeba  ;# Module/block hierarchy view"
puts "   gui_set_draw_view fplan   ;# Floorplan & region view"
puts "   gui_fit                   ;# Fit full die to window"
puts "   write_to_gif layout_physical.gif ;# Save screenshot directly to GIF"
puts " Close the Innovus GUI window when finished."
puts "=============================================================================="
