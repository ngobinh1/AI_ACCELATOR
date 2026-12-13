# KẾ HOẠCH THỰC THI PHASE 9: TỐI ƯU TIMING 100 MHz, ĐÓNG KÍN SIGNOFF CADENCE & ĐỒNG BỘ HỆ THỐNG

---

## 1. MỤC TIÊU VÀ PHẠM VI (OBJECTIVES & SCOPE)

Phase 9 là giai đoạn nâng cấp vi kiến trúc RTL hậu Phase 8 (so với mốc commit `8355b21` trên nhánh `main` của `https://github.com/ngobinh1/AI_ACCELATOR.git`) nhằm đạt **đóng kín 100% timing signoff ở tần số 100 MHz (`10.0 ns`) trên luồng thương mại Cadence (Genus / Innovus / Tempus / Xcelium)** với công nghệ SkyWater 130nm `sky130_scl_9T` và OpenRAM 2KB Dual-Port SRAM (`sky130_sram_2kbyte_1rw1r_32x512_8`).

Giai đoạn này giải quyết triệt để các nút thắt xuất hiện trong lần chạy Cadence đầu tiên hậu Phase 8 (ngày `2026-12-03`) và bổ sung cơ chế tự động hóa kiểm soát chất lượng:
1. **Đóng kín vi phạm setup nửa chu kỳ (`5.0 ns`) dưới điều kiện SRAM +10% late derate:** Loại bỏ hoàn toàn vi phạm `-0.023 ns` (`5` FEP) trên đường `u_sram_2kb/clk1 -> dout1 -> u_stage_if/r_pc` để đạt slack dương **`+0.040 ns` (`FEP = 0`)**.
2. **Triệt tiêu nguy cơ tái kích hoạt ảo của bộ nhân & cô lập đường Load-Align khỏi Forwarding:**
   - Ngăn `booth_multiplier_32b` tự kích hoạt lại trong trạng thái `S_DONE` khi tầng ID/EX còn giữ lệnh `MUL*`.
   - Tách bus chuyển tiếp nhanh `o_fwd_data` (`w_fwd_data`) khỏi nhánh `load_align` (`w_formatted_rdata`) tại `stage_mem_wb`, cắt đường trễ `u_sram_2kb/dout0 -> load_align -> stage_id_ex` mà vẫn giữ nguyên 100% tương đương chức năng nhờ cơ chế `o_stall_load_use`.
3. **Chuẩn hóa đồng bộ hóa Reset & bảo toàn phần tử đồng bộ khi tổng hợp/PnR:**
   - Thêm thuộc tính `keep = "true"` cho `r_meta` và `r_sync` trong `sync_2ff.v`.
   - Khởi tạo `u_sync_rst_n` (`sync_2ff`) trong `core_top.v` để thực hiện async-assert, sync-deassert (`w_rst_n_sync`) cho toàn bộ 9 khối tuần tự.
4. **Tối ưu PPA & Tự động hóa Full-Flow Signoff (`run_full_flow.sh`):**
   - Thu gọn kích thước die từ `1100 × 850 µm` (`0.935 mm²`) xuống `1050 × 830 µm` (**`0.8715 mm²`**).
   - Áp dụng Genus Integrated Clock Gating (`62` ICG instances, gating `52.85%` số flip-flop) và synthesis over-constraint (`+1.20 ns` trong `synth_overconstrain.sdc`), giảm công suất AI 100 MHz từ `26.16 mW` xuống **`22.79 mW`** (`-12.9%`).
   - Chuẩn hóa pipeline kiểm tra tự động 6 bước có hard gates qua [`run_full_flow.sh`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/run_full_flow.sh).
