# Project Analysis Report: RISC-V 32-bit IoT/AI Core with 2KB Dual-Port SRAM

## 1. Project Overview
- **Project Name:** `riscv_core_top` (RISC-V 32-bit IoT / AI Accelerator Core)
- **Architecture:** 3-Stage Decoupled Elastic Pipeline with Full Data Forwarding (`Stage 1: IF`, `Stage 2: ID/EX`, `Stage 3: MEM/WB`).
- **Supported ISA:**
  - `RV32I`: Base Integer 32-bit Instruction Set.
  - `RV32M`: Hardware multiplication & division support (`booth_multiplier_32b.v`).
  - `RV32C`: 16-bit Compressed Instructions decompression (`rvc_decompressor.v`).
  - `Zicsr`: Control and Status Registers (`CSR_Unit` in `csr.v`).
  - `Custom Packed SIMD`: 4x INT8 Dot-Product accelerator instruction `smdot.i8` (`simd_mac_unit.v`).
- **External Bus Interface:** APB 3/4 Master (`apb_bridge.v`).
- **Embedded Memory:** 2KB Dual-Port (1RW1R) SRAM macro (`sky130_sram_2kbyte_1rw1r_32x512_8`).
- **Target Technology:** SkyWater 130nm (`sky130`), 9-Track High-Density Standard Cells (`sky130_scl_9T`).

---

## 2. Directory Structure Inventory
```text
A:\Tor Browser\riscv_project/
├── backend_flow/             # [NEW] ASIC Synthesis & Physical Design Flow
│   ├── common/               # Shared project & environment Tcl configurations
│   ├── constraints/          # Timing constraints (SDC)
│   ├── genus/                # Cadence Genus logic synthesis scripts
│   ├── innovus/              # Cadence Innovus physical design scripts
│   ├── logs/                 # Tool run logs (genus / innovus)
│   ├── outputs/              # Exported netlists, SDCs, SPEF, DEF
│   └── reports/              # QoR, timing, area, power, DRC reports
├── firmware/                 # C / ASM firmware, linker script, memfile.hex
├── lef/                      # Technology, standard cell, physical, and macro LEFs
│   ├── sky130_scl_9T.tlef                     # Tech LEF (5 routing metals)
│   ├── sky130_scl_9T.lef                      # Standard Cell LEF
│   ├── sky130_scl_9T_phyCells.lef             # Fillers, Decaps, Antenna, Tie cells
│   └── sky130_sram_2kbyte_1rw1r_32x512_8.lef  # [RETRIEVED] SRAM Macro LEF
├── lib/                      # Liberty (.lib) timing models
│   ├── sky130_ss_1.62_125_nldm.lib            # Slow-Slow worst-case setup corner
│   ├── sky130_tt_1.8_25_nldm.lib              # Typical-Typical nominal corner
│   ├── sky130_ff_1.98_0_nldm.lib              # Fast-Fast best-case hold corner
│   └── sky130_sram_2kbyte_1rw1r_32x512_8_TT_1p8V_25C.lib # [RETRIEVED] SRAM Macro Liberty
├── qrc/                      # Parasitic extraction techfiles
│   └── qrcTechFile_RCgen                      # Cadence QRC extraction binary techfile
├── rtl/                      # RTL Source code
│   ├── bus/                  # apb_bridge.v
│   ├── core/                 # 21 core pipeline modules + riscv_core_top.v
│   ├── defines/              # riscv_core_defines.vh
│   └── memory/               # sky130_sram_2kbyte_1rw1r_32x512_8.v (simulation behavioral)
├── sram/                     # [RETRIEVED] Full OpenRAM macro package
│   └── sky130_sram_2kbyte_1rw1r_32x512_8/     # GDS, LEF, LIB, SPICE, HTML datasheet
├── tb/                       # 9 SystemVerilog/Verilog regression testbenches
└── Makefile                  # Existing firmware, simulation & Verilator lint makefile
```

---

