# Step-by-Step ASIC Implementation Guide: Cadence Genus & Innovus

Design: **`riscv_core_top`** (SkyWater 130nm with 2KB Dual-Port SRAM Macro)

---

## 1. Server Environment Preparation

### Step 1.1: Connect and Navigate to Workspace
```bash
# Connect to your Linux server (SSH or RealVNC session)
cd /path/to/riscv_project
pwd
```

### Step 1.2: Initialize Cadence Tools
```bash
# Execute your site module or environment script
module load genus innovus
# Or: source /cadence/setup_env.sh

# Verify tool availability and license
which genus
which innovus
genus -version
innovus -version
```

---

## 2. Genus Logic Synthesis Execution

### Step 2.1: Run Batch Synthesis
```bash
cd backend_flow/genus
bash run_synthesis.sh
```
*Or interactively:*
```bash
cd backend_flow/genus
genus
source run_genus.tcl
```

### Step 2.2: Verify Synthesis Outputs & Signoff Gates
Review the generated reports in `backend_flow/reports/genus/`:
1. **Timing (`report_timing.rpt`, `report_qor.rpt`):**
   - Confirm `Violating Paths = 0`, `TNS = 0.0 ps`, `WNS >= 0.0 ps`.
2. **Design Integrity (`check_design`):**
   - Confirm zero unintended blackboxes. The only expected macro cell is `sky130_sram_2kbyte_1rw1r_32x512_8` linked via `.lib`.
3. **Area (`report_area.rpt`):**
   - Verify that all core submodules (`u_stage_if`, `u_stage_id_ex`, `u_stage_mem_wb`, `u_multiplier`, `u_simd_mac`, `u_csr`, etc.) have non-zero cell counts.
4. **Handoff Files (`backend_flow/outputs/genus/`):**
   - Check that `riscv_core_top_netlist.v` and `riscv_core_top_sdc.sdc` exist and are non-empty.

**PASS Criteria to advance to Innovus:**
- `riscv_core_top_netlist.v` and `riscv_core_top_sdc.sdc` are generated without syntax errors.
- Unresolved references = 0.

---

## 3. Innovus Physical Design Execution

### Step 3.1: Run Batch Physical Design
```bash
cd backend_flow/innovus
bash run_physical_design.sh
```
*Or interactively (Recommended for viewing floorplan & routing GUI):*
```bash
cd backend_flow/innovus
innovus -stylus
source run_innovus.tcl
```

### Step 3.2: Stage-by-Stage Verification Gates
When running interactively or reviewing logs (`backend_flow/logs/innovus/`):

1. **Stage 0: Design Init (`00_init_design.tcl`)**
   - Check log for `IMPVL-346` / `IMPDB-2504`. Must have 0 unresolved empty modules.
   - Confirm `sky130_scl_9T.tlef` was loaded first.
2. **Stage 1: Floorplan & Pin Assignment (`01_floorplan.tcl`)**
   - Confirm die `1160 x 870 um` (`50 um` core margins) and `u_sram_2kb` placed at `(100, 160)` with `20 um` placement halo, `6 um` routing halo, and `met5` blockage.
   - Check `check_pin_assignment`: must return `1` with 0 unplaced pins.
3. **Stage 2: Power Planning (`02_power_plan.tcl`)**
   - Confirm power rings and stripes are created.
   - Confirm `route_special` connects all standard cell rows and SRAM macro power pins (`vccd1`, `vssd1`).
4. **Stage 3: Placement (`03_placement.tcl`)**
   - Check `placeOpt` checkpoint saved.
   - Confirm pre-CTS WNS >= 0.
5. **Stage 4: CTS (`04_cts.tcl`)**
   - Check `CCOpt` summary: clock skew, insertion delay, and sink count (~800-1200 flip-flops).
   - Ensure zero `IMPCCOPT-1135` / `2196` missing CTS cells.
6. **Stage 5: NanoRoute (`05_routing.tcl`)**
   - Confirm `#Number of fails = 0`.
7. **Stage 6: Extraction & Timing (`06_extraction_timing.tcl`)**
   - Review setup and hold timing: WNS >= 0, TNS = 0.
   - Ensure `reg2reg` paths are greater than 0 (no unconstrained clocks).
8. **Stage 7 & 8: Fillers, DRC & Signoff (`07_fillers_drc.tcl`, `08_final_reports.tcl`)**
   - Confirm `check_drc` reports 0 violations.
   - Confirm `check_connectivity` reports 0 violations.
   - Confirm final database checkpoint `outputs/innovus/checkpoints/postRoute` is saved.

---

## 4. Full-Flow Execution Notes

To run the complete **Clean RTL -> RTL Sim -> Genus -> Innovus -> Tempus STA -> GLS (8 runs) -> Power VCD** flow from scratch:
```bash
bash run_full_flow.sh
```
Hard verification gates automatically check:
1. Pre-synthesis RTL functional pass across all 4 suites (`bubble`, `ai`, `rv32im`, `system`).
2. Genus synthesis log clean (`TUI-61`/`VLOGPT-650`/`TUI-17`/`CDFG-428`/`TUI-273` absent) and netlist/SDC generated.
3. Innovus Stage 8 completion, 0 DRC/Connectivity/Antenna violations, and 0 post-route setup/hold violations.
4. Tempus OCV+CPPR+SI `timing_summary.rpt` shows `FEP=0` and non-negative WNS for Setup and Hold.
5. All 8 Xcelium SDF GLS runs pass with `SDFNET=0` and VCD power annotation achieves 100% coverage.

---

## 5. Debugging Common Issues

- **Macro placement overlap:** If `u_sram_2kb` violates core margins, adjust coordinates in `backend_flow/innovus/scripts/01_floorplan.tcl`.
- **Hold violations after CTS:** If hold slack is negative, inspect clock skew and data path min delay in `report_timing -view view_hold`.
- **Missing LEF warning:** Always verify `sky130_scl_9T.tlef` is first in `ALL_LEF_FILES`.
