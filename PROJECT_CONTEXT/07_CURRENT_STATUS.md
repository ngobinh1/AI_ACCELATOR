# 07_CURRENT_STATUS — Trạng Thái Hiện Tại & Bàn Giao

**Thời điểm cập nhật:** `2026-12-13 08:10 (+07:00)`  
**Nhánh Git:** `main` (`8355b21`, đồng bộ `origin/main` ở mốc Phase 8 `Oct 14, 2026`)

## 1. Trạng thái Git & Thay đổi chưa commit (`CONFIRMED`)

- **Đã sửa (Modified RTL — 5 tệp so với `8355b21`):**
  - `rtl/core/sync_2ff.v` (`18-19`) — Thêm `keep = "true"` cho `r_meta` và `r_sync`.
  - `rtl/core/core_top.v` (`118, 195-201, 232-547`) — Thêm `u_sync_rst_n` (`w_rst_n_sync`) cho 9 sub-module tuần tự và kết nối bus `w_fwd_data` từ `u_stage_mem_wb.o_fwd_data` về `u_stage_id_ex`.
  - `rtl/core/stage_mem_wb.v` (`53, 111`) — Thêm `o_fwd_data` (loại `load_align`, giữ `o_wb_data` cho Register File).
  - `rtl/core/booth_multiplier_32b.v` (`110-114`) — Tại `S_DONE` chuyển vô điều kiện về `S_IDLE`, ngăn tái kích hoạt ảo.
  - `rtl/core/stage_if.v` (`62-83, 136-172, 207, 256-291`) — Chọn `r_redirect_target` theo `i_jalr_en`, RVC Decompressor Bypass, pre-mux immediate + bộ cộng `w_if_fnext_raw` song song, tách block payload `r_fifo_data`.
- **Chưa theo dõi (Untracked) thuộc luồng Cadence Phase 9 & tài liệu:**
  - `PHASE9_PLAN.md`, `run_full_flow.sh`, `view_layout.sh`, `backend_flow/`, `gls_regression/`, `signoff_sta/`, `signoff_power/`, `sram/`, `lef/`, `lib/`, `qrc/`, `tb/tb_gls_100MHz.v`, `tb/tb_gls_ai_benchmark.v`, `runs.zip`, `xcelium.d/`, `run.txt`, `riscv_core_top_postroute.sdf.X`, `rc_corner_nominal.missing_nets.rpt`, `voltus_power_missing_netnames.rpt`, `PROJECT_CONTEXT/`, `report_project/`.

## 2. Tổng hợp những gì đã hoàn thành vs còn tồn đọng

