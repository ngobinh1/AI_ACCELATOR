# SOURCE REGISTER — Đăng Ký Nguồn Dữ Liệu Dự Án `RISCV_IOT_AIACCELATOR`

**Ngày cập nhật:** `2026-12-04`  
**Root:** `/home/ngobinh/RISCV_IOT_AIACCELATOR`

---

## 1. Bảng Đăng Ký Nguồn

| Source ID | Tier | Loại nguồn | Đường dẫn / Tên nguồn | Ngày / Phiên bản | Trạng thái | Ghi chú & Mức liên quan |
|---|---|---|---|---|---|---|
| **S001** | Tier 1 | CODE (RTL) | `rtl/defines/riscv_core_defines.vh`, `rtl/core/*.v`, `rtl/bus/apb_bridge.v`, `rtl/memory/sky130_sram_2kbyte_1rw1r_32x512_8.v` | `8355b21` + local diff (`core_top.v`, `sync_2ff.v` @ `2026-12-03 08:44`) | `VALID` | Nguồn sự thật cao nhất về hành vi phần cứng; bản hiện tại có thêm `u_sync_rst_n` |
| **S002** | Tier 1 | CODE (FW) | `firmware/{Start.S,bublesoft.c,link.ld}` + outputs `firmware.{elf,asm}`, `memfile.hex` | 2026-10-14 | `VALID` | Định nghĩa memory map 2KB (`0x0000_0000`–`0x07FF`) và firmware Bubble Sort |
| **S003** | Tier 1 | CODE (TB & Build) | `Makefile`, `tb/tb_*.v` (9 RTL TBs + 2 GLS TBs) | 2026-10-14 / 2026-12-03 | `VALID` | Đã kiểm chứng chạy lại trực tiếp trên RTL hiện tại ở `S014` |
| **S004** | Tier 1 | LOG FILES (GLS) | `gls_regression/run_gls_regression.sh`, `gls_regression/tb_gls_*.v`, `gls_regression/logs/gls_*.log` (8 logs) | 2026-12-03 | `VALID` | Bằng chứng Xcelium Post-Route GLS 100 MHz (SDF max/min) 8/8 PASS |
| **S005** | Tier 1 | DATA / REPORT (Genus) | `backend_flow/reports/genus/{report_qor,report_timing,report_area,report_power,report_gates,check_timing_intent}.rpt` | 2026-12-03 17:14 | `VALID` | Kết quả tổng hợp logic 100 MHz (`12,185` leaf insts, `0` violating paths) |
| **S006** | Tier 1 | DATA / REPORT (Innovus) | `backend_flow/reports/innovus/{report_qor_postroute,report_area_postroute,signoff_summary_100MHz,riscv_core_top_drc,riscv_core_top_conn,riscv_core_top_antenna}.rpt` | 2026-12-03 18:12–18:13 | `VALID` | Kết quả P&R 100 MHz (`18,259` insts, `564,102.161 µm²`, `WNS +0.050 ns`, `0` DRC) |
| **S007** | Tier 1 | DATA / REPORT (Tempus STA) | `signoff_sta/reports/{timing_summary,timing_summary_sram_derated,setup_late_sram_derated,all_violators,si_noise,check_timing}.rpt` | 2026-12-03 18:14 | `VALID` | Nominal PASS (`+0.028 ns`); SRAM derated `-0.023 ns` (5 FEP); 0 SI glitch |
| **S008** | Tier 1 | DATA / REPORT (Power VCD) | `signoff_power/reports/power_ai_100MHz_vcd.rpt`, `signoff_power/activity/ai_100MHz.vcd` | 2026-12-03 18:19 | `VALID` | `26.16 mW` @ 1.62V, 100% VCD annotation (`20401/20401`) |
| **S009** | Tier 1 | CONFIG / SDC | `backend_flow/{common/project_config.tcl,constraints/functional.sdc,innovus/mmmc.tcl}` | 2026-12-01–03 | `VALID` | Định nghĩa target 100 MHz, corners SS/FF + SRAM TT, floorplan 1100x850 µm |
| **S010** | Tier 1 | CONFIG / OUTPUTS (OpenLane2) | `config.json`, `riscv_core_top.sdc`, `runs/phase8_pnr_signoff/final/{gds,def}/` | 2026-10-14 (`8355b21`) | `VALID` (mốc `8355b21`) | Luồng OpenLane2 (`12.0 ns`, `sky130_fd_sc_hd`), GDS 38 MB, DEF 23 MB |
| **S011** | Tier 2 | PRIMARY DOCS (Spec & Summary) | `SPEC.md`, `README.md`, `PROJECT_PHASES_SUMMARY.md` | 2026-10-14 (`8355b21`) | `CONFLICTED` | Chuẩn cho mốc `8355b21`, nhưng thiếu `u_sync_rst_n`, có sai lệch số cell Yosys vs post-route OpenLane2 |
| **S012** | Tier 2 | SECONDARY DOCS (Phase Plans & Audits) | `PHASE1_PLAN.md`..`PHASE8_PLAN.md`, `OPTIMIZATION_PLAN(PHASE_1_4).md`, `bao_cao_kiem_toan_riscv_mcu(PHASE_4).md`, `ke_hoach_thuc_thi_dong_kin_riscv_mcu(PHASE_5_8).md` | 2026-09-24..10-14 | `VALID` (lịch sử) | Nguồn bối cảnh phát triển 8 pha và đóng kín 7 lỗi P0 |
| **S013** | Tier 2 | FLOW DOCS (Backend Audit) | `backend_flow/{README.md,project_analysis.md,missing_requirements.md,flow_consistency_check.md,run_guide.md}` | 2026-12-01–03 | `VALID` | Tài liệu kiểm toán và hướng dẫn luồng Genus–Innovus |
| **S014** | Tier 1 | LOG FILES (Re-run 2026-12-04) | Kết quả chạy trực tiếp `make lint` (Verilator 5.024) & `make sim-all` (`report_project/sim_all_20261204.log`) | 2026-12-04 18:26 | `VALID` | Bằng chứng kiểm chứng RTL mới nhất trên bản RTL có `u_sync_rst_n` |
| **S015** | Tier 1 | DATA / REPORT (OpenLane2 Tier-1) | `runs/phase8_pnr_signoff/{06-yosys-synthesis/reports/stat.rpt,42-openroad-detailedrouting/or_metrics_out.json,50-openroad-fillinsertion/or_metrics_out.json,53-openroad-stapostpnr/summary.rpt,53-openroad-stapostpnr/nom_tt_025C_1v80/power.rpt,54-openroad-irdropreport/or_metrics_out.json}` | 2026-10-14 (`8355b21`) | `VALID` (mốc `8355b21`) | Số liệu gốc OpenLane2 / OpenROAD / Yosys cho Luồng A |

