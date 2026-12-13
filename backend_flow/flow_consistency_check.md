# Flow Consistency Verification Matrix: Genus to Innovus

This checklist confirms cross-tool compatibility, pin mappings, library matching, and hand-off file consistency between Cadence Genus (Synthesis) and Cadence Innovus (Physical Design).

| Check # | Verification Item | Genus Synthesis | Innovus Physical Design | Status | Evidence / Notes |
|---|---|---|---|---|---|
| **1** | **Top Module Name** | `riscv_core_top` | `riscv_core_top` | **PASS** | Defined in `rtl/core/core_top.v:9`. Matched in both flows. |
| **2** | **Gate-Level Netlist** | `write_hdl > outputs/genus/riscv_core_top_netlist.v` | `set_db init_verilog outputs/genus/riscv_core_top_netlist.v` | **PASS** | Exact relative path binding in `project_config.tcl`. |
| **3** | **SDC Hand-off** | `write_sdc > outputs/genus/riscv_core_top_sdc.sdc` | `create_constraint_mode -sdc_files outputs/genus/riscv_core_top_sdc.sdc` | **PASS** | Post-synthesis SDC with synthesized gate names fed directly into MMMC. |
| **4** | **Clock Definitions** | `create_clock -name VCLK -period 10.0 [get_ports i_clk]` | Propagated via Genus SDC through CCOpt | **PASS** | Verified from testbench `tb/tb_bubble_sort.v:53` (100 MHz). |
| **5** | **StdCell Library** | `lib/sky130_ss_1.62_125_nldm.lib` | `sky130_ss_1.62_125_nldm.lib` & `sky130_ff_1.98_0_nldm.lib` | **PASS** | Same 9-Track cell set and footprint matching. |
| **6** | **Macro Instance & Model** | `sky130_sram_2kbyte_1rw1r_32x512_8` linked via `.lib` + blackbox stub | Instanced as `u_sram_2kb`, placed & halo configured | **PASS** | Instantiation in `core_top.v:206` matches cell name in Liberty and LEF. |
| **7** | **LEF vs. LIB Cell Names** | Standard cells (`ADDFX1`, `BUFX2`, etc.) in `.lib` | Exact cells defined in `sky130_scl_9T.lef` | **PASS** | Verified cross-referencing cell names and timing units (`1ns`, `1V`, `1pF`). |
| **8** | **PG Pin Naming** | Logical connection in RTL (or implicit) | `VDD`/`VSS` for stdcells, `vccd1`/`vssd1` for SRAM | **PASS** | Explicit `connect_global_net` maps `vccd1->VDD` and `vssd1->VSS`. |
| **9** | **MMMC View Mapping** | Setup corner: `ss (1.62V, 125C)` | Setup: `ss` + `sram_tt`; Hold: `ff` + `sram_tt` | **PASS** | Documented in `mmmc.tcl` with appropriate hold/setup corner binding. |
| **10** | **Parasitic Technology** | N/A (Wireload / generic) | `qrc/qrcTechFile_RCgen` | **PASS** | Valid Cadence QRC techfile for Sky130 5-metal stack. |
| **11** | **Physical-Only Cells** | N/A | `FILL*`, `FILL_DECAP*`, `ANTENNA`, `TIEHI`, `TIELO` | **PASS** | Sourced from `lef/sky130_scl_9T_phyCells.lef`. |
| **12** | **Centralized Paths** | All paths sourced from `project_config.tcl` | All paths sourced from `project_config.tcl` | **PASS** | Zero hardcoded user/host paths. 100% portable. |

**Final Consistency Verdict: ALL 12 CHECKS PASS.**
