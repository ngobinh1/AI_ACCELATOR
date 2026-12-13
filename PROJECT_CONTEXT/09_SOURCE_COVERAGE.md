# 09_SOURCE_COVERAGE — Phạm Vi Quét & Bằng Chứng Nguồn

- **Thời điểm quét:** `2026-12-13 08:10 (+07:00)` (`REFRESH` sau khi đối chiếu RTL Phase 9 vs Phase 8 `8355b21`, chạy `make lint`/`make sim-all` và đồng bộ `PHASE9_PLAN.md`, `SPEC.md`, `README.md`, `PROJECT_PHASES_SUMMARY.md`)
- **Thư mục gốc (Root):** `/home/ngobinh/RISCV_IOT_AIACCELATOR`
- **Git trạng thái:** Có `.git/`, nhánh `main`, HEAD `8355b21` (đồng bộ `origin/main` `https://github.com/ngobinh1/AI_ACCELATOR.git`); phát hiện 5 tệp RTL thay đổi qua `git diff HEAD -- rtl/` và `git ls-remote origin`.
- **Loại dự án phát hiện:** Mixed Hardware RTL (`Verilog-2001`), Embedded Firmware (`RISC-V RV32IC_Zicsr`), Verification (`QuestaSim`/`Verilator`/`Xcelium`), ASIC Physical Design (`OpenLane2` & `Cadence Genus/Innovus/Tempus`).

## 1. Vùng đã kiểm kê và đọc sâu (`Deeply Inspected`)

| Khu vực / Tệp | Mức độ kiểm tra | Vai trò |
|---|---|---|
| `README.md`, `PROJECT_PHASES_SUMMARY.md`, `PHASE8_PLAN.md`, `PHASE9_PLAN.md`, `Makefile`, `config.json`, `riscv_core_top.sdc`, `run_full_flow.sh` | Đọc đầy đủ | Tổng quan dự án, tiến trình Phases 1–9, quy trình build/sim RTL, OpenLane2 & master flow 6 bước |
| `SPEC.md` | Đọc đầy đủ các phần cập nhật (Thông tin tài liệu, Chương 1, Chương 2, Mục 3.1/3.8/3.12/3.16/3.19, Chương 4) | Đặc tả kiến trúc RTL V3.2.0 (đồng bộ 5 thay đổi RTL Phase 9, `218` test points, GLS & 2 luồng ASIC) |
| `rtl/` (toàn bộ 24 tệp + đọc lại `git diff HEAD -- rtl/` cho `booth_multiplier_32b.v`, `core_top.v`, `stage_if.v`, `stage_mem_wb.v`, `sync_2ff.v`, `forwarding_unit.v`) | Đọc đầy đủ 100% | Định nghĩa toàn bộ vi kiến trúc, đường ống 3 tầng và các nâng cấp Phase 9 |
| `firmware/Start.S`, `firmware/bublesoft.c`, `firmware/link.ld` | Đọc đầy đủ | Khởi động, linker map 2KB và firmware mẫu Bubble Sort |
| `tb/tb_gls_100MHz.v`, `tb/tb_gls_ai_benchmark.v`, `gls_regression/run_gls_regression.sh`, `gls_regression/logs/gls_*.log` | Đọc đầy đủ TB & trích xuất kết quả toàn bộ 8 log GLS | Kiểm chứng Post-Route GLS 100 MHz trên Xcelium |
| `backend_flow/README.md`, `flow_consistency_check.md`, `missing_requirements.md`, `common/project_config.tcl`, `constraints/functional.sdc`, `constraints/synth_overconstrain.sdc`, `innovus/scripts/01_floorplan.tcl` | Đọc đầy đủ | Cấu hình compact die `1050 × 830 µm`, over-constraint `+1.20 ns`, false-path constraints và checklist Genus–Innovus |
| `runs/phase8_pnr_signoff/{06-yosys-synthesis/reports/stat.rpt,42-openroad-detailedrouting/or_metrics_out.json,53-openroad-stapostpnr/summary.rpt,53-openroad-stapostpnr/nom_tt_025C_1v80/power.rpt,54-openroad-irdropreport/or_metrics_out.json}` | Đọc đầy đủ các tệp báo cáo chính | Kiểm chứng chéo số liệu OpenLane2 (`11,485` vs `29,508`, multi-corner STA, IR drop, power) |
| `backend_flow/reports/genus/{report_qor.rpt,report_clock_gating.rpt}`, `backend_flow/reports/innovus/{report_qor_postroute.rpt,report_area_postroute.rpt,report_timing_postroute*.rpt,signoff_summary_100MHz.rpt,riscv_core_top_*.rpt}` (`2026-12-12/13`) | Đọc đầy đủ (60 dòng đầu timing) | Số liệu QoR, ICG (`62`), diện tích, post-route timing, DRC/Conn/Ant và deliverables `2026-12-13` |
| `signoff_sta/reports/{timing_summary.rpt,timing_summary_sram_derated.rpt,si_noise.rpt,check_timing.rpt,analysis_summary.rpt}`, `all_violators.rpt` (1–60), `setup_late_*.rpt` (1–80), `signoff_power/{reports/power_ai_100MHz_vcd.rpt,logs/innovus_power_20261213_002731.log}` | Đọc phần tóm tắt & đầu tệp chi tiết (`2026-12-13`) | Số liệu STA nominal (`+0.050 ns`), STA derated SRAM (`+0.040 ns`), SI noise, DRV và công suất VCD (`22.79 mW`, `100%` log coverage) |
| `report_project/{SPEC/SPEC_LOCKED.md,SPEC/REPORT_SPEC.md,SOURCES/SOURCE_REGISTER.md,EVIDENCE/EVIDENCE_MATRIX.md,ANALYSIS/CALCULATION_LEDGER.md,QA/REPORT_QA.md,sim_all_20261204.log}` | Đọc đầy đủ (trừ `REPORT_SPEC.md` 1–80) | Hồ sơ kiểm toán báo cáo Đồ án Tốt nghiệp & log chạy `make sim-all` ngày `2026-12-04` |

