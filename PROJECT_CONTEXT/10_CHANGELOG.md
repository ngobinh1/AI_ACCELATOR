# 10_CHANGELOG — Nhật Ký Cập Nhật Ngữ Cảnh

## [2026-12-04] — `INIT` (Khởi tạo bộ `PROJECT_CONTEXT/`)

- **Chế độ thực hiện:** `INIT` (theo yêu cầu hệ thống hóa toàn bộ project `/home/ngobinh/RISCV_IOT_AIACCELATOR`).
- **Mốc Git tham chiếu:** `main` @ `8355b21` + thay đổi chưa commit (`rtl/core/core_top.v`, `rtl/core/sync_2ff.v`, `backend_flow/`, `gls_regression/`, `signoff_sta/`, `signoff_power/`, `sram/`, `lef/`, `lib/`, `qrc/`).
- **Tệp đã tạo:** `00_START_HERE.md` đến `10_CHANGELOG.md` trong `PROJECT_CONTEXT/`, đồng thời khởi tạo khung chờ SPEC báo cáo tại `report_project/`.
- **Sự thật trọng yếu được phát hiện & ghi nhận:**
  1. Xác nhận kho mã nguồn tồn tại 2 thế hệ backend flow song song: OpenLane2 (`12.0 ns`, `49.04 MHz` ở commit `8355b21`) và Cadence Genus/Innovus/Tempus/Xcelium (`10.0 ns` / `100 MHz`, chạy ngày `2026-12-03`).
  2. Xác nhận RTL có sửa đổi chưa commit bổ sung `u_sync_rst_n` (`sync_2ff`) trong `rtl/core/core_top.v` và `keep="true"` trong `rtl/core/sync_2ff.v`.
  3. Ghi nhận đầy đủ kết quả Xcelium GLS `8/8 PASS` (`SDFNET=0`), Tempus nominal `WNS +0.028 ns` nhưng SRAM-derated `-0.023 ns` (`5` FEP), Innovus DRC/Conn/Antenna `0` lỗi, và VCD power `26.16 mW`.
- **Khoảng trống còn lại:** Chưa chạy lại `make lint` / `make sim-all` trên bản RTL mới sau khi thêm `u_sync_rst_n`; chưa đọc chi tiết một số sub-module lá (`rvc_decompressor.v`, `imm_gen.v`, v.v.) và các file `PHASE*_PLAN.md`.

## [2026-12-05] — `REFRESH` & `AUDIT` (Đồng bộ kiểm chứng RTL mới, OpenLane2 Tier-1 & `report_project/`)

- **Chế độ thực hiện:** `REFRESH` + `AUDIT` (theo yêu cầu đọc lại `PROJECT_CONTEXT/` và cập nhật các tệp cần thiết bằng skill `project-context-memory`).
- **Mốc Git tham chiếu:** `main` @ `8355b21` + các thay đổi chưa commit giữ nguyên về mặt RTL (`rtl/core/core_top.v`, `rtl/core/sync_2ff.v`), bổ sung dữ liệu kiểm chứng mới sau mốc `INIT` (`2026-12-04 18:26–18:32`) và kết quả chạy trực tiếp ngày `2026-12-05`.
- **Tệp đã cập nhật trong `PROJECT_CONTEXT/`:** `00_START_HERE.md`, `01_PROJECT_OVERVIEW.md`, `02_REPOSITORY_MAP.md`, `03_SYSTEM_ARCHITECTURE.md`, `05_BUILD_AND_VERIFICATION.md`, `06_DESIGN_DECISIONS.md`, `07_CURRENT_STATUS.md`, `08_ISSUES_AND_OPEN_QUESTIONS.md`, `09_SOURCE_COVERAGE.md`, `10_CHANGELOG.md`.
- **Sự thật trọng yếu được bổ sung & đính chính:**
  1. **Xác nhận trực tiếp RTL hiện tại (`make lint` & `make sim-all` ngày `2026-12-05`):** Verilator `5.024` đạt `0` lỗi / `0` cảnh báo; QuestaSim `2021.2_1` compile `0` lỗi / `0` cảnh báo và chạy **9/9 testbench PASS** (`216` directed assertions + `2` benchmarks). Xác nhận tác động `+2` chu kỳ của `u_sync_rst_n`: `tb_bubble_sort` là `472` cycles (`CPI = 1.372`, so với `470` cũ) và `tb_ai_benchmark` là `24` cycles (`13.33x`).
  2. **Kiểm chứng chéo báo cáo Tier-1 OpenLane2 (`runs/phase8_pnr_signoff/`):** Phân biệt rõ `11,485` cells sau Yosys (`stat.rpt`) vs `29,508` instances sau detail route (`or_metrics_out.json`), và góc `nom_tt_025C_1v80` (`49.05 MHz` / `49.04 MHz`, Hold `+0.1032 ns`) vs bảng tổng hợp multi-corner (`11` hold / `7,124` setup violations trên target `12.0 ns` trong `summary.rpt`).
  3. **Hoàn thiện đọc sâu 100% mã nguồn RTL (`24/24` tệp trong `rtl/`)** và toàn bộ `backend_flow/constraints/functional.sdc` (lines 1–250).
  4. **Cập nhật trạng thái `report_project/`:** Đã khóa `REPORT_SPEC` (`SPEC_VERSION = 1.0`) và hoàn thành `REPORT_FINAL.md` (`11/11` QA gates `PASS`, hình Draw.io/WaveDrom tại `report_project/OUTPUT/figures/`).
