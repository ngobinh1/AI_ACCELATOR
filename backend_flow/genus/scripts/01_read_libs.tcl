# ==============================================================================
# Step 01: Read Technology & Macro Libraries (Genus Synthesis)
# ==============================================================================

puts "\[STAGE 1\] Reading Technology Libraries..."

# Configure library search paths
set_db init_lib_search_path [list $LIB_DIR]

# Read Worst-Case Slow-Slow Standard Cell Liberty & SRAM Macro Liberty
puts "\[INFO\] Loading target libraries: $SYNTH_TARGET_LIBS"
read_libs $SYNTH_TARGET_LIBS

# Prevent mapping non-scan FFs to scan flops (SDFF*) since DFT scan chains are bypassed
# (Eliminates Innovus IMPSP-9099 scan-chain placement error and reduces FF pin/area overhead)
catch {
    set _sdff_cells [get_db lib_cells *SDFF*]
    if {[llength $_sdff_cells] > 0} {
        set_db $_sdff_cells .dont_use true
        puts "\[INFO\] Marked [llength $_sdff_cells] SDFF* scan cells as dont_use (non-DFT flow)."
    }
}

# Unlock strong non-scan clock gating cells (ICGX2/ICGX4) which are marked dont_use/dont_touch in Sky130 Liberty
# (Genus requires setting .avoid false in addition to .dont_use/.dont_touch false -> avoids POPT-78 fatal);
# keep weak ICGX1 and scan-enabled ICGPRECX* disabled for clean CTS slew and non-DFT flow.
catch {
    set _icg_allow [get_db lib_cells -if {.base_name == ICGX2 || .base_name == ICGX4}]
    if {[llength $_icg_allow] > 0} {
        catch {set_db $_icg_allow .avoid false}
        catch {set_db $_icg_allow .dont_use false}
        catch {set_db $_icg_allow .dont_touch false}
        catch {set_db $_icg_allow .preserve false}
        puts "\[INFO\] Unlocked [llength $_icg_allow] ICG cells ([get_db $_icg_allow .base_name]) for low-power clock gating."
    } else {
        puts "\[WARN\] Could not find ICGX2/ICGX4 lib_cells to unlock!"
    }
    set _icg_block [get_db lib_cells -if {.base_name == ICGX1 || .base_name == ICGPRECX*}]
    if {[llength $_icg_block] > 0} {
        catch {set_db $_icg_block .avoid true}
        catch {set_db $_icg_block .dont_use true}
    }
}

puts "\[STAGE 1 PASS\] Libraries loaded successfully."
