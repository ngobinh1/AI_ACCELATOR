# 02_REPOSITORY_MAP — Bản Đồ Cấu Trúc Thư Mục

Root dự án: `/home/ngobinh/RISCV_IOT_AIACCELATOR`

## 1. Cấu trúc cấp cao

| Đường dẫn | Vai trò | Nhóm | Trạng thái Git |
|---|---|---|---|
| `rtl/` | Mã nguồn RTL lõi CPU, bus APB, mô hình hành vi SRAM & header defines | Project-owned source | Tracked (`booth_multiplier_32b.v`, `core_top.v`, `stage_if.v`, `stage_mem_wb.v`, `sync_2ff.v` modified) |
| `tb/` | 9 testbench RTL gốc (QuestaSim) + 2 testbench GLS (Xcelium) | Project-owned verification | 9 tracked, 2 untracked (`tb_gls_*`) |
| `firmware/` | Mã khởi động `Start.S`, C test `bublesoft.c`, linker script `link.ld`, ELF/ASM/HEX | Project-owned SW + build outputs | Tracked |
| `sim/` | Cấu hình waveform `wave.do`, file phụ trợ (`ibex_*`), thư viện biên dịch `work/` | Simulation workspace | Tracked (`work/` generated) |
| `Makefile` | Tự động hóa build firmware, compile/run QuestaSim, Verilator lint | Build script | Tracked |
| `config.json`, `riscv_core_top.sdc` | Cấu hình và constraint cho OpenLane v2 (`12.0 ns`) | OpenLane PnR config | Tracked |
| `runs/` (+ `runs.zip`) | Kết quả các lần chạy OpenLane2 (`phase1` .. `phase8_pnr_signoff`) | Generated OpenLane outputs | Tracked (`runs.zip` untracked) |
| `SPEC.md`, `README.md`, `PHASE*_PLAN.md`, `PROJECT_PHASES_SUMMARY.md`, `bao_cao_kiem_toan_*.md`, `ke_hoach_*.md` | Tài liệu đặc tả, kế hoạch 9 pha (`PHASE1..9_PLAN.md`), báo cáo kiểm toán & tổng kết | Documentation | Tracked (`PHASE9_PLAN.md` untracked) |
| `run_full_flow.sh`, `view_layout.sh` | Script chạy khép kín 6 bước RTL->Genus->Innovus->Tempus->GLS->Power & mở GUI layout | Master flow scripts | Untracked |
| `backend_flow/` | Luồng tổng hợp & thiết kế vật lý Cadence Genus + Innovus (`100 MHz`) | Commercial EDA flow + outputs | Untracked |
| `gls_regression/` | Bộ hồi quy Post-Route Gate-Level Simulation trên Cadence Xcelium (4 TB x 2 corners) | Commercial GLS suite | Untracked |
| `signoff_sta/` | Kiểm tra tĩnh STA sau route bằng Cadence Tempus (OCV + CPPR + SI + SRAM derate) | Commercial STA signoff | Untracked |
| `signoff_power/` | Phân tích công suất sau route từ VCD hoạt động AI 100 MHz bằng Innovus | Commercial Power signoff | Untracked |
| `sram/`, `lef/`, `lib/`, `qrc/` | Thư viện PDK Sky130 9T (`.lib`, `.lef`, `_sim.v`), OpenRAM 2KB SRAM collateral & QRC techfile | Technology/Macro collateral | Untracked |
| `xcelium.d/`, `vsim.wlf`, `transcript`, `riscv_core_top_postroute.sdf.X`, `*.rpt*` | Thư viện tạm và log do Xcelium / QuestaSim / Voltus sinh ra | Generated tool artifacts | Mixed / Untracked |
| `PROJECT_CONTEXT/` | Cơ sở tri thức dự án được tạo và cập nhật bởi skill `project-context-memory` | Context Memory | Untracked (cập nhật `2026-12-13`) |
| `report_project/` | Gói báo cáo Đồ án Tốt nghiệp (`SPEC_LOCKED.md`, `REPORT_FINAL.md`, `QA/`, `OUTPUT/figures/`, `sim_all_20261204.log`) | Reporting Deliverables | Untracked (snapshot `2026-12-04`) |

## 2. Chi tiết các thư mục nguồn chính

### `rtl/` (24 tệp thiết kế: 23 module `.v` + 1 header `.vh`)
- `rtl/defines/riscv_core_defines.vh` — Opcodes, `funct3`/`funct7`, mã điều khiển ALU, địa chỉ CSR và mã nguyên nhân ngoại lệ (`EXC_*`).
- `rtl/core/` (21 tệp `.v`) — Top `core_top.v` (`riscv_core_top`), 3 tầng pipeline (`stage_if.v`, `stage_id_ex.v`, `stage_mem_wb.v`), 2 thanh ghi pipeline (`pipe_reg_if_id.v`, `pipe_reg_ex_mem.v`), datapath/control (`instruction_decoder.v`, `register_file.v`, `imm_gen.v`, `alu.v`, `booth_multiplier_32b.v`, `simd_mac_unit.v`, `branch_comparator.v`, `forwarding_unit.v`, `hazard_unit.v`, `csr.v`, `rvc_decompressor.v`, `be_gen.v`, `st_align.v`, `load_align.v`, `sync_2ff.v`).
- `rtl/bus/apb_bridge.v` — FSM AMBA 4 APB Master (`S_IDLE`, `S_SETUP`, `S_ACCESS`).
- `rtl/memory/sky130_sram_2kbyte_1rw1r_32x512_8.v` — Mô hình hành vi Verilog cho macro SRAM 2KB Dual-Port.

### `backend_flow/` (Cadence ASIC Flow)
- `backend_flow/common/project_config.tcl`, `environment_config.tcl` — Khai báo biến trung tâm (`DESIGN_NAME = riscv_core_top`, `CLOCK_PERIOD = 10.0`, đường dẫn `lib/`, `lef/`, `qrc/`, die `1050 × 830 µm`, SRAM tại `(80, 130)`).
- `backend_flow/constraints/functional.sdc` & `synth_overconstrain.sdc` — Ràng buộc 100 MHz, over-constraint tổng hợp `+1.20 ns`, false paths đồng bộ/reset/IRQ và đường SRAM half-cycle.
- `backend_flow/genus/` — `run_synthesis.sh`, `run_genus.tcl`, `scripts/01..06_*.tcl`, `scripts/sky130_sram_blackbox.v`.
- `backend_flow/innovus/` — `run_physical_design.sh`, `run_innovus.tcl`, `run_signoff_export.tcl`, `mmmc.tcl`, `scripts/00..08_*.tcl`, `scripts/export_signoff_extras.tcl`.
- `backend_flow/outputs/`, `backend_flow/reports/`, `backend_flow/logs/` — Netlist, DEF, SPEF, SDF, GDS, báo cáo QoR/timing/area/power/DRC.

## 3. Lưu ý về tệp trùng lặp / vị trí tương tự (`CONFIRMED`)
- `tb/tb_gls_100MHz.v` và `gls_regression/tb_gls_100MHz.v` (tương tự với `tb_gls_ai_benchmark.v`): tồn tại bản trong cả `tb/` và `gls_regression/` (`gls_regression/run_gls_regression.sh:24-29` dùng các bản nằm trong `gls_regression/`).
- `sim/ibex_fetch_fifo.sv`, `sim/ibex_prefetch_buffer.sv`: tệp tham khảo trong `sim/`, **không** được `Makefile` biên dịch vào `RTL_SRCS` hay `TB_SRCS` (`Makefile:39-46`).
