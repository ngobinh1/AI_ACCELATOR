# 01_PROJECT_OVERVIEW — Tổng Quan Dự Án

## 1. Mục đích & Bài toán

`riscv_core_top` là lõi vi xử lý RISC-V 32-bit hướng tới các ứng dụng Edge IoT và TinyML / AI Accelerator (`README.md:9`, `PROJECT_PHASES_SUMMARY.md:15`). Mục tiêu thiết kế kết hợp:
- Thực thi tập lệnh tiêu chuẩn **RV32I**, nhân phần cứng **RV32M**, lệnh nén 16-bit **RV32C** để tiết kiệm dung lượng bộ nhớ 2KB, và **Zicsr** cho điều khiển thanh ghi đặc quyền Machine-Mode.
- Tăng tốc suy luận mạng nơ-ron 8-bit thông qua lệnh tùy biến Packed SIMD 4x INT8 dot-product (`smdot.i8`).
- Hoàn thiện chuỗi thiết kế phần cứng từ RTL, firmware C/Assembly, kiểm chứng RTL/GLS đến triển khai vật lý trên tiến trình **SkyWater 130nm**.

## 2. Phạm vi kỹ thuật (`CONFIRMED`)

| Hạng mục | Thông số xác nhận từ mã nguồn | Nguồn đối chiếu |
|---|---|---|
| **Top Module** | `riscv_core_top` | `rtl/core/core_top.v:9` |
| **Kiến trúc Pipeline** | Đường ống 3 tầng tuyến tính: `IF` -> `ID/EX` -> `MEM/WB` | `rtl/core/core_top.v:4-5` |
| **Tập lệnh (ISA)** | RV32I + RV32M (`MUL/MULH/MULHSU/MULHU`; `DIV/REM` bẫy Illegal) + RV32C (giải nén 16-bit tại IF) + Zicsr + `smdot.i8` | `rtl/core/instruction_decoder.v:106-267`, `rtl/core/stage_if.v:117-123` |
| **Lệnh tùy biến AI** | `smdot.i8` (`OP_ARITHR = 7'b0110011`, `funct7 = 7'b0000100`, `funct3 = 3'b100`), thực thi 1 chu kỳ | `rtl/defines/riscv_core_defines.vh:77-78`, `rtl/core/simd_mac_unit.v:6-46` |
| **Bộ nhớ nội bộ** | 1 Macro SRAM 2KB Dual-Port `1RW1R` (`sky130_sram_2kbyte_1rw1r_32x512_8`, 512 x 32-bit) | `rtl/core/core_top.v:205-224`, `rtl/memory/sky130_sram_2kbyte_1rw1r_32x512_8.v:14-16` |
| **Bus ngoại vi** | AMBA 4 APB Master (hỗ trợ `PSTRB`, `PREADY`, `PSLVERR`) cho dải địa chỉ `0x40xx_xxxx` | `rtl/bus/apb_bridge.v:3-32`, `rtl/core/stage_mem_wb.v:59` |
| **Nền tảng công nghệ** | SkyWater 130nm (`sky130_fd_sc_hd` trên OpenLane2; `sky130_scl_9T` trên Cadence flow) + OpenRAM 2KB SRAM | `config.json:51-71`, `backend_flow/common/project_config.tcl:37-55` |

## 3. Hai pha phát triển lớn trong kho lưu trữ

1. **Phases 1–8 (Git commit `8355b21`, 10/2026):**
   - Phát triển RTL từ 2 tầng sang 3 tầng, tối ưu Bubble Sort firmware (`470` chu kỳ ở mốc `8355b21`, `CPI = 1.366`), đóng kín 7 lỗi P0 kiểm toán, kiểm chứng 9 testbench QuestaSim + Verilator lint, viết lại `SPEC.md` và chạy PnR OpenLane2 (`runs/phase8_pnr_signoff/`, target `12.0 ns`, đạt `49.04 MHz` tại góc TT `nom_tt_025C_1v80`; tổng hợp Yosys `11,485` cells / sau route `29,508` instances).
2. **Mở rộng Commercial ASIC Flow 100 MHz & Kiểm chứng RTL Hậu Phase 8 (11–12/2026, chưa commit):**
   - Bổ sung đồng bộ hóa Reset 2-FF (`u_sync_rst_n`) trong `rtl/core/core_top.v:195-201` và thuộc tính `keep = "true"` trong `rtl/core/sync_2ff.v:18-19` (làm trễ giải phóng reset nội bộ `+2` chu kỳ -> Bubble Sort `472` chu kỳ, `CPI = 1.372`; AI benchmark `24` chu kỳ, `13.33x`).
   - Triển khai toàn bộ luồng Cadence (`backend_flow/` với Genus + Innovus đạt 100 MHz / `10.0 ns`), Xcelium Post-Route GLS (`gls_regression/`, 8/8 runs PASS), Tempus STA (`signoff_sta/`), và phân tích công suất VCD (`signoff_power/`).
3. **Phase 9 — Tối ưu Timing 100 MHz & Đóng kín Signoff (`2026-12-12` – `2026-12-13`, chưa commit):**
   - Tối ưu thêm 3 tệp RTL (`rtl/core/stage_if.v`, `rtl/core/stage_mem_wb.v`, `rtl/core/booth_multiplier_32b.v`) cùng đường dây `w_fwd_data` trong `rtl/core/core_top.v`: RVC Decompressor Bypass, pre-mux immediate & bộ cộng `w_if_fnext_raw` song song, chọn `r_redirect_target` theo `i_jalr_en`, tách block payload FIFO `r_fifo_data`, tách bus forwarding nhanh `o_fwd_data` (loại `load_align`), và chuyển vô điều kiện `S_DONE -> S_IDLE` cho bộ nhân.
   - Bổ sung luồng khép kín `run_full_flow.sh` + over-constraint tổng hợp `synth_overconstrain.sdc` + `62` ICG instances + floorplan gọn `1050 × 830 µm` (`0.8715 mm²`), đóng kín thành công setup SRAM +10% derated lên **`+0.040 ns` (`0` FEP)**, giảm công suất xuống **`22.79 mW`** (`-12.9%`), và xác nhận trực tiếp `make lint` + `make sim-all` **9/9 PASS** ngày `2026-12-13`.

## 4. Ngoài phạm vi thiết kế hiện tại (`CONFIRMED`)

- Không có bộ chia/lấy dư phần cứng (`DIV`/`DIVU`/`REM`/`REMU` cố ý bẫy thành `EXC_ILLEGAL_INST`, `instruction_decoder.v:117-120`).
- Không có JTAG Debug Module, không có DFT scan chain (`backend_flow/missing_requirements.md:34`), không có MMU/PMP (chỉ hỗ trợ Machine-Mode CSR cơ bản + kiểm tra biên SRAM 2KB).
- Không có khối ngoại vi APB (UART/GPIO/Timer) bên trong `riscv_core_top`; chỉ cung cấp cổng APB Master ra ngoài (`core_top.v:26-35`).
