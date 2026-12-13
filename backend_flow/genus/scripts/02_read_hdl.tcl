# ==============================================================================
# Step 02: Read HDL Source Files (Genus Synthesis)
# ==============================================================================

puts "\[STAGE 2\] Reading RTL Sources in Verified Hierarchy Order..."

# Configure include search paths for defines and submodules
set_db init_hdl_search_path [list "$RTL_DIR/defines" "$RTL_DIR/core" "$RTL_DIR/bus"]

# Explicit file list in strict dependency order (bottom-up submodules first, top last)
set RTL_FILE_LIST [list \
    "$RTL_DIR/bus/apb_bridge.v" \
    "$RTL_DIR/core/be_gen.v" \
    "$RTL_DIR/core/st_align.v" \
    "$RTL_DIR/core/load_align.v" \
    "$RTL_DIR/core/imm_gen.v" \
    "$RTL_DIR/core/instruction_decoder.v" \
    "$RTL_DIR/core/branch_comparator.v" \
    "$RTL_DIR/core/alu.v" \
    "$RTL_DIR/core/booth_multiplier_32b.v" \
    "$RTL_DIR/core/simd_mac_unit.v" \
    "$RTL_DIR/core/register_file.v" \
    "$RTL_DIR/core/rvc_decompressor.v" \
    "$RTL_DIR/core/sync_2ff.v" \
    "$RTL_DIR/core/csr.v" \
    "$RTL_DIR/core/forwarding_unit.v" \
    "$RTL_DIR/core/hazard_unit.v" \
    "$RTL_DIR/core/stage_if.v" \
    "$RTL_DIR/core/pipe_reg_if_id.v" \
    "$RTL_DIR/core/stage_id_ex.v" \
    "$RTL_DIR/core/pipe_reg_ex_mem.v" \
    "$RTL_DIR/core/stage_mem_wb.v" \
    "$GENUS_DIR/scripts/sky130_sram_blackbox.v" \
    "$RTL_DIR/core/core_top.v" \
]

# Read HDL using Verilog 2001 standard
read_hdl -v2001 $RTL_FILE_LIST

puts "\[STAGE 2 PASS\] All HDL files parsed."
