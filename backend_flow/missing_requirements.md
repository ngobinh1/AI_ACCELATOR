# Missing Requirements & Risk Assessment

This document tracks all design parameters, files, and environment requirements, categorizing them into **BLOCKING**, **WARNING**, and **OPTIONAL**.

---

## 1. BLOCKING (Must be resolved before executing tool jobs on server)

| Item | Description | Impact | Action Required |
|---|---|---|---|
| **Server Tool Environment** | Cadence Genus and Innovus licenses and executables (`genus`, `innovus`) on the execution server. | Cannot run synthesis or P&R jobs without active licenses and shell paths. | User to provide or confirm shell setup command (e.g., `module load genus innovus` or `source <env.sh>`) on the remote server when ready. |
| **Clock Period Confirmation** | Baseline clock period of `10.0 ns` (100 MHz) is derived from testbench `tb/tb_bubble_sort.v:53`. | Affects synthesis timing optimization and slack signoff. | User to confirm if 100 MHz is the desired target frequency or if a different target (e.g., 50 MHz or 125 MHz) is required. |

*Note: There are zero blocking file/collateral items in the workspace! All RTL, LEF, LIB, QRC, and SRAM macro collateral have been retrieved and verified.*

---

## 2. WARNING (Can proceed, but implementation risk must be managed)

| Item | Description | Impact | Mitigation Strategy |
|---|---|---|---|
| **SRAM Single-Corner Liberty** | OpenRAM only provides `sky130_sram_2kbyte_1rw1r_32x512_8_TT_1p8V_25C.lib`. No `SS_1.62_125` or `FF_1.98_0` libraries exist. | Genus worst-case setup synthesis (`ss`) and Innovus MMMC corners must link standard cells with `ss`/`ff` but SRAM with `TT`. | In MMMC, bind `sram_TT` to both setup and hold library sets, and apply extra timing margin/uncertainty (`0.3 ns`) across SRAM interface paths. |
| **Macro Size & Floorplan Aspect** | SRAM macro measures `683.1 µm x 416.54 µm` (~0.285 mm²). | Standard core utilization formula (e.g. 70%) would fail if the core box is smaller than the macro. | Explicit core dimensions (e.g. Die `1100 µm x 800 µm`, Core `1000 µm x 700 µm`) must be used instead of simple utilization-based sizing. |
| **Power Pin Aliasing** | Standard cells use `VDD` and `VSS`. SRAM macro uses `vccd1` and `vssd1`. | Disconnected power pins on SRAM macro causing LVS/DRC open faults. | Explicit `connect_global_net VDD -type pg_pin -pin_base_name vccd1 -all` and `connect_global_net VSS -type pg_pin -pin_base_name vssd1 -all` in Innovus power script. |
| **Tapcell / Endcap Cells** | `sky130_scl_9T_phyCells.lef` contains `FILL*`, `FILL_DECAP*`, `ANTENNA`, `TIEHI`, `TIELO`, but lacks dedicated well-tap (`tapcell`) macros. | DRC well-tap distance violations if PDK requires periodic well ties. | Documented in floorplan/placement scripts. If tapcell insertion is bypassed, well tap rule DRC check must be audited. |

---

## 3. OPTIONAL (Improvements for enhanced flow quality)

| Item | Description | Benefit | Status |
|---|---|---|---|
| **GDS Streamout Merge** | Full GDS layout `sky130_sram_2kbyte_1rw1r_32x512_8.gds` (14.7 MB) is downloaded. | Enables final tapeout GDS streamout and Calibre DRC/LVS. | Stored in `sram/sky130_sram_2kbyte_1rw1r_32x512_8/`. |
| **Scan Chain Insertion (DFT)** | No DFT scan chains currently specified in RTL. | Required only if manufacturing test coverage is needed. | Bypassed for current ASIC prototype flow. |
| **UPF / Low-Power Intent** | Single power domain design (`VDD = 1.8V`). | Multi-voltage power gating / retention not needed. | Single domain flow implemented. |
