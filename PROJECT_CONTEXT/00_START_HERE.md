# 00_START_HERE — RISC-V IoT & AI Accelerator Core (`riscv_core_top`)

- **Tên dự án:** RISC-V 32-bit IoT & AI Accelerator Core (`riscv_core_top`)
- **Loại dự án:** Hardware RTL (`Verilog-2001`), Embedded Firmware (`RV32IC_Zicsr`), Verification (`QuestaSim`, `Verilator`, `Xcelium GLS`), ASIC Implementation (2 luồng: `OpenLane v2` & `Cadence Genus/Innovus/Tempus`)
- **Giai đoạn hiện tại:** Phase 9 — Tối ưu timing 100 MHz (`stage_if` RVC bypass, `o_fwd_data` tách `load_align`, chống tái kích hoạt `booth_multiplier_32b`, `u_sync_rst_n`) & đóng kín signoff Cadence Genus/Innovus/Tempus/Xcelium (xem [PHASE9_PLAN.md](../PHASE9_PLAN.md)).
- **Thời điểm quét context:** `2026-12-13 08:10 (+07:00)` (`REFRESH` đối chiếu RTL hiện tại vs Phase 8 `8355b21`, kết quả `make lint`/`make sim-all` trực tiếp và báo cáo signoff Cadence `2026-12-13`)
- **Git Branch / HEAD Commit:** `main` @ `8355b21` (`origin/main` đồng bộ `HEAD`, `feat: Complete RISC-V 32-bit IoT & AI Accelerator Core (Phases 1-8 Tapeout Ready)`) — **LƯU Ý: có 5 tệp RTL sửa đổi (`booth_multiplier_32b.v`, `core_top.v`, `stage_if.v`, `stage_mem_wb.v`, `sync_2ff.v`) và các thư mục signoff Cadence/tài liệu chưa commit**.

## Tóm tắt kiến trúc

`riscv_core_top` (`rtl/core/core_top.v:9`) là lõi vi xử lý RISC-V 32-bit đường ống 3 tầng (`IF` -> `ID/EX` -> `MEM/WB`) tích hợp:
- Bộ giải nén 16-bit RV32C và Prefetch FIFO 2-word (`stage_if.v`), dự đoán nhánh tĩnh BTFN và Early JAL.
- ALU chia sẻ bộ cộng 33-bit (`alu.v`), bộ nhân tuần tự Radix-16 8 chu kỳ (`booth_multiplier_32b.v`), và bộ tăng tốc AI Packed SIMD 4x INT8 1 chu kỳ `smdot.i8` (`simd_mac_unit.v`).
- Mạng chuyển tiếp dữ liệu từ Tầng 3 về Tầng 2 (`forwarding_unit.v`), điều phối stall/flush & trap (`hazard_unit.v`), khối Machine-Mode CSR (`CSR_Unit` trong `csr.v`), đồng bộ hóa 2-FF cho ngắt ngoài và reset (`sync_2ff.v`).
- SRAM nội bộ 2KB Dual-Port `1RW1R` OpenRAM Sky130 (`sky130_sram_2kbyte_1rw1r_32x512_8.v`) có kiểm tra biên phần cứng 2KB và cầu nối AMBA 4 APB Master (`apb_bridge.v`) cho vùng MMIO `0x40xx_xxxx`.

## Danh mục tài liệu `PROJECT_CONTEXT/`

