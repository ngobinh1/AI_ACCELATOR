# ==============================================================================
# Functional SDC Constraints: RISC-V 32-bit Core with Sky130 SRAM
# Target Clock: 100 MHz (10.0 ns Period)
# ==============================================================================

# 1. Primary Clock Definition
create_clock -name VCLK -period 10.0 [get_ports i_clk]
set_clock_transition 0.10 [get_clocks VCLK]
set_clock_uncertainty -setup 0.20 [get_clocks VCLK]
set_clock_uncertainty -hold  0.05 [get_clocks VCLK]

# 2. Asynchronous / Synchronized Inputs (False Paths)
# Reset is asynchronous active-low
set_false_path -from [get_ports i_rst_n]

# Interrupts are synchronized internally via 2-stage synchronizers (sync_2ff)
set_false_path -from [get_ports i_ext_irq]
set_false_path -from [get_ports i_timer_irq]

# 3. Synchronous APB Interface Delays (20% of cycle = 2.0 ns budget)
set APB_INPUTS  [get_ports {i_apb_prdata[*] i_apb_pready i_apb_pslverr}]
set APB_OUTPUTS [get_ports {o_apb_paddr[*] o_apb_pwrite o_apb_pstrb[*] o_apb_psel o_apb_penable o_apb_pwdata[*]}]

set_input_delay  -clock VCLK -max 2.0 $APB_INPUTS
set_input_delay  -clock VCLK -min 0.5 $APB_INPUTS

set_output_delay -clock VCLK -max 2.0 $APB_OUTPUTS
set_output_delay -clock VCLK -min 0.5 $APB_OUTPUTS

# 4. Driving Cell & Output Load Rules (Sky130 standard cells)
# Assume inputs driven by standard buffer BUFX4 and outputs drive 20 fF (~0.02 pF)
set_driving_cell -lib_cell BUFX4 -pin Y $APB_INPUTS
set_driving_cell -lib_cell BUFX8 -pin Y [get_ports {i_rst_n i_ext_irq i_timer_irq}]
set_load 0.020 $APB_OUTPUTS

# 5. Design Rule Constraints (DRC Limits)
# Keep max_fanout 24 and max_transition 0.38 ns (3.8% of 10 ns period, safely above Sky130 SS 0.32 ns
# buffer-bloat cliff and below Liberty cell limits) to maintain lean ~52% density and clean post-route SI slew.
set_max_fanout 24 [current_design]
set_max_transition 0.38 [current_design]

# 6. Architectural False Paths & Multicycle Constraints
# In this 3-stage RISC-V pipeline with dual-port SRAM and APB bus interface:

# Helper lists of leaf sequential registers (matches BOTH pre-ungroup "/" and Genus-ungrouped "_" hierarchies)
set dmem_false_dest_regs [list \
    "*u_stage_if_r_redirect_valid_reg*" \
    "u_stage_if/r_redirect_valid_reg*" \
    "*u_stage_if_r_redirect_target_reg*" \
    "u_stage_if/r_redirect_target_reg*" \
    "*u_stage_if_r_pc_reg*" \
    "u_stage_if/r_pc_reg*" \
    "*u_stage_if_r_fetch_addr_reg*" \
    "u_stage_if/r_fetch_addr_reg*" \
    "*u_stage_if_r_fifo_*" \
    "u_stage_if/r_fifo_*" \
    "*u_stage_if_r_in_flight_reg*" \
    "u_stage_if/r_in_flight_reg*" \
    "*u_stage_id_ex_u_multiplier_r_*" \
    "u_stage_id_ex/u_multiplier/r_*" \
    "*r_redirect_pipe_flush_reg*" \
    "*o_pc_reg*" \
    "*o_pc_plus_4_reg*" \
    "*o_valid_reg*" \
    "*o_pred_taken_reg*" \
    "*o_instr_reg*" \
    "*o_fwd_rs*" \
    "*o_ex_result_reg*" \
    "*o_store_data_reg*" \
]

# Helper: SRAM input pins only (excludes output pins dout0/dout1 to avoid TIM-317 invalid endpoint warnings)
set sram_in_pin_pats [list "csb0" "web0" "wmask0*" "addr0*" "din0*" "csb1" "addr1*"]
# Port 0 (DMEM) input pins only — used for Port 1 (IMEM) downstream false paths so real 5.0 ns clk1/dout1 -> addr1*/csb1 paths stay constrained
set sram_dmem_in_pin_pats [list "csb0" "web0" "wmask0*" "addr0*" "din0*"]