---

## 2. Xung Đột Dữ Liệu & Nguồn (`SOURCE_CONFLICT` / `DATA_CONFLICT`)

| Conflict ID | Source A | Source B | Giá trị xung đột | Nguyên nhân & Cách xử lý trong báo cáo |
|---|---|---|---|---|
| **DC-01** | `S011` (`PROJECT_PHASES_SUMMARY.md:185-186`) | `S015` (`06-yosys-synthesis/reports/stat.rpt:15` & `42-openroad-detailedrouting/or_metrics_out.json`) | `11,485` stdcells / `140,901 µm²` vs `29,508` instances (`167,010 µm²` stdcell area sau route) | `11,485` là số cell **sau Yosys synthesis** (`stat.rpt`); sau PnR cộng thêm `15,831` tap cells, `527` antenna cells, buffers CTS/timing repair nên thành `29,507` stdcells + `1` macro (`167,010 µm²`). Báo cáo ghi rõ cả 2 mốc pre-PnR và post-route. |
| **DC-02** | `S011` (`README.md:190-196`, `PROJECT_PHASES_SUMMARY.md:180-182`) | `S014` (`sim_all_20261204.log`) | Bubble Sort `470` cyc (`CPI=1.366`), AI `22` cyc (`14.55x`) vs `472` cyc (`CPI=1.372`), AI `24` cyc (`13.33x`) | Do `core_top.v:194-200` thêm `u_sync_rst_n` (2-FF reset synchronizer) làm trễ giải phóng reset nội bộ đúng `+2` chu kỳ clock. Báo cáo dùng số liệu chạy lại ngày `2026-12-04` làm chuẩn RTL hiện tại và giải thích rõ `+2` chu kỳ đồng bộ reset. |
| **DC-03** | `S011` (`SPEC.md`) | `S001` (`rtl/core/core_top.v:194-200`) | `SPEC.md` mô tả reset nối thẳng vs RTL thực tế có `u_sync_rst_n` | Ghi nhận `SPEC.md` cần cập nhật mục Reset Synchronizer; mô tả đúng RTL thực tế (`S001`). |
| **DC-04** | `S015` (`53-openroad-stapostpnr/summary.rpt`) | `S011` (`PROJECT_PHASES_SUMMARY.md:190`) | `nom_tt_025C_1v80` Hold `+0.1032 ns` (0 vio) nhưng Overall SS/FF có `11` hold vio (`-0.5159 ns`) & Setup TT `-8.3878 ns` trên target `12.0 ns` | `PROJECT_PHASES_SUMMARY.md` trích corner `nom_tt_025C_1v80` (`Fmax = 49.04 MHz`, Hold `+0.1032 ns`). Báo cáo trình bày đầy đủ cả góc TT và toàn cảnh multi-corner trong bảng OpenLane2. |
