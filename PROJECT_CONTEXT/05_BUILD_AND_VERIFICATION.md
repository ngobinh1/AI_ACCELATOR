# 05_BUILD_AND_VERIFICATION — Quy Trình Build, Kiểm Chứng & Kết Quả

**Quy ước nhãn:**
- `DOCUMENTED` — Tìm thấy trong `Makefile`, script hoặc tài liệu dự án, chưa chạy lại trực tiếp trong phiên này.
- `OBSERVED` — Đọc trực tiếp từ log/báo cáo kết quả có sẵn trên đĩa (kèm ngày giờ tệp) hoặc chạy trực tiếp.
- `NOT VERIFIED` — Chưa có bằng chứng thực thi gần đây hoặc không kiểm chứng lại được tại môi trường hiện tại.

---

## 1. Biên dịch Firmware & Kiểm chứng RTL (`Makefile`)

| Tác vụ | Lệnh trong `Makefile` | Trạng thái | Kết quả ghi nhận / Nguồn |
|---|---|---|---|
| Biên dịch Firmware (`RV32IC_Zicsr`) | `make firmware` (`Makefile:113-127`) | `DOCUMENTED` | Sinh `firmware/firmware.elf`, `firmware.asm`, `memfile.hex` với `-march=rv32ic_zicsr -mabi=ilp32 -O2 -falign-loops=4 -falign-functions=4`. |
| Biên dịch RTL + TB (QuestaSim) | `make compile` (`Makefile:143-145`) | `OBSERVED` (`2026-12-13`) | QuestaSim `2021.2_1` `vlog` biên dịch 23 tệp RTL (`rtl/{core,bus,memory}`) + 11 tệp TB (`tb/*.v`) vào `sim/work`: **Errors: 0, Warnings: 0**. |
| Chạy Bubble Sort RTL | `make sim` / `tb_bubble_sort` (`Makefile:151-153, 169`) | `OBSERVED` (`2026-12-13`) | Trên RTL Phase 9 (5 tệp sửa đổi): sắp xếp đúng `[8, 11, 15, 23, 42, 43, 57, 64, 77, 86]`, **`472` chu kỳ** (`4,735 ns`), `344` lệnh, `72` branch taken, `38` mispredictions, **`CPI = 1.372`, `IPC = 0.729`**. |
| Hồi quy RTL đầy đủ (9 TBs) | `make sim-all` (`Makefile:167-178`) | `OBSERVED` (`2026-12-13`) | **9/9 testbench PASS 100%** (`218` test points = `216` directed + `2` benchmarks, tổng `9,505 ns`): `tb_bubble_sort` (`472` cyc, `4,735 ns`), `tb_phase2_math_ai` (`113/113`, `1,160 ns`), `tb_phase3_hazards` (`16/16`, `415 ns`), `tb_rvc_decompressor` (`31/31`, `155 ns`), `tb_rvc_pipeline` (`6/6`, `315 ns`), `tb_ai_benchmark` (`24` cyc, `13.33x` vs ~320 scalar, `Mem[0xA0]=76`, `305 ns`), `tb_phase5_datapath_p0` (`10/10`, `620 ns`), `tb_phase6_control_traps` (`9/9`, `1,125 ns`), `tb_isa_compliance` (`31/31`, `675 ns`). |
| Linting tĩnh Verilator | `make lint` (`Makefile:192-204`) | `OBSERVED` (`2026-12-13`) | Verilator `5.024 2024-04-05` `--lint-only -Wall` trên `RTL_SRCS` (`24 modules`, walltime `0.066 s`): **0 lỗi, 0 cảnh báo** (tắt `-Wno-DECLFILENAME -Wno-UNUSED -Wno-UNDRIVEN -Wno-EOFNEWLINE -Wno-BLKSEQ -Wno-MULTITOP`, không tắt `UNOPTFLAT`). |

---

## 2. Luồng Backend OpenLane v2 (`config.json` — Mốc Oct 2026)