- **Khoảng trống còn lại:** Chưa chạy lại trực tiếp công cụ Cadence (`genus`, `innovus`, `tempus`, `xrun`) hoặc `make firmware` trong phiên này; vẫn còn các câu hỏi kỹ thuật mở về hướng xử lý `-0.023 ns` SRAM-derated setup (`ISS-03`), `sky130_scl_9T.gds` (`ISS-05`), và việc cập nhật `SPEC.md`/commit Git.

## [2026-12-05] — `REFRESH` (Đồng bộ tài liệu chính sau khi chốt kết quả)

- **Chế độ thực hiện:** `REFRESH` sau khi người dùng chốt kết quả và yêu cầu cập nhật `SPEC.md`, `README.md` cùng các tài liệu liên quan.
- **Tài liệu dự án đã cập nhật:**
  - `SPEC.md` (lên phiên bản `3.1.0`): bổ sung `u_sync_rst_n` (`REQ-SYNC-02`, Mục 3.19 `sync_2ff` với port/parameter thực tế), cập nhật kết quả Bubble Sort (`472` cyc, `CPI = 1.372`), AI (`24` cyc, `13.33x`), Bảng 4.2 (`218` test points / `9,505 ns`), Bảng 4.3 (`8/8` Xcelium GLS PASS), và Bảng 4.4 (OpenLane2 vs Cadence 100 MHz).
  - `README.md`: cập nhật cấu trúc thư mục, điều kiện công cụ, kết quả `tb_bubble_sort` (`472` cyc, `CPI = 1.372`), AI (`13.33x` RTL / `13.91x` GLS), bảng tổng hợp `make lint`/`make sim-all`/GLS và bảng triển khai vật lý song song.
  - `PROJECT_PHASES_SUMMARY.md`: giữ nguyên lịch sử Phases 1–8 và bổ sung Mục 6 (*Cập Nhật Hậu Phase 8 — Chuẩn Hóa Reset & Luồng Cadence 100 MHz*).
- **Tệp `PROJECT_CONTEXT/` đã cập nhật:** `00_START_HERE.md`, `07_CURRENT_STATUS.md`, `08_ISSUES_AND_OPEN_QUESTIONS.md` (đóng `ISS-02`, đồng bộ `ISS-01`), `09_SOURCE_COVERAGE.md`, `10_CHANGELOG.md`.

## [2026-12-13] — `REFRESH` (Đối chiếu RTL Phase 9 vs Phase 8 `8355b21`, Kiểm chứng & Đóng kín Signoff Cadence 100 MHz)

- **Chế độ thực hiện:** `REFRESH` (so sánh mã nguồn RTL hiện tại với mốc Phase 8 `8355b21` trên `origin/main`, chạy lại kiểm chứng RTL, lập `PHASE9_PLAN.md`, làm mới toàn bộ `PROJECT_CONTEXT/`, đồng bộ `SPEC.md` V3.2.0, `README.md`, `PROJECT_PHASES_SUMMARY.md`, `backend_flow/README.md`).
- **Mốc Git tham chiếu:** `main` @ `8355b21` (đồng bộ `origin/main`) + **5 tệp RTL sửa đổi** (`rtl/core/sync_2ff.v`, `rtl/core/core_top.v`, `rtl/core/stage_mem_wb.v`, `rtl/core/booth_multiplier_32b.v`, `rtl/core/stage_if.v`) + luồng Cadence `2026-12-12`–`2026-12-13`.
- **Tệp `PROJECT_CONTEXT/` đã cập nhật:** Toàn bộ 11 tệp (`00_START_HERE.md` đến `10_CHANGELOG.md`).
- **Sự thật trọng yếu được bổ sung & đính chính:**
  1. **Chi tiết 5 thay đổi RTL hậu Phase 8 (`git diff HEAD -- rtl/`):** Bổ sung `keep="true"` (`sync_2ff.v`), Reset Synchronizer `u_sync_rst_n` + đường chuyển tiếp `w_fwd_data` (`core_top.v`), cổng `o_fwd_data` loại `load_align` (`stage_mem_wb.v`), chuyển vô điều kiện `S_DONE -> S_IDLE` (`booth_multiplier_32b.v`), và 4 tối ưu `5.0 ns` half-cycle trong `stage_if.v` (RVC bypass, pre-mux immediate + bộ cộng `w_if_fnext_raw` song song, chọn `r_redirect_target` theo `i_jalr_en`, tách block payload `r_fifo_data`).
  2. **Kiểm chứng RTL trực tiếp (`2026-12-13`):** `make lint` (`0` lỗi, `0` cảnh báo, `0.066 s`) và `make sim-all` (**9/9 PASS**, `218` test points, `9,505 ns`; Bubble Sort `472` cyc / `CPI = 1.372`, AI `24` cyc / `13.33x`).
  3. **Đóng kín Signoff Cadence 100 MHz (`2026-12-13`):** Genus `23.10` (`12,161` cells, `62` ICGs = `52.85%` FFs), Innovus `23.10` (`0.8715 mm²`, `16,393` insts / `38,116` w/ fillers, Setup `+0.069 ns`, Hold `+0.121 ns`, `0` DRC/Conn/Ant), Tempus `23.10` (Nominal `+0.050 ns`, **đóng kín `ISS-03` SRAM +10% derated lên `+0.040 ns`, `FEP = 0`**, `0` `max_fanout` FEP, `0` SI glitch), Xcelium `24.09` GLS **8/8 PASS**, Innovus Power **`22.79 mW`** (`-12.9%`).
- **Khoảng trống còn lại:** `sky130_scl_9T.gds` chưa được merge (`ISS-05`), header `power_ai_100MHz_vcd.rpt:26` quirk (`ISS-09`), và `report_project/REPORT/REPORT_FINAL.md` vẫn giữ snapshot `2026-12-04` (`ISS-10`).