## 2. Vùng bỏ qua / chưa đọc sâu (`Skipped / Partially Inspected`)

| Đường dẫn | Lý do bỏ qua / chưa đọc sâu | Ghi chú |
|---|---|---|
| `runs/` (`phase1`..`phase8_pnr_signoff/` các file còn lại) & `runs.zip` | Kết quả/binary/GDS/DEF sinh tự động dung lượng lớn (`runs.zip` ~1.8 GB) | Đã đọc các báo cáo signoff chính ở Phase 8 (`stat.rpt`, `or_metrics_out.json`, `summary.rpt`, `power.rpt`); bỏ qua GDS/DEF và các pha trung gian |
| `backend_flow/outputs/`, `xcelium.d/`, `sim/work/`, `vsim.wlf`, `*.sdf*`, `signoff_power/activity/ai_100MHz.vcd` | Tệp nhị phân / generated netlist / SDF / VCD / worklib | Chỉ kiểm tra kích thước/sự tồn tại qua `signoff_summary_100MHz.rpt` |
| `sram/`, `lef/`, `lib/`, `qrc/` | Thư viện PDK & macro Sky130 bên thứ ba (vendor/OpenRAM collateral) | Giữ nguyên, chỉ ghi nhận tên và vai trò qua `project_config.tcl` |
| `tb/tb_{bubble_sort,phase2_math_ai,phase3_hazards,rvc_decompressor,rvc_pipeline,ai_benchmark,phase5_datapath_p0,phase6_control_traps,isa_compliance}.v`, `gls_regression/tb_gls_{isa_rv32im,system}.v` | Chưa đọc từng dòng mã testbench (đã chạy thực thi `make sim-all` và kiểm tra kết quả từng test point) | Cần đọc chi tiết nếu tác vụ sau sửa/mở rộng testbench RTL hoặc GLS |
| `PHASE1_PLAN.md`..`PHASE8_PLAN.md`, `bao_cao_kiem_toan_riscv_mcu(PHASE_4).md`, `ke_hoach_thuc_thi_dong_kin_riscv_mcu(PHASE_5_8).md`, `backend_flow/project_analysis.md`, `backend_flow/run_guide.md`, `report_project/REPORT/REPORT_FINAL.md` | Đã có `PROJECT_PHASES_SUMMARY.md` và `QA/REPORT_QA.md` tóm tắt | Nên kiểm tra đối chiếu sâu nếu chỉnh sửa báo cáo hoặc lịch sử từng phase |

## 3. Khoảng trống cần lưu ý

- Đã chạy trực tiếp `make lint` (Verilator `5.024`) và `make sim-all` (QuestaSim `2021.2_1`) trong phiên `2026-12-13` trên bản RTL Phase 9 (5 tệp sửa đổi), xác nhận toàn bộ `9/9` TB PASS (`218` test points, `9,505 ns`).
- Chưa chạy lại trực tiếp các công cụ Cadence (`genus`, `innovus`, `tempus`, `xrun`) hoặc `make firmware` trong phiên này; số liệu ASIC/GLS/STA/Power dựa trên bộ log/báo cáo mới nhất đang có trên đĩa (`2026-12-12 23:39` đến `2026-12-13 00:28`).