- **Lệnh/cấu hình:** `config.json` (12.0 ns, `sky130_fd_sc_hd`, macro `u_sram_2kb` tại `[50, 50]`), run signoff lưu tại `runs/phase8_pnr_signoff/` (`DOCUMENTED`).
- **Số liệu kiểm chứng trực tiếp từ báo cáo trong `runs/phase8_pnr_signoff/` (`OBSERVED` trên file kết quả mốc `8355b21`):**
  - Tổng hợp Yosys (`06-yosys-synthesis/reports/stat.rpt:14`): `11,485` cells (`PROJECT_PHASES_SUMMARY.md:185` ghi `140,901 µm²` stdcell pre-PnR).
  - Sau detail route (`42-openroad-detailedrouting/or_metrics_out.json:22-42`): `29,508` instances (`29,507` stdcells gồm `15,831` tap, `527` antenna, `1,198` fill, `1,168` timing repair buffers + `1` SRAM macro), tổng diện tích instance `451,549 µm²` (`167,010 µm²` stdcell + `284,538 µm²` macro), die `1,457,440 µm²` (`1.457 mm²`), `0` routing DRC.
  - STA OpenROAD (`53-openroad-stapostpnr/summary.rpt:6-15`): tại góc `nom_tt_025C_1v80`, Setup WNS `-8.3878 ns` (`Tmin = 20.3878 ns`, `Fmax = 49.05 MHz`; `PROJECT_PHASES_SUMMARY.md:188` ghi `49.04 MHz`), Hold WNS `+0.1032 ns` (`0` vio); tuy nhiên bảng `Overall` multi-corner (SS/FF/TT) trên target `12.0 ns` vẫn có `11` hold violations (`-0.5159 ns`) và `7,124` setup violations.
  - IR Drop (`54-openroad-irdropreport/or_metrics_out.json:4`): worst `VPWR` drop `0.000577347 V` (`0.032%` VDD); Công suất góc `nom_tt_025C_1v80` (`53-openroad-stapostpnr/nom_tt_025C_1v80/power.rpt:16`): `17.92 mW` (`1.791519e-02 W`); GDS `38 MB` (`runs/phase8_pnr_signoff/final/gds/riscv_core_top.gds`).

---

## 3. Luồng Backend Cadence Commercial 100 MHz (Phase 9 — `2026-12-12` / `2026-12-13`, `OBSERVED` từ reports/logs)

Luồng khép kín `bash run_full_flow.sh` (`DOCUMENTED`) gồm 6 bước tuần tự (clean scratch -> Xcelium 4-suite RTL gate -> Genus -> Innovus Stages 0..8 -> Tempus STA -> Xcelium 8-run GLS -> Innovus VCD Power). Các báo cáo dưới đây được tạo đêm **`2026-12-12` – `2026-12-13`** trên host `icdlab` (`/home/icdlab05/Desktop/riscv_project/...`):

### 3.1. Tổng hợp Logic — Cadence Genus `23.10-p004_1`
- **Lệnh:** `cd backend_flow/genus && bash run_synthesis.sh` (hoặc Bước 2 của `run_full_flow.sh`, `DOCUMENTED`).
- **Kết quả (`backend_flow/reports/genus/report_qor.rpt`, `report_clock_gating.rpt`, `2026-12-12 23:39`):**
  - Target clock `VCLK = 10.0 ns (100 MHz)`, Corner `ss_1.62_125`, áp dụng tạm `+1.20 ns` over-constraint (`synth_overconstrain.sdc`: `setup uncertainty = 1.40 ns`, APB `pready/pslverr` input delay `2.85 ns`).
  - Violating paths: **`0`** trên cả 11 cost groups (`sram_imem_pc +1200.7 ps`, `sram_imem_fetch +1200.8 ps`, `sram_imem_addr +1205.0 ps`, `id_ex_crit +1201.3 ps`, `ex_res_crit +1206.0 ps`, `VCLK +1613.8 ps`).
  - Leaf instances: **`12,161`** (`1,940` sequential, `10,221` combinational), Cell Area: **`457,777.178 µm²`**.
  - Integrated Clock Gating (`report_clock_gating.rpt`): **`62`** RC clock gating instances, gating **`992 / 1,877` flip-flops (`52.85%`)**.

### 3.2. Thiết kế vật lý — Cadence Innovus `23.10-p003_1`
- **Lệnh:** `cd backend_flow/innovus && bash run_physical_design.sh` (hoặc Bước 3 của `run_full_flow.sh`, `DOCUMENTED`).
- **Kết quả Post-Route (`backend_flow/reports/innovus/report_qor_postroute.rpt:11`, `report_area_postroute.rpt:3`, `report_timing_postroute*.rpt`, `riscv_core_top_*.rpt`, `signoff_summary_100MHz.rpt`, `2026-12-13 00:24–00:25`):**
  - Die compact: `1050 × 830 µm` (**`0.8715 mm²`**), Core `990 × 770 µm`, SRAM tại `(80, 130)` `R0`.
  - Instances: **`16,393`** logic/macro instances (`531,466.279 µm²` trong `report_area_postroute.rpt:3`, mật độ `51.64%` ở `opt_design_incr_postroute`); tổng instances gồm fillers là **`38,116`** (`signoff_summary_100MHz.rpt:5`).
  - Setup WNS = **`+0.069 ns`** (`report_timing_postroute.rpt:8`, `FEP = 0` ở `opt_design_incr_postroute` là `+0.024 ns`), Hold WNS = **`+0.121 ns`** (`report_timing_postroute_hold.rpt:8`, `FEP = 0`).
  - Kiểm tra vật lý: **0 DRC** (`riscv_core_top_drc.rpt`), **0 Connectivity** (`riscv_core_top_conn.rpt`), **0 Antenna** (`riscv_core_top_antenna.rpt`).
  - Deliverables xuất tại `backend_flow/outputs/innovus/`: postroute netlist (`2,515,264 B` ≈ `2.52 MB`), LVS netlist (`4,264,695 B` ≈ `4.26 MB`), DEF (`3,411,123 B` ≈ `3.41 MB`), SPEF (`12,033,628 B` ≈ `12.03 MB`), SDF (`11,020,790 B` ≈ `11.02 MB`), SDC (`450,271 B` ≈ `450 KB`), GDS (`40,675,432 B` ≈ `40.68 MB`).