| Tài liệu | Nội dung chính | Khi nào cần đọc |
|---|---|---|
| [01_PROJECT_OVERVIEW.md](01_PROJECT_OVERVIEW.md) | Mục tiêu, ISA, phạm vi, nền tảng công nghệ | Khi cần hiểu bài toán và thông số cấp hệ thống |
| [02_REPOSITORY_MAP.md](02_REPOSITORY_MAP.md) | Cấu trúc thư mục, entry points, phân tách 2 luồng backend | Khi tìm vị trí mã nguồn, testbench, script, báo cáo |
| [03_SYSTEM_ARCHITECTURE.md](03_SYSTEM_ARCHITECTURE.md) | Sơ đồ khối, pipeline 3 tầng, memory map, trap & clock/reset | Khi phân tích hoặc sửa vi kiến trúc / giao diện |
| [04_MODULE_CATALOG.md](04_MODULE_CATALOG.md) | Bảng chi tiết 24 module RTL, 11 TB và firmware | Khi tra cứu module, tín hiệu, phụ thuộc |
| [05_BUILD_AND_VERIFICATION.md](05_BUILD_AND_VERIFICATION.md) | Lệnh build firmware, sim, lint, OpenLane và Cadence signoff | Khi chạy biên dịch, mô phỏng hoặc kiểm tra PPA |
| [06_DESIGN_DECISIONS.md](06_DESIGN_DECISIONS.md) | Các quyết định thiết kế kèm nguồn và lý do | Trước khi đề xuất thay đổi kiến trúc / constraint |
| [07_CURRENT_STATUS.md](07_CURRENT_STATUS.md) | Trạng thái Git vs workspace hiện tại, kết quả mới nhất | Khi tiếp quản công việc hoặc lập báo cáo tiến độ |
| [08_ISSUES_AND_OPEN_QUESTIONS.md](08_ISSUES_AND_OPEN_QUESTIONS.md) | Sai lệch tài liệu, cảnh báo STA derated, lỗ hổng tapeout | Khi rà soát rủi ro, debug hoặc chuẩn bị signoff |
| [09_SOURCE_COVERAGE.md](09_SOURCE_COVERAGE.md) | Phạm vi đã đọc sâu, vùng bỏ qua và lý do | Để biết độ tin cậy và khoảng trống của bản quét |
| [10_CHANGELOG.md](10_CHANGELOG.md) | Nhật ký cập nhật bộ `PROJECT_CONTEXT/` | Khi đối chiếu lịch sử quét và đồng bộ thay đổi |

Ngoài ra, báo cáo tổng hợp Đồ án Tốt nghiệp theo chuẩn `ultimate-reporting-agent` đã hoàn thành tại [`report_project/`](../report_project/REPORT/REPORT_FINAL.md) (`SPEC_VERSION = 1.0` `LOCKED`, `11/11` QA gates `PASS`, kèm hình Draw.io/WaveDrom tại [`report_project/OUTPUT/figures/`](../report_project/OUTPUT/figures/)).

## Hướng dẫn cho phiên làm việc mới (New-session instructions)

1. Đọc tệp `00_START_HERE.md` này trước.
2. Chạy `git status` và `git diff` để kiểm tra thay đổi so với commit gốc `8355b21` và trạng thái các thư mục chưa track (`backend_flow/`, `gls_regression/`, `signoff_sta/`, `signoff_power/`).
3. Chỉ đọc các tệp chi tiết trong `PROJECT_CONTEXT/` liên quan trực tiếp đến tác vụ cần làm.
4. Luôn đối chiếu lại tệp nguồn RTL/SDC/script gốc trước khi sửa mã nguồn hoặc đưa số liệu vào báo cáo.
5. Chạy `REFRESH` trên `PROJECT_CONTEXT/` sau các thay đổi lớn hoặc trước khi bàn giao.

## Cảnh báo quan trọng & Blocker hiện tại

- **Hai luồng triển khai & đồng bộ tài liệu:** `README.md`, `SPEC.md` (V3.2), `PROJECT_PHASES_SUMMARY.md` và `PHASE9_PLAN.md` phản ánh cả **OpenLane2 @ 49.04 MHz** (Oct 2026) lẫn **Cadence 100 MHz Phase 9** (`2026-12-13`: Die `0.8715 mm²`, `62` ICGs, `22.79 mW`, `8/8` GLS PASS). Lưu ý `report_project/REPORT/REPORT_FINAL.md` vẫn giữ snapshot `2026-12-04`.
- **Kiểm chứng RTL hiện tại (`OBSERVED` `2026-12-13`):** `make lint` (`0` lỗi, `0` cảnh báo trên Verilator `5.024`) và `make sim-all` (**9/9 testbench PASS**, `218` test points = `216` directed + `2` benchmarks; Bubble Sort `472` cycles, `CPI = 1.372`; AI `24` cycles, `13.33x`) đã chạy trực tiếp trên bản RTL 5 tệp sửa đổi.
- **Signoff STA Tempus (`signoff_sta/reports/timing_summary*.rpt`, `2026-12-13`):** Đạt **`+0.050 ns`** Setup / **`+0.064 ns`** Hold (`reg2reg +0.121 ns`) ở nominal, và **`+0.040 ns`** (`TNS = 0.000`, **`FEP = 0`**) dưới +10% late derate trên `u_sram_2kb` (đóng kín vi phạm `-0.023 ns` trước đó).
- **GDS Tapeout Cadence (`backend_flow/reports/innovus/signoff_summary_100MHz.rpt`):** `riscv_core_top.gds` (`40.68 MB`) hiện vẫn dùng LEF abstract cho standard cells (`sky130_scl_9T.gds` chưa được merge).