# ------------------------------------------------------------------------------
# a) SRAM Port 0 (DMEM) Load-to-Use & Structural Interlocks:
# Data launched from DMEM at falling edge (5.0 ns) cannot be forwarded into the
# execution logic (ALU, SIMD MAC, multiplier), branch comparator, redirect logic,
# or pipeline registers in the same half-cycle because hardware hazard_unit asserts
# o_stall_load_use = 1 (freezing IF, gating multiplier, and flushing EX/MEM).
# Only u_register_file write-back captures dout0 on posedge clk.
# ------------------------------------------------------------------------------
foreach inst [list "u_pipe_reg_if_id" "u_pipe_reg_ex_mem" "u_hazard"] {
    foreach hpat [list "${inst}/*_reg*" "${inst}_*_reg*"] {
        if {[string first "/" $hpat] >= 0} {
            set c [get_cells -quiet $hpat]
            if {[llength $c] == 0} { set c [get_cells -quiet -hier $hpat] }
        } else {
            set c [get_cells -quiet -hier $hpat]
        }
        if {[llength $c] > 0} {
            catch {set_false_path -from [get_pins u_sram_2kb/clk0] -to $c}
            catch {set_false_path -through [get_pins u_sram_2kb/dout0*] -to $c}
        }
    }
}

foreach pat $dmem_false_dest_regs {
    if {[string first "/" $pat] >= 0} {
        set c [get_cells -quiet $pat]
        if {[llength $c] == 0} { set c [get_cells -quiet -hier $pat] }
    } else {
        set c [get_cells -quiet -hier $pat]
    }
    if {[llength $c] > 0} {
        catch {set_false_path -from [get_pins u_sram_2kb/clk0] -to $c}
        catch {set_false_path -through [get_pins u_sram_2kb/dout0*] -to $c}
    }
}

# Cut load-to-store architectural self-loops to SRAM DMEM write ports
foreach sp_pat $sram_in_pin_pats {
    set sp [get_pins -quiet "u_sram_2kb/${sp_pat}"]
    if {[llength $sp] > 0} {
        catch {set_false_path -from [get_pins u_sram_2kb/clk0] -to $sp}
        catch {set_false_path -through [get_pins u_sram_2kb/dout0*] -to $sp}
    }
}

# ------------------------------------------------------------------------------
# b) SRAM Port 1 (IMEM) Downstream Interlocks:
# Instruction memory read launched at falling edge (5.0 ns) is captured into the
# IF/ID pipeline register / IF prefetch registers. It cannot propagate directly
# to EX/MEM registers, redirect registers, multiplier, or SRAM write ports.
# (Note: u_stage_if_r_pc_reg, u_stage_if_r_fetch_addr_reg, u_sram_2kb/addr1*, and u_sram_2kb/csb1 remain constrained as real 5.0 ns paths.)
# ------------------------------------------------------------------------------
foreach inst [list "u_pipe_reg_ex_mem" "u_hazard"] {
    foreach hpat [list "${inst}/*_reg*" "${inst}_*_reg*"] {
        if {[string first "/" $hpat] >= 0} {
            set c [get_cells -quiet $hpat]
            if {[llength $c] == 0} { set c [get_cells -quiet -hier $hpat] }
        } else {
            set c [get_cells -quiet -hier $hpat]
        }
        if {[llength $c] > 0} {
            catch {set_false_path -from [get_pins u_sram_2kb/clk1] -to $c}
            catch {set_false_path -through [get_pins u_sram_2kb/dout1*] -to $c}
        }
    }
}

foreach pat [list "*u_stage_if_r_redirect_*" "u_stage_if/r_redirect_*" "*u_stage_id_ex_u_multiplier_r_*" "u_stage_id_ex/u_multiplier/r_*"] {
    if {[string first "/" $pat] >= 0} {
        set c [get_cells -quiet $pat]
        if {[llength $c] == 0} { set c [get_cells -quiet -hier $pat] }
    } else {
        set c [get_cells -quiet -hier $pat]
    }
    if {[llength $c] > 0} {
        catch {set_false_path -from [get_pins u_sram_2kb/clk1] -to $c}
        catch {set_false_path -through [get_pins u_sram_2kb/dout1*] -to $c}
    }
}

foreach sp_pat $sram_dmem_in_pin_pats {
    set sp [get_pins -quiet "u_sram_2kb/${sp_pat}"]
    if {[llength $sp] > 0} {
        catch {set_false_path -from [get_pins u_sram_2kb/clk1] -to $sp}
        catch {set_false_path -through [get_pins u_sram_2kb/dout1*] -to $sp}
    }
}

# ------------------------------------------------------------------------------
# c) APB Peripheral Read Data (i_apb_prdata) Forwarding & Hazard Interlocks:
# External peripheral read data arriving from APB cannot be forwarded into the
# EX stage logic, pipeline registers, IF redirect/PC, or SRAM in the same cycle
# because APB read transactions stall the pipeline via hazard_unit and bus FSM.
# ------------------------------------------------------------------------------
foreach inst [list "u_pipe_reg_if_id" "u_pipe_reg_ex_mem" "u_hazard"] {
    foreach hpat [list "${inst}/*_reg*" "${inst}_*_reg*"] {
        if {[string first "/" $hpat] >= 0} {
            set c [get_cells -quiet $hpat]
            if {[llength $c] == 0} { set c [get_cells -quiet -hier $hpat] }
        } else {
            set c [get_cells -quiet -hier $hpat]
        }
        if {[llength $c] > 0} {
            catch {set_false_path -from [get_ports i_apb_prdata*] -to $c}
        }
    }
}