5. **Đồng bộ hóa toàn diện tài liệu & cơ sở tri thức dự án:**
   - Tạo `PHASE9_PLAN.md`, làm mới toàn bộ `PROJECT_CONTEXT/`, nâng cấp [`SPEC.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/SPEC.md) lên V3.2.0, cập nhật [`README.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/README.md) và [`PROJECT_PHASES_SUMMARY.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/PROJECT_PHASES_SUMMARY.md).

---

## 2. SO SÁNH CHI TIẾT RTL: PHASE 8 (`origin/main` @ `8355b21`) VS. PHASE 9 (HIỆN TẠI)

Đối chiếu `git diff HEAD -- rtl/` giữa phiên bản Phase 8 trên `origin/main` (`8355b21`) và mã nguồn RTL hiện tại xác nhận **chính xác 5 trong số 24 tệp RTL đã thay đổi** (`rtl/defines/riscv_core_defines.vh`, `rtl/bus/apb_bridge.v`, `rtl/memory/sky130_sram_2kbyte_1rw1r_32x512_8.v` và 16 tệp còn lại trong `rtl/core/` giữ nguyên).

**Bảng 2.1: Tổng hợp 5 tệp RTL thay đổi từ Phase 8 (`8355b21`) lên Phase 9**

| STT | Tệp RTL | Dòng thay đổi | Nguyên nhân gốc rễ (Phase 8) | Thay đổi kỹ thuật ở Phase 9 | Tác động Timing / Chức năng |
| :---: | :--- | :---: | :--- | :--- | :--- |
| 1 | [`rtl/core/sync_2ff.v`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/rtl/core/sync_2ff.v) | 18–19 | Công cụ tổng hợp/P&R có thể gộp hoặc tối ưu mất cặp FF đồng bộ | Bổ sung `keep = "true"` cùng `ASYNC_REG = "TRUE"` cho `r_meta` và `r_sync` | Bảo toàn vật lý 2 tầng FF chống siêu ổn định qua Genus / Innovus / OpenROAD |
| 2 | [`rtl/core/core_top.v`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/rtl/core/core_top.v) | 118, 195–201, 232–547 | `i_rst_n` nối trực tiếp tới các FF; nhánh forwarding dùng chung `w_wb_data` đi qua `load_align` | Thêm `u_sync_rst_n` tạo `w_rst_n_sync` cấp cho 9 sub-module tuần tự; nối `w_fwd_data` (`o_fwd_data`) vào `i_fwd_ex_mem_data` và `i_fwd_mem_wb_data` | Giải phóng reset đồng bộ (`+2` chu kỳ khởi động); tách đường tải SRAM khỏi forwarding; `w_wb_data` giữ nguyên cho RF |
| 3 | [`rtl/core/stage_mem_wb.v`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/rtl/core/stage_mem_wb.v) | 53, 111 | Đường `o_wb_data` đi qua `load_align` tạo đường trễ tổ hợp dài từ SRAM `dout0` về `stage_id_ex` | Thêm `output wire [31:0] o_fwd_data` chỉ chọn giữa `i_ex_result`, `i_pc_plus_4`, `i_csr_data` (loại `w_formatted_rdata`) | Cắt đường trễ `u_sram_2kb/dout0 -> load_align -> stage_id_ex` mà vẫn đúng 100% vì Load-to-Use đã stall |
| 4 | [`rtl/core/booth_multiplier_32b.v`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/rtl/core/booth_multiplier_32b.v) | 110–114 | Tại `S_DONE`, kiểm tra `if (i_mul_valid)` có thể kích hoạt lại `S_CALC` khi `ID/EX` chưa xả lệnh `MUL` | Xóa nhánh `if (i_mul_valid)` trong `S_DONE`, luôn chuyển vô điều kiện `r_state <= S_IDLE;` | Triệt tiêu lỗi tái kích hoạt ảo (phantom self-retriggering) của bộ nhân |
| 5 | [`rtl/core/stage_if.v`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/rtl/core/stage_if.v) | 62–83, 136–172, 207, 256–291 | Đường nửa chu kỳ `5.0 ns` từ `u_sram_2kb/dout1` qua `rvc_decompressor` tới `r_pc`/`r_fetch_addr`/`addr1*` bị âm `-0.023 ns` khi derate SRAM +10% | Áp dụng 4 tối ưu song song: (a) chọn `r_redirect_target` theo `i_jalr_en` sớm, (b) RVC Decompressor Bypass, (c) pre-mux immediate & bộ cộng `w_if_fnext_raw` song song, (d) tách block `r_fifo_data` khỏi `w_redirect` | Đưa đường half-cycle từ `-0.023 ns` (`5` FEP) lên **`+0.040 ns` (`0` FEP)** dưới SRAM +10% late derate |

*Ghi chú: Toàn bộ phân tích dựa trên đối chiếu trực tiếp `git diff HEAD -- rtl/` so với commit `8355b21` trên `origin/main`.*

### 2.1. Chi tiết 5 hạng mục nâng cấp RTL

1. **Bảo toàn phần tử đồng bộ (`rtl/core/sync_2ff.v:18-19`):**
   - Bổ sung thuộc tính `(* ASYNC_REG = "TRUE", keep = "true" *)` cho cả hai thanh ghi `r_meta` và `r_sync` để đảm bảo công cụ Genus và Innovus không loại bỏ hoặc gộp thanh ghi trong quá trình tối ưu hóa.
2. **Đồng bộ hóa giải phóng Reset (`rtl/core/core_top.v:195-201, 232-547`):**
   - Khởi tạo `u_sync_rst_n` (`sync_2ff #(.WIDTH(1), .RST_VAL(0))`) với `.i_rst_n(i_rst_n)` và `.i_async(1'b1)`, sinh tín hiệu `w_rst_n_sync` (async-assert, sync-deassert) cấp thay `i_rst_n` cho toàn bộ 9 sub-module tuần tự: `u_apb_bridge`, `u_stage_if`, `u_pipe_reg_if_id`, `u_stage_id_ex`, `u_pipe_reg_ex_mem`, `u_hazard`, `u_sync_ext_irq`, `u_sync_timer_irq` và `u_csr`.
   - Do giải phóng reset trễ `+2` chu kỳ `i_clk`, số chu kỳ thực thi mô phỏng RTL tăng tương ứng `+2` chu kỳ (Bubble Sort: `470 -> 472` chu kỳ; AI Benchmark: `22 -> 24` chu kỳ).
3. **Đường chuyển tiếp nhanh `o_fwd_data` (`rtl/core/stage_mem_wb.v:53,111` & `rtl/core/core_top.v:118,347-348,489`):**
   - Bổ sung cổng `o_fwd_data` tính bằng biểu thức:
     - `assign o_fwd_data = i_result_src[1] ? (i_result_src[0] ? i_csr_data : i_pc_plus_4) : i_ex_result;`
   - Khi lệnh tại Tầng 3 là Load (`i_result_src == 2'b01`), `forwarding_unit` đã kích hoạt `o_stall_load_use = 1` để đóng băng Tầng 2 (`ID/EX`) và chèn 1 chu kỳ chờ trước khi dữ liệu được ghi vào Register File qua `w_wb_data`. Do đó loại bỏ `w_formatted_rdata` (`load_align`) khỏi bus chuyển tiếp `w_fwd_data` là tương đương chức năng 100%, đồng thời loại bỏ hoàn toàn đường trễ tổ hợp từ `u_sram_2kb/dout0` qua `load_align` về `stage_id_ex`.
4. **Chống tái kích hoạt ảo bộ nhân 8 chu kỳ (`rtl/core/booth_multiplier_32b.v:110-114`):**
   - Ở trạng thái `S_DONE`, thay vì rẽ nhánh `if (i_mul_valid)` có thể khiến bộ nhân tự vào lại `S_CALC` ngay trước khi đường ống giải phóng lệnh `MUL`, FSM luôn chuyển vô điều kiện về `S_IDLE` sau chu kỳ bắt tay `o_ready = 1`.
5. **Tối ưu đường tới hạn nửa chu kỳ tại `stage_if` (`rtl/core/stage_if.v`):**
   - **Chọn `r_redirect_target` theo tín hiệu sớm (`stage_if.v:62-65`):** Thay `i_branch_mispredict ? i_branch_recovery_target : {i_jalr_target[ADDR_WIDTH-1:1], 1'b0}` bằng `i_jalr_en ? {i_jalr_target[ADDR_WIDTH-1:1], 1'b0} : i_branch_recovery_target`, loại tín hiệu đến muộn `o_branch_mispredict` khỏi chân select của mux (vì `i_jalr_en` và `i_branch_mispredict` loại trừ lẫn nhau và `r_redirect_target` chỉ dùng khi `r_redirect_valid = i_branch_mispredict | i_jalr_en`).
   - **RVC Decompressor Bypass (`stage_if.v:136-158`):** Giải mã trực tiếp `C.J`/`C.JAL` (`w_rvc_is_jal`), `C.BEQZ`/`C.BNEZ` (`w_rvc_is_branch`), `w_imm_cj`, `w_imm_cb` và bit dấu nhánh `w_imm_b_neg` từ `w_hw0` song song với `u_rvc_dec` (khớp bit với `rvc_decompressor.v`), cắt ~6–10 tầng logic trên đường nửa chu kỳ `5.0 ns` từ `u_sram_2kb/dout1` tới `addr1*` / `r_pc` / `r_fetch_addr`.
   - **Pre-mux immediate & bộ cộng `fetch_next` song song (`stage_if.v:75, 81-83, 159-172, 207`):** Chọn `w_if_imm = w_is_jal_op ? w_imm_j : w_imm_b` trước khi cộng để tính song song `w_if_target_raw = r_pc + w_if_imm` và `w_if_fnext_raw = (r_pc + 32'd4) + w_if_imm` (dùng 2 bộ cộng thay vì 4), đồng thời cấp `w_redirect_fetch_next` thẳng vào `r_fetch_addr` thay cho phép cộng nối tiếp `{w_redirect_target[31:2], 2'b00} + 32'd4`.
   - **Tách khối thanh ghi payload FIFO (`stage_if.v:256-291`):** Tách `r_fifo_data[0:1]` sang khối `always @(posedge i_clk or negedge i_rst_n)` riêng không phụ thuộc `w_redirect` (an toàn vì `r_fifo_valid` tự đặt về `2'b00` khi `w_redirect = 1`), loại bỏ tranh chấp timing giữa `dout1` và giải mã `w_redirect`.

---

## 3. QUY TRÌNH THỰC THI PHASE 9 (EXECUTION WORKFLOW)

### Bước 9.1: Hoàn thiện & Cứng hóa Vi kiến trúc RTL
- Áp dụng 5 bản cập nhật RTL nêu tại Mục 2 trên [`sync_2ff.v`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/rtl/core/sync_2ff.v), [`core_top.v`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/rtl/core/core_top.v), [`stage_mem_wb.v`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/rtl/core/stage_mem_wb.v), [`booth_multiplier_32b.v`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/rtl/core/booth_multiplier_32b.v) và [`stage_if.v`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/rtl/core/stage_if.v).

### Bước 9.2: Kiểm chứng Cổng RTL Trước Tổng hợp (Pre-Synthesis Gates)
- Chạy `make lint` bằng Verilator `5.024` trên toàn bộ 24 module RTL (mục tiêu: **0 Errors, 0 Warnings**, không dùng `-Wno-UNOPTFLAT`).
- Chạy `make sim-all` bằng QuestaSim `2021.2_1` (mục tiêu: **0 lỗi/cảnh báo compile** trên 23 tệp RTL + 11 tệp TB, **9/9 testbench PASS 100%** với `218` test points).
- Chạy cổng RTL tiền tổng hợp bằng Cadence Xcelium (`4` suite `bubble`, `ai`, `rv32im`, `system`) trong Bước 1 của [`run_full_flow.sh`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/run_full_flow.sh).

### Bước 9.3: Triển khai & Đóng kín Signoff Thương mại Cadence 100 MHz
Thực thi toàn trình từ đầu (clean scratch) qua [`run_full_flow.sh`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/run_full_flow.sh):
1. **Logic Synthesis — Cadence Genus `23.10-p004_1` (`backend_flow/genus/`):**
   - Tổng hợp ở corner `ss_1.62_125` với `sky130_scl_9T`, target `10.0 ns` (`100 MHz`), áp dụng over-constraint tạm `+1.20 ns` (`backend_flow/constraints/synth_overconstrain.sdc`: `setup uncertainty = 1.40 ns`, APB input delay `2.85 ns`) trước khi trả về golden constraint (`0.20 ns`, `2.0 ns`) khi xuất output.
   - Bật Integrated Clock Gating (`62` RC ICG instances, `992/1877 = 52.85%` flip-flops).
2. **Physical Design — Cadence Innovus `23.10-p003_1` (`backend_flow/innovus/`):**
   - Thu gọn floorplan die xuống `1050 × 830 µm` (`0.8715 mm²`, core `990 × 770 µm`, margin `30 µm`, SRAM `u_sram_2kb` tại `(80, 130)` `R0` kèm halo `20 µm` placement / `6 µm` routing và `met5` blockage).
   - Thực hiện Stages 0..8: Floorplan -> Power Plan -> Placement -> CCOpt CTS -> NanoRoute -> QRC Extraction -> Fillers/DRC/Conn/Antenna -> Signoff Export (`backend_flow/outputs/innovus/`).
3. **Signoff STA — Cadence Tempus `23.10-p001_1` (`signoff_sta/`):**
   - Kiểm tra đồng thời nominal (`OCV + CPPR + SI`) và độ nhạy SRAM `+10% late / -10% early derate` (`timing_summary.rpt`, `timing_summary_sram_derated.rpt`, `si_noise.rpt`, `all_violators.rpt`).
4. **Post-Route Gate-Level Simulation — Cadence Xcelium `24.09-s013` (`gls_regression/`):**
   - Chạy hồi quy **8/8 runs** (`bubble`, `ai`, `rv32im`, `system` × `-maxdelays` & `-mindelays`) với SDF `riscv_core_top_postroute.sdf`.
5. **Vector-Based Power Signoff — Innovus `23.10-p003_1` + VCD (`signoff_power/`):**
   - Thu VCD từ `tb_gls_power_ai.v` ở `100 MHz`, thực hiện `report_power` trên `view_setup` (`VDD = 1.62 V`) và xác minh độ phủ annotation `18535/18535 = 100%` trong log thực thi.

### Bước 9.4: Cập nhật & Đồng bộ Toàn bộ Hồ sơ Dự án
- Tạo [`PHASE9_PLAN.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/PHASE9_PLAN.md).
- Làm mới toàn bộ 11 tệp trong [`PROJECT_CONTEXT/`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/PROJECT_CONTEXT/00_START_HERE.md) theo chế độ `REFRESH` của skill `project-context-memory`.
- Nâng cấp [`SPEC.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/SPEC.md) từ `V3.1.0` lên `V3.2.0` theo chuẩn `rtl-spec-architect` (đồng bộ port & nguyên lý của `stage_if`, `booth_multiplier_32b`, `stage_mem_wb`, `forwarding_unit`, RTM và bảng kết quả).
- Cập nhật [`README.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/README.md), [`PROJECT_PHASES_SUMMARY.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/PROJECT_PHASES_SUMMARY.md) và [`backend_flow/README.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/backend_flow/README.md).

---

## 4. MA TRẬN SO SÁNH KẾT QUẢ & TIÊU CHÍ NGHIỆM THU (QUALITY GATES)

**Bảng 4.1: So sánh chỉ số giữa Phase 8 (`8355b21`), Hậu Phase 8 (`2026-12-03`) và Phase 9 (`2026-12-13`)**

| Nhóm Chỉ Số | Chỉ Tiêu | Phase 8 OpenLane2 (`8355b21`, Oct 2026) | Hậu Phase 8 Cadence (`2026-12-03`) | Phase 9 Final (`2026-12-13`) | Đánh Giá Cải Thiện |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **RTL & Lint** | Số tệp RTL sửa so với `8355b21` | Gốc (`0`) | `2` (`core_top.v`, `sync_2ff.v`) | **`5` tệp** (`+stage_mem_wb`, `+booth_multiplier_32b`, `+stage_if`) | Đóng kín path 5.0 ns & lỗi tái kích hoạt MUL |
| | Verilator Lint (`make lint`) | `0` Errors, `0` Warnings | `0` Errors, `0` Warnings | **`0` Errors, `0` Warnings** (`0.066 s`) | Sạch 100% (không tắt `UNOPTFLAT`) |
| **RTL Sim** | QuestaSim `make sim-all` | `9/9` PASS (`470` cyc Bubble, `CPI 1.366`) | `9/9` PASS (`472` cyc, `CPI 1.372`) | **`9/9` PASS (`218` test points, `472` cyc, `CPI 1.372`)** | Xác nhận 100% tương đương chức năng |
| | AI Benchmark RTL (`tb_ai_benchmark`) | `22` cyc (`14.55x`) | `24` cyc (`13.33x`) | **`24` cyc (`13.33x`, `Mem[0xA0]=76`)** | Ổn định với `+2` cyc đồng bộ reset |
| **Synthesis** | Leaf Instances / Area | `11,485` cells / `140,901 µm²` (Yosys) | `12,185` cells / `465,510.8 µm²` (`23.17`) | **`12,161` cells / `457,777.2 µm²`** (`23.10`) | Giảm area tổng hợp, `0` violating paths |
| | Clock Gating (ICG) | Không bật | Không dùng ICG | **`62` RC ICG (`992/1,877` FFs = `52.85%`)** | Tiết kiệm công suất động đáng kể |
| **PnR & Area** | Die Area / Post-Route Insts | `1.457 mm²` / `29,508` insts | `0.935 mm²` / `18,259` insts (`39,362` w/ fillers) | **`0.8715 mm²` / `16,393` insts (`38,116` w/ fillers)** | Thu gọn **-6.8%** die so với `12/03`, **-40.2%** so với OL2 |
| | Innovus Post-Route Setup / Hold | `-8.3878 ns` (`49.04 MHz` TT) / `+0.1032 ns` | `+0.050 ns` / `+0.121 ns` | **`+0.069 ns` / `+0.121 ns`** | Margin setup cải thiện thêm `+19 ps` |
| **Tempus STA** | Nominal Setup / Hold WNS | Multi-corner `7,124` setup / `11` hold vio | `+0.028 ns` / `+0.128 ns` (`23.17`) | **`+0.050 ns` / `+0.064 ns` (`reg2reg +0.121 ns`, `FEP=0`)** | Đạt chuẩn 100 MHz (`Tclk = 10.0 ns`) |
| | SRAM +10% Derated Setup WNS | Không chạy | `-0.023 ns` (`TNS=-0.047`, `5` FEP) | **`+0.040 ns` (`TNS=0.000`, `FEP=0`)** | **Đóng kín hoàn toàn** path half-cycle |
| | DRV & SI Glitch | `0` Routing DRC | `47` `max_fanout` FEP, `0` SI glitch | **`0` `max_fanout` FEP, `0` SI glitch** (`0` DRC/Conn/Ant) | Loại bỏ 100% vi phạm fanout & SI |
| **GLS & Power** | Xcelium 100 MHz GLS (`8` runs) | Không có | `8/8` PASS (`bubble 414`, `ai 23`, `rv32im 22/22`, `sys 8/8`) | **`8/8` PASS** (`24.09-s013`, `0` SDF errors) | Sạch 100% cả `-maxdelays` & `-mindelays` |
| | Total Power (`1.62 V` AI 100 MHz VCD) | `17.92 mW` (@ `1.80 V`, `49.04 MHz`) | `26.16 mW` | **`22.79 mW`** (`Internal 12.70`, `Switch 10.04`, `Leak 0.0443`) | Giảm **-12.9%** công suất ở 100 MHz |

*Ghi chú: Toàn bộ số liệu Phase 9 được đối chiếu trực tiếp từ kết quả chạy `make lint`/`make sim-all` ngày `2026-12-13` và các báo cáo trên đĩa tại `backend_flow/reports/`, `signoff_sta/reports/`, `gls_regression/logs/` và `signoff_power/` (tạo ngày `2026-12-12 23:39` đến `2026-12-13 00:28`).*

**Bảng 4.2: Các cổng nghiệm thu Phase 9 (Quality Gates)**

| Cổng Kiểm Tra | Nội Dung Kiểm Tra | Tiêu Chí Đạt (Passing Criteria) | Trạng Thái Thực Tế |
| :--- | :--- | :--- | :---: |
| **Gate 9.1** | **RTL Verification Gates** | `make lint` (`0` Errors, `0` Warnings); `make sim-all` (`9/9` TB PASS `100%`, `218` test points) | **PASS** (`2026-12-13`) |
| **Gate 9.2** | **100 MHz Physical & STA Signoff** | Innovus `0` DRC/Conn/Ant; Tempus Nominal & SRAM +10% derated Setup/Hold `FEP = 0`; `0` SI glitch | **PASS** (`+0.050 ns` / `+0.040 ns`, `0` FEP) |
| **Gate 9.3** | **Post-Route GLS & Power** | Xcelium `8/8` runs PASS (`-maxdelays` & `-mindelays`); VCD Power `100%` net coverage (`18535/18535`) | **PASS** (`8/8` PASS, `22.79 mW`) |
| **Gate 9.4** | **Documentation & Context Sync** | `PHASE9_PLAN.md`, `PROJECT_CONTEXT/`, `SPEC.md` (V3.2), `README.md`, `PROJECT_PHASES_SUMMARY.md` đồng bộ | **PASS** |

*Ghi chú: Trạng thái các Gate 9.1–9.3 phản ánh kết quả xác minh trên mã nguồn và báo cáo hiện có ngày `2026-12-13`.*

---

## 5. DANH MỤC ĐẦU RA & HẠNG MỤC CÒN LẠI TRƯỚC FOUNDRY TAPEOUT

### Đầu ra Phase 9 (Deliverables)
1. Mã nguồn RTL tối ưu 100 MHz tại 5 tệp cập nhật trong `rtl/core/` (`sync_2ff.v`, `core_top.v`, `stage_mem_wb.v`, `booth_multiplier_32b.v`, `stage_if.v`).
2. Luồng chạy tự động khép kín [`run_full_flow.sh`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/run_full_flow.sh) và cấu hình over-constrain [`synth_overconstrain.sdc`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/backend_flow/constraints/synth_overconstrain.sdc).
3. Hồ sơ signoff Cadence 100 MHz tại `backend_flow/outputs/innovus/`, `backend_flow/reports/`, `signoff_sta/reports/`, `gls_regression/logs/` và `signoff_power/reports/`.
4. Bộ tài liệu đồng bộ: [`PHASE9_PLAN.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/PHASE9_PLAN.md), [`PROJECT_CONTEXT/`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/PROJECT_CONTEXT/00_START_HERE.md), [`SPEC.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/SPEC.md) (V3.2.0), [`README.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/README.md) và [`PROJECT_PHASES_SUMMARY.md`](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/PROJECT_PHASES_SUMMARY.md).

### Hạng mục còn lại cần theo dõi trước khi gửi xưởng đúc (Foundry Tapeout)
1. **Merge GDS tế bào chuẩn (`sky130_scl_9T.gds`):** `backend_flow/outputs/innovus/riscv_core_top.gds` (`40.68 MB`) hiện mới merge GDS của macro SRAM và vẫn dùng LEF abstract cho standard cells (`backend_flow/reports/innovus/signoff_summary_100MHz.rpt:18-19`); cần cấp `sky130_scl_9T.gds` và kiểm tra lại LVS/DRC mức foundry.
2. **Giải trình OpenRAM `max_transition` & `min_capacitance`:** OpenRAM `.lib` đặt `max_transition = 0.040 ns` trên `addr0`/`addr1`/`wmask0` trong khi slew thực tế là `0.052–0.071 ns` (`38` FEP); các chân `QN` bỏ trống của DFF gây `1,644` FEP `min_capacitance` (`-0.001`).
3. **Đồng bộ `report_project/` (tùy chọn) & vệ sinh Git:** `report_project/REPORT/REPORT_FINAL.md` đang ở snapshot `2026-12-04`; khi chuẩn bị commit lên Git cần cập nhật `.gitignore` để loại trừ artifact sinh tự động (`sim/work/`, `xcelium.d/`, `runs.zip`, `*.sdf.X`, `*.rpt`).