### 3.3. Signoff STA — Cadence Tempus `23.10-p001_1`
- **Lệnh:** `bash signoff_sta/run_sta.sh` (`DOCUMENTED`).
- **Kết quả Nominal (`signoff_sta/reports/timing_summary.rpt`, `si_noise.rpt`, `2026-12-13 00:26`):**
  - Setup WNS = **`+0.050 ns`** (`TNS = 0.000`, `FEP = 0`, worst path `u_pipe_reg_if_id_o_fwd_rs2_reg[4]/CK -> u_sram_2kb/din0[15]`); Hold WNS = **`+0.064 ns`** (`reg2out`, `reg2reg = +0.121 ns`, `TNS = 0.000`, `FEP = 0`).
  - Signal Integrity (`si_noise.rpt:34-36`): **`0`** DC tolerance violations, **`0`** Receiver Output Peak violations, **`0`** problem noise nets.
- **Kết quả khi derate SRAM +10% late / -10% early (`signoff_sta/reports/timing_summary_sram_derated.rpt`, `setup_late_sram_derated.rpt`, `2026-12-13 00:26`):**
  - Setup WNS = **`+0.040 ns`**, `TNS = 0.000`, **`FEP = 0`** (worst path `u_pipe_reg_if_id_o_fwd_rs2_reg[4]/CK -> u_sram_2kb/din0[15]`, đã đóng kín hoàn toàn vi phạm `-0.023 ns` trước đó); Hold WNS = **`+0.064 ns`** (`reg2reg = +0.121 ns`, `FEP = 0`).
  - DRV (`timing_summary.rpt:33-40`, `all_violators.rpt`): `max_fanout` **`0` FEP** (giảm từ `47`), `max_transition` `-0.031 ns` (`38` FEP trên `u_sram_2kb` `addr0/addr1/wmask0` do spec `0.040 ns` của OpenRAM `.lib`, thực tế `0.052–0.071 ns`), `min_capacitance` `-0.001` (`1,644` FEP trên chân `QN` bỏ trống).

### 3.4. Gate-Level Simulation 100 MHz — Cadence Xcelium `24.09-s013` (`gls_regression/`)
- **Lệnh:** `bash gls_regression/run_gls_regression.sh` (`DOCUMENTED`).
- **Kết quả (`OBSERVED` trong `gls_regression/logs/gls_*.log`, `2026-12-13 00:27`, 8/8 runs với `+define+USE_SDF` cả `-maxdelays` & `-mindelays`, `0` annotation errors):**

| Suite | Corner `-maxdelays` | Corner `-mindelays` | Chi tiết quan sát trong log |
|---|---|---|---|
| `bubble` (`tb_gls_100MHz.v`) | PASS (`414 cycles`) | PASS (`414 cycles`) | `gls_bubble_{max,min}.log` |
| `ai` (`tb_gls_ai_benchmark.v`) | PASS (`23 cycles`, `0xA0 = 76`) | PASS (`23 cycles`, `0xA0 = 76`) | `gls_ai_{max,min}.log` |
| `rv32im` (`tb_gls_isa_rv32im.v`) | PASS (`22/22`, `217 cycles`) | PASS (`22/22`, `217 cycles`) | `gls_rv32im_{max,min}.log` |
| `system` (`tb_gls_system.v`) | PASS (`8/8`, `135 cycles`) | PASS (`8/8`, `135 cycles`) | `gls_system_{max,min}.log` |

### 3.5. Signoff Power — Cadence Innovus + VCD (`signoff_power/`)
- **Lệnh:** `bash signoff_power/run_power_signoff.sh` (`DOCUMENTED`).
- **Kết quả (`OBSERVED` trong `signoff_power/reports/power_ai_100MHz_vcd.rpt:49-101` & `signoff_power/logs/innovus_power_20261213_002731.log:616-619, 862`, `2026-12-13 00:28`):**
  - VCD: `ai_100MHz.vcd`, log xác nhận độ phủ annotation **`18535/18535 = 100%`** (`9.60%` zero-toggle nets; lưu ý dòng header `power_ai_100MHz_vcd.rpt:26` hiển thị `0/18535 = 0%` do quirk định dạng của Innovus sau khi ghi file), góc `view_setup` (`VDD = 1.62 V`), `VCLK = 100 MHz`.
  - **Total Power = `22.79 mW`** (`22.78805 mW`: `Internal: 12.705 mW [55.75%]`, `Switching: 10.039 mW [44.05%]`, `Leakage: 0.0443 mW [0.19%]`; trong đó SRAM `u_sram_2kb` chiếm `5.604 mW [24.59%]`).