## 3. Top Module & Module Hierarchy
- **Top Module Name:** `riscv_core_top`
- **Top Source File:** `rtl/core/core_top.v`
- **Top-Level Port List:**
  - Clock: `i_clk`
  - Reset: `i_rst_n` (Active-low asynchronous reset)
  - Interrupts: `i_ext_irq`, `i_timer_irq`
  - APB Master: `o_apb_paddr[31:0]`, `o_apb_pwrite`, `o_apb_pstrb[3:0]`, `o_apb_psel`, `o_apb_penable`, `o_apb_pwdata[31:0]`, `i_apb_prdata[31:0]`, `i_apb_pready`, `i_apb_pslverr`
  - Power Pins (gated by `` `ifdef USE_POWER_PINS ``): `vccd1`, `vssd1`

### Module Hierarchy Tree:
```text
riscv_core_top (rtl/core/core_top.v)
├── be_gen u_id_be_gen (rtl/core/be_gen.v)
├── st_align u_id_st_align (rtl/core/st_align.v)
├── sky130_sram_2kbyte_1rw1r_32x512_8 u_sram_2kb (Hard Macro Instance)
├── apb_bridge u_apb_bridge (rtl/bus/apb_bridge.v)
├── stage_if u_stage_if (rtl/core/stage_if.v)
│   └── rvc_decompressor u_rvc_dec (rtl/core/rvc_decompressor.v)
├── pipe_reg_if_id u_pipe_reg_if_id (rtl/core/pipe_reg_if_id.v)
├── forwarding_unit u_fwd (rtl/core/forwarding_unit.v)
├── stage_id_ex u_stage_id_ex (rtl/core/stage_id_ex.v)
│   ├── instruction_decoder u_decoder (rtl/core/instruction_decoder.v)
│   ├── imm_gen u_imm_gen (rtl/core/imm_gen.v)
│   ├── register_file u_register_file (rtl/core/register_file.v)
│   ├── alu u_alu (rtl/core/alu.v)
│   ├── booth_multiplier_32b u_multiplier (rtl/core/booth_multiplier_32b.v)
│   ├── simd_mac_unit u_simd_mac (rtl/core/simd_mac_unit.v)
│   └── branch_comparator u_branch_comp (rtl/core/branch_comparator.v)
├── pipe_reg_ex_mem u_pipe_reg_ex_mem (rtl/core/pipe_reg_ex_mem.v)
├── stage_mem_wb u_stage_mem_wb (rtl/core/stage_mem_wb.v)
│   ├── be_gen u_be_gen (rtl/core/be_gen.v)
│   ├── st_align u_st_align (rtl/core/st_align.v)
│   └── load_align u_load_align (rtl/core/load_align.v)
├── hazard_unit u_hazard (rtl/core/hazard_unit.v)
├── sync_2ff u_sync_ext_irq (rtl/core/sync_2ff.v)
├── sync_2ff u_sync_timer_irq (rtl/core/sync_2ff.v)
└── CSR_Unit u_csr (rtl/core/csr.v)
```
*Note: In `rtl/core/csr.v`, the module name is `CSR_Unit`, and in `core_top.v` it is instantiated as `CSR_Unit u_csr`. This matches perfectly.*

---

## 4. RTL Synthesis Order & Search Paths
- **Include Directories:**
  - `rtl/defines` (contains `riscv_core_defines.vh`)
  - `rtl/core`
  - `rtl/bus`
- **Ordered HDL File List for Genus:**
  1. `rtl/bus/apb_bridge.v`
  2. `rtl/core/be_gen.v`
  3. `rtl/core/st_align.v`
  4. `rtl/core/load_align.v`
  5. `rtl/core/imm_gen.v`
  6. `rtl/core/instruction_decoder.v`
  7. `rtl/core/branch_comparator.v`
  8. `rtl/core/alu.v`
  9. `rtl/core/booth_multiplier_32b.v`
  10. `rtl/core/simd_mac_unit.v`
  11. `rtl/core/register_file.v`
  12. `rtl/core/rvc_decompressor.v`
  13. `rtl/core/sync_2ff.v`
  14. `rtl/core/csr.v`
  15. `rtl/core/forwarding_unit.v`
  16. `rtl/core/hazard_unit.v`
  17. `rtl/core/stage_if.v`
  18. `rtl/core/pipe_reg_if_id.v`
  19. `rtl/core/stage_id_ex.v`
  20. `rtl/core/pipe_reg_ex_mem.v`
  21. `rtl/core/stage_mem_wb.v`
  22. `backend_flow/genus/scripts/sky130_sram_blackbox.v` (Blackbox interface stub for Genus)
  23. `rtl/core/core_top.v` (Top module)

---

## 5. Clock and Reset Architecture
- **Clock Domain:** Single primary clock domain driven by `i_clk`.
  - In simulation testbenches (`tb/tb_bubble_sort.v:53`), `i_clk` toggles with `#5 ns` high / `#5 ns` low -> **100 MHz target frequency (10.0 ns period)**.
- **Reset Architecture:**
  - `i_rst_n`: Asynchronous active-low reset.
  - Reset synchronizers: Two 2-flip-flop synchronizers (`sync_2ff.v`) synchronize asynchronous external interrupts (`i_ext_irq`, `i_timer_irq`) to `i_clk`.
- **Memory Clocks:**
  - Dual-port SRAM `u_sram_2kb` uses `clk0 = i_clk` (Port 0: RW Data Memory) and `clk1 = i_clk` (Port 1: RO Instruction Fetch). Both synchronous to `i_clk`.

---

## 6. Memory and Hard Macro Collateral
- **Macro Cell Name:** `sky130_sram_2kbyte_1rw1r_32x512_8`
- **Origin:** OpenRAM compiler for SkyWater 130nm (`https://github.com/VLSIDA/sky130_sram_macros`).
- **Physical Dimensions:**
  - Width: `683.10 µm`
  - Height: `416.54 µm`
  - Total Macro Area: `~0.285 mm²` (284,519 µm²)
- **Pin Layer Distribution:**
  - Address / Control pins (`clk0`, `clk1`, `csb0`, `csb1`, `web0`, `addr0`, `addr1`, `wmask0`): `met3` / `met4`
  - Data pins (`din0`, `dout0`, `dout1`): `met4`
  - Power / Ground pins (`vccd1`, `vssd1`): `met3` / `met4`
- **Liberty (.lib):**
  - `lib/sky130_sram_2kbyte_1rw1r_32x512_8_TT_1p8V_25C.lib` (Nominal 1.8V, 25°C).
  - Delay model: `table_lookup` (NLDM), time unit `1ns`, voltage unit `1V`, cap unit `1pF`. Perfectly matched with standard cell library units.
- **GDS Layout:**
  - `sram/sky130_sram_2kbyte_1rw1r_32x512_8/sky130_sram_2kbyte_1rw1r_32x512_8.gds` (14.7 MB) available for GDS streamout merge.

---

## 7. Technology Files Inventory & Analysis
### LEF Files:
1. `lef/sky130_scl_9T.tlef`:
   - LEF Version 5.7, Manufacturing grid 0.005 µm.
   - Core site: `CoreSite` (`0.46 µm` width x `4.14 µm` height).
   - 5 Routing Metal Layers:
     - `met1`: Horizontal, Pitch 0.46 µm, MinWidth 0.14 µm
     - `met2`: Vertical, Pitch 0.46 µm, MinWidth 0.14 µm
     - `met3`: Horizontal, Pitch 0.69 µm, MinWidth 0.30 µm
     - `met4`: Vertical, Pitch 0.69 µm, MinWidth 0.30 µm
     - `met5`: Horizontal, Pitch 3.22 µm, MinWidth 1.60 µm
   - *Strict Ordering Rule for Innovus:* `sky130_scl_9T.tlef` **must** be loaded first!
2. `lef/sky130_scl_9T.lef`: Standard cell library LEF with geometry and pin definitions.
3. `lef/sky130_scl_9T_phyCells.lef`: Physical-only cells:
   - Fillers: `FILL64`, `FILL32`, `FILL16`, `FILL8`, `FILL4`, `FILL2`, `FILL1`
   - Decaps: `FILL_DECAP16`, `FILL_DECAP8`
   - Antenna: `ANTENNA`
   - Tie cells: `TIEHI`, `TIELO`
4. `lef/sky130_sram_2kbyte_1rw1r_32x512_8.lef`: Macro LEF for the 2KB SRAM.

### LIB Files:
1. `lib/sky130_ss_1.62_125_nldm.lib`: Slow-Slow (1.62V, 125°C) -> Worst-case setup analysis.
2. `lib/sky130_tt_1.8_25_nldm.lib`: Typical-Typical (1.80V, 25°C) -> Nominal conditions.
3. `lib/sky130_ff_1.98_0_nldm.lib`: Fast-Fast (1.98V, 0°C) -> Best-case hold analysis.
4. `lib/sky130_sram_2kbyte_1rw1r_32x512_8_TT_1p8V_25C.lib`: Macro Liberty (1.80V, 25°C).

### QRC Technology File:
- `qrc/qrcTechFile_RCgen`: Cadence QRC binary extraction techfile (1.43 MB) for SkyWater 130nm.

---

## 8. SDC and Timing Constraints Assessment
- **Existing SDC:** No `.sdc` existed in the root repository.
- **Reference Clock:** Testbench operates with a 10.0 ns cycle (100 MHz).
- **Target Constraints (`functional.sdc`):**
  - Clock: `create_clock -name VCLK -period 10.0 [get_ports i_clk]`
  - Clock Uncertainty: `0.20 ns` setup, `0.05 ns` hold
  - Clock Transition: `0.10 ns`
  - Input Delay: `2.0 ns` (20% of cycle) for data inputs (`i_apb_prdata`, `i_apb_pready`, `i_apb_pslverr`)
  - Output Delay: `2.0 ns` (20% of cycle) for data outputs (`o_apb_paddr`, `o_apb_pwrite`, `o_apb_pstrb`, `o_apb_psel`, `o_apb_penable`, `o_apb_pwdata`)
  - False Paths: `i_rst_n` (asynchronous reset), `i_ext_irq`, `i_timer_irq` (internally synchronized via 2-FF synchronizers).

---

## 9. Synthesis & Physical Design Readiness Rating
- **Synthesis Readiness:** **READY (95%)**
  - All RTL files verified and consistent.
  - Worst-case standard cell Liberty and SRAM Liberty available.
  - Top module and clock port identified.
  - Blackbox stub for SRAM prepared to prevent gate explosion.
- **Physical Design Readiness:** **READY (90%)**
  - Strict LEF order verified (`.tlef` -> `.lef` -> `_phyCells.lef` -> macro `.lef`).
  - MMMC view definitions mapped.
  - QRC extraction techfile verified.
  - Floorplan dimensions must account for large SRAM macro (`683.1 x 416.54 µm`).