| Hạng mục | Trạng thái | Bằng chứng gần nhất | Ghi chú |
|---|---|---|---|
| **RTL Core Phase 9 (RV32IMC_Zicsr + `smdot.i8`)** | Đã triển khai 5 bản sửa RTL hậu Phase 8 | `git diff HEAD -- rtl/` | Tối ưu timing 100 MHz & an toàn bộ nhân/reset |
| **Verilator Lint (`make lint`)** | **PASS (`OBSERVED` `2026-12-13`)** | Verilator `5.024` (`24 modules`, `0.066 s`) | **0 lỗi, 0 cảnh báo** trên bản RTL 5 tệp sửa đổi |
| **QuestaSim RTL Regression (`make sim-all`)** | **9/9 PASS (`OBSERVED` `2026-12-13`)** | Chạy trực tiếp (`2026-12-13`, `9,505 ns`) | `216` directed assertions + `2` benchmarks PASS (`tb_bubble_sort`: `472` cyc / `CPI 1.372`; `tb_ai_benchmark`: `24` cyc / `13.33x`) |
| **OpenLane2 PnR (`runs/phase8_pnr_signoff`)** | Đã hoàn thành cho RTL Phase 8 (`8355b21`) | `runs/phase8_pnr_signoff/final/gds/riscv_core_top.gds` | Đạt `49.04 MHz` TT (`summary.rpt` có `11` hold / `7,124` setup vio multi-corner), không chạy lại cho RTL Phase 9 |
| **Cadence Genus + Innovus 100 MHz (Phase 9)** | Đã chạy ngày `2026-12-12`–`2026-12-13` | `backend_flow/reports/genus/report_qor.rpt`, `backend_flow/reports/innovus/*.rpt` | Genus `12,161` cells (`62` ICGs); Innovus Die `0.8715 mm²`, `16,393` insts, Setup `+0.069 ns`, Hold `+0.121 ns`, `0` DRC/Conn/Ant |
| **Cadence Tempus Signoff STA (Phase 9)** | **Nominal & SRAM-derated PASS (`FEP = 0`)** | `signoff_sta/reports/timing_summary*.rpt` (`2026-12-13`) | Nominal Setup **`+0.050 ns`**, Hold **`+0.064 ns`** (`reg2reg +0.121 ns`); SRAM +10% derated **`+0.040 ns` (`FEP = 0`)**; `0` SI glitch; `0` `max_fanout` |
| **Cadence Xcelium GLS (100 MHz, SDF max/min)** | **8/8 PASS** (`2026-12-13`) | `gls_regression/logs/gls_*.log` | `bubble` (`414` cyc), `ai` (`23` cyc), `rv32im` (`22/22`, `217` cyc), `system` (`8/8`, `135` cyc) |
| **Cadence Power Signoff (VCD AI 100 MHz)** | Hoàn thành (`2026-12-13`) | `signoff_power/reports/power_ai_100MHz_vcd.rpt`, `innovus_power_20261213_002731.log` | **`22.79 mW`** @ `1.62 V`, log xác nhận `18535/18535 = 100%` VCD coverage |
| **Foundry-ready GDSII Merge (Cadence)** | **CHƯA ĐẦY ĐỦ** | `backend_flow/reports/innovus/signoff_summary_100MHz.rpt:18-19` | Cần cung cấp `sky130_scl_9T.gds` (`40.68 MB` GDS hiện dùng LEF abstract cho stdcells) |
| **Tài liệu `PHASE9_PLAN.md`, `SPEC.md`, `README.md`, `PROJECT_PHASES_SUMMARY.md`** | **ĐÃ ĐỒNG BỘ (`2026-12-13`)** | `PHASE9_PLAN.md`, `SPEC.md` (V3.2.0), `README.md`, `PROJECT_PHASES_SUMMARY.md` | Đồng bộ đủ 5 thay đổi RTL, kết quả `make sim-all` & signoff `2026-12-13` |
| **Báo cáo Đồ án (`report_project/`)** | Snapshot cũ (`2026-12-04`) | `report_project/REPORT/REPORT_FINAL.md` | Chưa cập nhật thêm 3 file RTL mới và số liệu signoff `2026-12-13` (giữ nguyên theo khóa `2026-12-04`) |

## 3. Hành động tiếp theo đề xuất

1. Cung cấp `sky130_scl_9T.gds` và stream map để merge đầy đủ stdcell GDS trước khi đóng băng tapeout GDSII trên nhánh Cadence (`ISS-05`).
2. Giải trình rõ các DRV còn lại của OpenRAM (`max_transition = 0.040 ns` vs `0.052–0.071 ns` thực tế và `min_capacitance` trên chân `QN` bỏ trống, `ISS-04`) trong hồ sơ tapeout; cân nhắc cập nhật `report_project/` nếu cần phát hành báo cáo đồ án mới (`ISS-10`).
3. Cập nhật `.gitignore` (loại trừ `sim/work/`, `xcelium.d/`, `runs.zip`, `*.wlf`, `*.sdf.X`) và commit các thay đổi Phase 9 (`rtl/`, `PHASE9_PLAN.md`, `SPEC.md`, `README.md`, `PROJECT_PHASES_SUMMARY.md`, `backend_flow/`, `gls_regression/`, `signoff_sta/`, `signoff_power/`, `run_full_flow.sh`).