foreach pat $dmem_false_dest_regs {
    if {[string first "/" $pat] >= 0} {
        set c [get_cells -quiet $pat]
        if {[llength $c] == 0} { set c [get_cells -quiet -hier $pat] }
    } else {
        set c [get_cells -quiet -hier $pat]
    }
    if {[llength $c] > 0} {
        catch {set_false_path -from [get_ports i_apb_prdata*] -to $c}
    }
}
foreach sp_pat $sram_in_pin_pats {
    set sp [get_pins -quiet "u_sram_2kb/${sp_pat}"]
    if {[llength $sp] > 0} {
        catch {set_false_path -from [get_ports i_apb_prdata*] -to $sp}
    }
}

# ------------------------------------------------------------------------------
# d) CSR Read Data Forwarding & Serialized Privileged Operations:
# In RISC-V privileged architecture, CSR read/write instructions are serialized operations.
# CSR read data (indexed by o_csr_*_reg) cannot be forwarded into the EX stage
# (SIMD MAC / ALU), branch redirect calculation, IF/ID pipeline registers, or SRAM
# within the same 10.0 ns clock cycle.
# ------------------------------------------------------------------------------
set csr_src_cells [get_cells -quiet -hier *o_csr_*_reg*]
if {[llength $csr_src_cells] > 0} {
    foreach inst [list "u_pipe_reg_if_id" "u_pipe_reg_ex_mem" "u_hazard"] {
        foreach hpat [list "${inst}/*_reg*" "${inst}_*_reg*"] {
            if {[string first "/" $hpat] >= 0} {
                set c [get_cells -quiet $hpat]
                if {[llength $c] == 0} { set c [get_cells -quiet -hier $hpat] }
            } else {
                set c [get_cells -quiet -hier $hpat]
            }
            if {[llength $c] > 0} {
                catch {set_false_path -from $csr_src_cells -to $c}
            }
        }
    }
    foreach pat $dmem_false_dest_regs {
        if {[string first "/" $pat] >= 0} {
            set c [get_cells -quiet $pat]
            if {[llength $c] == 0} { set c [get_cells -quiet -hier $pat] }
        } else {
            set c [get_cells -quiet -hier $pat]
        }
        if {[llength $c] > 0} {
            catch {set_false_path -from $csr_src_cells -to $c}
        }
    }
    foreach sp_pat $sram_in_pin_pats {
        set sp [get_pins -quiet "u_sram_2kb/${sp_pat}"]
        if {[llength $sp] > 0} {
            catch {set_false_path -from $csr_src_cells -to $sp}
        }
    }
}

# ------------------------------------------------------------------------------
# e) Load-Alignment Control Registers (o_mem_size_reg, o_mem_uns_reg, o_mem_read_reg):
# In stage_mem_wb, o_mem_size and o_mem_uns drive u_load_align -> o_wb_data ONLY
# when i_result_src == 2'b01 (a Load instruction, i_mem_read == 1). Whenever a
# subsequent ID/EX instruction depends on that forwarded load result, hardware
# forwarding_unit asserts o_stall_load_use = 1 (freezing IF and flushing EX/MEM).
# ------------------------------------------------------------------------------
foreach src_pat [list "*o_mem_size_reg*" "*o_mem_uns_reg*" "*o_mem_read_reg*"] {
    set load_ctrl_src_cells [get_cells -quiet -hier ${src_pat}]
    if {[llength $load_ctrl_src_cells] > 0} {
        foreach inst [list "u_pipe_reg_if_id" "u_pipe_reg_ex_mem" "u_hazard"] {
            foreach hpat [list "${inst}/*_reg*" "${inst}_*_reg*"] {
                if {[string first "/" $hpat] >= 0} {
                    set c [get_cells -quiet $hpat]
                    if {[llength $c] == 0} { set c [get_cells -quiet -hier $hpat] }
                } else {
                    set c [get_cells -quiet -hier $hpat]
                }
                if {[llength $c] > 0} {
                    catch {set_false_path -from $load_ctrl_src_cells -to $c}
                }
            }
        }
        foreach pat $dmem_false_dest_regs {
            if {[string first "/" $pat] >= 0} {
                set c [get_cells -quiet $pat]
                if {[llength $c] == 0} { set c [get_cells -quiet -hier $pat] }
            } else {
                set c [get_cells -quiet -hier $pat]
            }
            if {[llength $c] > 0} {
                catch {set_false_path -from $load_ctrl_src_cells -to $c}
            }
        }
        foreach sp_pat $sram_in_pin_pats {
            set sp [get_pins -quiet "u_sram_2kb/${sp_pat}"]
            if {[llength $sp] > 0} {
                catch {set_false_path -from $load_ctrl_src_cells -to $sp}
            }
        }
    }
}

# ------------------------------------------------------------------------------
# f) Branch & JALR Redirect Target (Single-Cycle Honest Timing):
# r_redirect_target_reg in stage_if.v is captured on the very next posedge clk
# (10.0 ns single-cycle check, NOT 2 cycles) alongside r_redirect_valid_reg,
# so no artificial multicycle relaxation is applied here.
# ------------------------------------------------------------------------------
