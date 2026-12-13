# ==============================================================================
# Environment Configuration: Server, Threading, and Effort Controls
# ==============================================================================

# Number of CPU threads to utilize (respect server license limits)
set NUM_CPUS 4

# UI Mode & Cadence Tool Defaults
set GENUS_EFFORT_GENERIC  "medium"
set GENUS_EFFORT_MAP      "high"
set GENUS_EFFORT_OPT      "high"

# Innovus Design Process Node (avoids IMPEXT-3530 threshold warnings)
set PROCESS_NODE_NM       130

# Configure Multi-CPU usage across Genus and Innovus
if {[info commands syn_generic] ne ""} {
    # Cadence Genus specific
    catch {set_db max_cpus $NUM_CPUS}
}
if {[info commands set_multi_cpu_usage] ne ""} {
    # Supported by both Genus and Innovus
    catch {set_multi_cpu_usage -local_cpu $NUM_CPUS}
}

puts "\[INFO\] Environment configuration initialized (CPUs: $NUM_CPUS, Node: ${PROCESS_NODE_NM}nm)."
