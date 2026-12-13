# Báo Cáo Kỹ Thuật Đồ Án Tốt Nghiệp: Thiết Kế & Triển Khai Vi Xử Lý RISC-V 32-bit IoT & AI Accelerator Core (`riscv_core_top`)

- **Report Title:** Báo Cáo Kỹ Thuật Đồ Án Tốt Nghiệp: Thiết Kế & Triển Khai Vi Xử Lý RISC-V 32-bit IoT & AI Accelerator Core (`riscv_core_top`)
- **Report Type:** Báo cáo Đồ án Tốt nghiệp (Technical / Hardware RTL Report)
- **Generated:** `2026-12-04`
- **Spec Version:** `1.0` (`report_project/SPEC/SPEC_LOCKED.md`)
- **Evidence Version:** `1.0` (`report_project/EVIDENCE/EVIDENCE_MATRIX.md`)
- **Report Version:** `1.0`
- **Status:** `FINAL` (`11/11` QA Gates PASS — `report_project/QA/REPORT_QA.md`)
- **Mốc mã nguồn:** Git `main @ 8355b21` + bản cập nhật RTL (`rtl/core/core_top.v`, `rtl/core/sync_2ff.v` ngày `2026-12-03`) & bộ kiểm chứng chạy lại ngày `2026-12-04`

---

## MỤC LỤC

1. Chương 1: Tổng Quan Bài Toán, Yêu Cầu & Phạm Vi Thiết Kế
2. Chương 2: Kiến Trúc Tập Lệnh & Vi Kiến Trúc Lõi `riscv_core_top`
3. Chương 3: Thiết Kế Chi Tiết Các Khối RTL, Đường Ống, Bộ Nhớ & Ngoại Vi
4. Chương 4: Firmware Nhúng & Tối Ưu Hóa Phần Cứng – Phần Mềm
5. Chương 5: Kiểm Chứng Chức Năng RTL & Gate-Level Simulation (GLS)
6. Chương 6: Triển Khai Vật Lý ASIC Song Song (Luồng OpenLane v2 & Luồng Cadence 100 MHz)
7. Chương 7: Hạn Chế Kỹ Thuật, Rủi Ro & Hướng Phát Triển
8. Chương 8: Kết Luận & Tài Liệu Tham Khảo

---

# Chương 1: Tổng Quan Bài Toán, Yêu Cầu & Phạm Vi Thiết Kế

## 1.1 Bối cảnh và mục tiêu bài toán

Trong các hệ thống Internet vạn vật (IoT) cận biên và thiết bị nhúng thông minh (Edge AI / TinyML), vi điều khiển cần đáp ứng đồng thời ba yêu cầu: kích thước phần cứng nhỏ gọn, mật độ mã lệnh cao để vừa trong dung lượng SRAM hạn chế, và khả năng xử lý các phép toán nhân tích chập 8-bit (`INT8`) hiệu quả mà không phải trả chi phí cho một bộ tăng tốc NPU rời.

Đồ án thiết kế và triển khai lõi vi xử lý RISC-V 32-bit **`riscv_core_top`** (`rtl/core/core_top.v:9`) nhằm giải quyết trực tiếp bài toán trên trên nền tảng công nghệ bán dẫn **SkyWater 130nm (Sky130)**. Hệ thống kết hợp tập lệnh chuẩn công nghiệp **RV32IMC_Zicsr** với lệnh tùy biến Packed SIMD 4× INT8 (**`smdot.i8`**), bộ nhớ nội bộ 2KB Dual-Port SRAM và giao tiếp bus ngoại vi chuẩn **AMBA 4 APB Master**.

## 1.2 Thông số tổng quan và phạm vi thiết kế

**Bảng 1.1: Thông số kỹ thuật tổng quan của lõi `riscv_core_top`**

| Hạng mục | Thông số kỹ thuật | Nguồn xác thực |
|---|---|---|
| **Tên Top Module** | `riscv_core_top` | `rtl/core/core_top.v:9` |
| **Ngôn ngữ RTL** | Verilog-2001 (24 tệp thiết kế trong `rtl/`) | `rtl/core/*.v`, `rtl/bus/*.v`, `rtl/memory/*.v` |
| **Kiến trúc đường ống** | 3 tầng tuyến tính: `IF` → `ID/EX` → `MEM/WB` | `rtl/core/core_top.v:4-5` |
| **Tập lệnh (ISA)** | RV32I + RV32M (nhân phần cứng; `DIV/REM` bẫy Illegal) + RV32C (16-bit) + Zicsr + `smdot.i8` | `rtl/core/instruction_decoder.v:106-278` |
| **Bộ nhân số học** | Tuần tự 4-bit/chu kỳ (8 chu kỳ `S_CALC`) | `rtl/core/booth_multiplier_32b.v:3-108` |
| **Tăng tốc AI** | `smdot.i8`: 4 phép nhân INT8 có dấu + cây cộng 2 tầng trong 1 chu kỳ | `rtl/core/simd_mac_unit.v:6-45` |
| **Bộ nhớ nội bộ** | Macro SRAM 2KB Dual-Port `1RW1R` (`sky130_sram_2kbyte_1rw1r_32x512_8`) | `rtl/core/core_top.v:205-224` |
| **Bus ngoại vi** | AMBA 4 APB Master (`PADDR`, `PWRITE`, `PSTRB`, `PSEL`, `PENABLE`, `PWDATA`, `PRDATA`, `PREADY`, `PSLVERR`) | `rtl/bus/apb_bridge.v:3-32` |
| **Đặc quyền & Ngắt** | Machine-Mode CSR, đồng bộ 2-FF cho `i_ext_irq`, `i_timer_irq` và `i_rst_n` | `rtl/core/csr.v:3-55`, `rtl/core/core_top.v:194-200, 526-538` |

*Ghi chú: Toàn bộ thông số trong Bảng 1.1 được đối chiếu trực tiếp từ mã nguồn RTL hiện hành tại `/home/ngobinh/RISCV_IOT_AIACCELATOR/rtl/`.*

**Giới hạn ngoài phạm vi thiết kế:** Lõi hiện tại không triển khai phần cứng chia/lấy dư (`DIV/DIVU/REM/REMU`), không tích hợp JTAG Debug Module, không chèn chuỗi quét DFT scan (`backend_flow/missing_requirements.md:34`), và không bao gồm các khối ngoại vi slave (UART, GPIO, Timer) bên trong `riscv_core_top`.

---

# Chương 2: Kiến Trúc Tập Lệnh & Vi Kiến Trúc Lõi `riscv_core_top`

## 2.1 Kiến trúc tổng thể và phân cấp đường ống 3 tầng

Lõi `riscv_core_top` tổ chức thực thi lệnh theo cấu trúc 3 tầng tuyến tính tách rời (`rtl/core/core_top.v:254-488`):

1. **Tầng 1 — Instruction Fetch (`stage_if`):** Quản lý con trỏ lệnh `r_pc`, địa chỉ nạp `r_fetch_addr`, hàng đợi nạp trước 2-word Prefetch FIFO, bộ giải nén lệnh 16-bit `rvc_decompressor`, bộ tính đích nhảy sớm Early JAL và dự đoán nhánh tĩnh BTFN (Backward Taken, Forward Not Taken).
2. **Tầng 2 — Instruction Decode & Execute (`stage_id_ex`):** Gồm bộ giải mã `instruction_decoder`, bộ sinh hằng số tức thời `imm_gen`, tập thanh ghi `register_file` (32 × 32-bit), các MUX chuyển tiếp toán hạng, khối `alu`, bộ nhân `booth_multiplier_32b`, khối tăng tốc AI `simd_mac_unit` và bộ đánh giá điều kiện nhánh `branch_comparator`.
3. **Tầng 3 — Memory Access & Write-Back (`stage_mem_wb`):** Gồm `be_gen`, `st_align`, `load_align`, bộ phân tách vùng địa chỉ MMIO `0x40xx_xxxx` và bộ chọn ghi trả 4:1 (`w_wb_data`) cấp kết quả về tập thanh ghi và mạng chuyển tiếp `forwarding_unit`.

![Kiến trúc tổng thể lõi riscv_core_top](../OUTPUT/figures/fig1_top_architecture.png)

*Hình 2.1: Sơ đồ kiến trúc tổng thể và kết nối nội bộ các khối trong `riscv_core_top` (vẽ bằng Draw.io từ `rtl/core/core_top.v`).*

## 2.2 Tập lệnh hỗ trợ và lệnh tùy biến AI (`smdot.i8`)

**Bảng 2.1: Phân loại tập lệnh và cơ chế thực thi trong `instruction_decoder`**

| Nhóm lệnh | Mã hóa / Điều kiện giải mã | Cơ chế thực thi | Nguồn tham chiếu |
|---|---|---|---|
| **RV32I Base** | 40 lệnh số nguyên, logic, dịch bit, nhánh, nhảy, Load/Store byte/half/word (`OP_FENCE` xử lý như NOP) | Thực thi 1 chu kỳ tại `alu` / `branch_comparator` / `stage_if` (Early JAL) | `instruction_decoder.v:126-274` |
| **RV32M Nhân** | `OP_ARITHR` (`7'b0110011`), `funct7 = 7'b0000001`, `funct3 ∈ {000..011}` (`MUL/MULH/MULHSU/MULHU`) | `booth_multiplier_32b` tuần tự 8 chu kỳ `S_CALC`, khóa đường ống bằng `o_mul_busy` | `instruction_decoder.v:110-116`, `booth_multiplier_32b.v:98-108` |
| **RV32M Chia (Trap)** | `OP_ARITHR`, `funct7 = 7'b0000001`, `funct3 ∈ {100..111}` (`DIV/DIVU/REM/REMU`) | Tắt `o_reg_write`, bật `o_illegal_instr = 1` → bẫy `mcause = 2` | `instruction_decoder.v:117-120`, `csr.v:128-130` |
| **RV32C Nén 16-bit** | `i_c_instr[1:0] != 2'b11` (25 lệnh nén 16-bit) | Giải nén tổ hợp 0 chu kỳ tại `rvc_decompressor` sang chuẩn 32-bit ngay ở Tầng 1 | `stage_if.v:104, 117-123`, `rvc_decompressor.v:9-13` |
| **SIMD AI (`smdot.i8`)** | `OP_ARITHR` (`7'b0110011`), `funct7 = 7'b0000100`, `funct3 = 3'b100` | 4 bộ nhân 8×8 có dấu + cây cộng 2 tầng trong 1 chu kỳ: `RD = Σ(A_i × B_i)` (`i = 0..3`) | `riscv_core_defines.vh:77-78`, `simd_mac_unit.v:15-45` |
| **Zicsr & System** | `OP_SYSTEM` (`7'b1110011`): `ECALL`, `EBREAK`, `MRET`, `WFI`, `CSRRW/S/C/WI/SI/CI` | Thực thi đọc/ghi CSR tại Tầng 3 (`CSR_Unit`); lệnh ngoài danh mục bật `o_illegal_instr` | `instruction_decoder.v:244-267`, `csr.v:63-170` |

*Ghi chú: Mọi mã lệnh không khớp opcode hợp lệ đều kích hoạt `o_illegal_instr = 1` (`instruction_decoder.v:276-278`) và ghi mã lệnh lỗi vào `mtval` (`csr.v:130`).*

## 2.3 Bản đồ bộ nhớ và hệ thống thanh ghi CSR

**Bảng 2.2: Bản đồ phân vùng bộ nhớ hệ thống**

| Dải địa chỉ (32-bit) | Đích truy cập | Kích thước | Cơ chế bảo vệ | Nguồn |
|---|---|---|---|---|
| `0x0000_0000` – `0x0000_07FF` | `u_sram_2kb` (SRAM nội bộ) | 2 KB (512 × 32-bit) | Port 1: Instruction Fetch; Port 0: Data RW | `core_top.v:167, 205-224`, `link.ld:4` |
| `0x4000_0000` – `0x40FF_FFFF` | Ngoại vi AMBA 4 APB (`addr[31:24] == 8'h40`) | 16 MB không gian địa chỉ | Truyền qua `apb_bridge`; lỗi slave (`PSLVERR`) gây Access Fault | `core_top.v:166`, `stage_mem_wb.v:59`, `apb_bridge.v:123` |
| Các địa chỉ còn lại | Không ánh xạ (Unmapped) | — | `w_sram_oob_error = 1` khi Load/Store hợp lệ → bẫy `mcause = 5` (Load) hoặc `7` (Store), lưu địa chỉ vào `mtval` | `core_top.v:129`, `csr.v:134-136` |

*Ghi chú: Truy cập SRAM ngoài biên 2KB bị chặn ngay tại điều kiện `w_id_sram_req` (`core_top.v:168`), không phát ghi xuống macro SRAM.*

**Bảng 2.3: Danh mục thanh ghi CSR Machine-Mode hỗ trợ trong `CSR_Unit`**

| Địa chỉ CSR | Tên thanh ghi | Chức năng trong RTL | Nguồn |
|---|---|---|---|
| `0x300` | `mstatus` | Lưu bit cho phép ngắt toàn cục `MIE` (`bit[3]`) và trạng thái trước trap `MPIE` (`bit[7]`) | `csr.v:66, 102-103, 151-156` |
| `0x304` | `mie` | Mặt nạ cho phép ngắt ngoài `MEIE` (`bit[11]`) và ngắt timer `MTIE` (`bit[7]`) | `csr.v:67, 102-103` |
| `0x305` | `mtvec` | Địa chỉ nền trình phục vụ ngắt/ngoại lệ (căn lề 4-byte `{mtvec[31:2], 2'b00}` khi nhảy) | `csr.v:68, 111` |
| `0x340` | `mscratch` | Thanh ghi tạm phục vụ lưu ngữ cảnh kernel | `csr.v:69`, `Start.S:10` |
| `0x341` | `mepc` | Lưu `PC` (nếu ngoại lệ đồng bộ) hoặc `PC_next` (nếu ngắt bất đồng bộ) | `csr.v:70, 127, 145` |
| `0x342` | `mcause` | Mã nguyên nhân (`2`: Illegal, `3`: Breakpoint, `5/7`: Load/Store Access Fault, `11`: ECALL, `0x8000_000B`: Ext IRQ, `0x8000_0007`: Timer IRQ) | `csr.v:71, 128-149` |
| `0x343` | `mtval` | Lưu mã lệnh lỗi (`i_instr`), địa chỉ lỗi (`i_pc` / `i_alu_result`) hoặc `0` | `csr.v:72, 130-146` |
| `0x344` | `mip` | Chỉ đọc phản ánh trạng thái ngắt đang chờ `{20'd0, i_ext_irq, 3'd0, i_timer_irq, 7'd0}` | `csr.v:57, 73` |

*Ghi chú: Khi `rs1 = x0` với các lệnh `CSRRS`/`CSRRC`/`CSRRSI`/`CSRRCI`, decoder tự động hạ `o_csr_write = 0` (`instruction_decoder.v:261-263`) để tránh ghi ngoài ý muốn.*

---

# Chương 3: Thiết Kế Chi Tiết Các Khối RTL, Đường Ống, Bộ Nhớ & Ngoại Vi

## 3.1 Phân rã 24 tệp RTL trong hệ thống

**Bảng 3.1: Danh mục đầy đủ 24 tệp nguồn RTL trong `rtl/`**

| STT | Module / Tệp | Đường dẫn | Vai trò chức năng chính |
|---:|---|---|---|
| 1 | `riscv_core_defines.vh` | `rtl/defines/riscv_core_defines.vh` | Hằng số opcode, `funct3/7`, `ALU_*`, `CSR_*`, `EXC_*` |
| 2 | `riscv_core_top` | `rtl/core/core_top.v` | Module đỉnh kết nối SRAM, APB, sync 2-FF, 3 tầng pipeline, `hazard_unit`, `CSR_Unit` |
| 3 | `stage_if` | `rtl/core/stage_if.v` | Fetch SRAM Port 1, Prefetch FIFO 2-entry, align RVC, Early JAL, BTFN, BRMP 2 chu kỳ |
| 4 | `rvc_decompressor` | `rtl/core/rvc_decompressor.v` | Giải nén tổ hợp 16-bit RV32C → 32-bit RV32I |
| 5 | `pipe_reg_if_id` | `rtl/core/pipe_reg_if_id.v` | Thanh ghi pipeline IF → ID/EX, chốt `o_fwd_rs1/2` (`keep="true"`) |
| 6 | `stage_id_ex` | `rtl/core/stage_id_ex.v` | Tổ hợp Decode, RF, Forwarding MUX, ALU, MUL-8T, SIMD MAC, Branch, `o_mem_addr` |
| 7 | `instruction_decoder` | `rtl/core/instruction_decoder.v` | Giải mã RV32I/M/SIMD/System, phát hiện lệnh sai & tạo `o_alu_enable`, `o_rs1/2_used` |
| 8 | `register_file` | `rtl/core/register_file.v` | 31 thanh ghi 32-bit (`x0` cứng = 0), 2 cổng đọc bất đồng bộ, 1 cổng ghi đồng bộ `posedge` |
| 9 | `imm_gen` | `rtl/core/imm_gen.v` | Sinh immediate mở rộng dấu cho I, S, B, U, J |
| 10 | `alu` | `rtl/core/alu.v` | ALU 32-bit dùng chung 1 bộ cộng/trừ 33-bit, xuất cờ `zero/negative/carry/overflow` |
| 11 | `booth_multiplier_32b` | `rtl/core/booth_multiplier_32b.v` | Bộ nhân tuần tự 4-bit/chu kỳ (FSM `S_IDLE/S_CALC/S_DONE`, 8 chu kỳ) |
| 12 | `simd_mac_unit` | `rtl/core/simd_mac_unit.v` | Bộ nhân tích chập Packed SIMD 4× INT8 1 chu kỳ (`smdot.i8`) |
| 13 | `branch_comparator` | `rtl/core/branch_comparator.v` | Đánh giá 6 điều kiện nhánh (`BEQ/BNE/BLT/BGE/BLTU/BGEU`) từ cờ ALU |
| 14 | `pipe_reg_ex_mem` | `rtl/core/pipe_reg_ex_mem.v` | Thanh ghi pipeline ID/EX → MEM/WB (dữ liệu thực thi, store, `rs1_data/addr`, CSR, traps) |
| 15 | `stage_mem_wb` | `rtl/core/stage_mem_wb.v` | Giao tiếp DMEM/APB, align Load/Store, Write-Back MUX 4:1 (`EX/Mem/PC+4/CSR`) |
| 16 | `be_gen` | `rtl/core/be_gen.v` | Sinh mặt nạ byte ghi 4-bit cho `SB`/`SH`/`SW` |
| 17 | `st_align` | `rtl/core/st_align.v` | Căn chỉnh dữ liệu ghi theo lane byte/halfword/word |
| 18 | `load_align` | `rtl/core/load_align.v` | Trích xuất và mở rộng dấu/không dấu dữ liệu đọc (`LB/LBU/LH/LHU/LW`) |
| 19 | `forwarding_unit` | `rtl/core/forwarding_unit.v` | Chuyển tiếp `w_wb_data` về Tầng 2 (`o_forward_a/b/store`) & phát hiện Load-to-Use |
| 20 | `hazard_unit` | `rtl/core/hazard_unit.v` | Điều khiển stall/flush, 2-cycle redirect flush, trap grant và gating `o_mem_en`/`o_wb_en` |
| 21 | `CSR_Unit` | `rtl/core/csr.v` | Quản lý thanh ghi đặc quyền Machine-Mode, ưu tiên ngoại lệ/ngắt và `MRET` |
| 22 | `sync_2ff` | `rtl/core/sync_2ff.v` | Bộ đồng bộ hóa 2-FF (`ASYNC_REG="TRUE", keep="true"`) cho IRQ và Reset |
| 23 | `apb_bridge` | `rtl/bus/apb_bridge.v` | Cầu nối chuẩn AMBA 4 APB Master (`S_IDLE/S_SETUP/S_ACCESS`) hỗ trợ `PREADY`/`PSLVERR` |
| 24 | `sky130_sram_2kbyte_1rw1r_32x512_8` | `rtl/memory/sky130_sram_2kbyte_1rw1r_32x512_8.v` | Mô hình hành vi Verilog macro SRAM 2KB OpenRAM |

*Ghi chú: Các tệp liệt kê khớp 100% với danh sách `RTL_SRCS` trong `Makefile:39-44`.*

## 3.2 Các cơ chế vi kiến trúc trọng tâm

1. **Cấp phát truy cập SRAM half-cycle (Port 0 & Port 1):** Macro `sky130_sram_2kbyte_1rw1r_32x512_8` lấy mẫu địa chỉ/tín hiệu điều khiển tại `posedge clk` và xuất dữ liệu `dout0/dout1` tại `negedge clk` (`sky130_sram_2kbyte_1rw1r_32x512_8.v:46-107`). Để giữ mô hình Load/Store 1 chu kỳ trong đường ống 3 tầng, tín hiệu Port 0 (`w_sram_csb0`, `w_sram_web0`, `w_sram_wmask0`, `w_sram_addr0 = w_id_ex_mem_addr[10:2]`, `w_sram_din0`) được kích hoạt ngay từ Tầng 2 (`core_top.v:166-190`), còn dữ liệu đọc `dout0` được căn chỉnh và ghi trả ở Tầng 3 (`stage_mem_wb.v:87-109`).
2. **Cô lập critical path chuyển hướng (2-Cycle BRMP/JALR) & Địa chỉ LSU:**
   - Trong `stage_if.v:53-64`, `i_branch_mispredict` và `i_jalr_en` từ Tầng 2 được chốt vào thanh ghi `r_redirect_valid` / `r_redirect_target` trước khi điều khiển địa chỉ `o_imem_addr` tới Port 1 SRAM. `hazard_unit` đồng bộ flush `pipe_reg_if_id` trong 2 chu kỳ thông qua `r_redirect_pipe_flush` (`hazard_unit.v:93-104`).
   - Trong `stage_id_ex.v:339`, đường địa chỉ bộ nhớ `o_mem_addr` nối thẳng từ `w_alu_result` (thay vì sau MUX kết quả bộ nhân/SIMD), loại bỏ đường trễ giả từ bộ nhân vào chân `addr0` của SRAM.
3. **Chuyển tiếp dữ liệu và khóa an toàn bộ nhân:**
   - `forwarding_unit` phát tín hiệu chuyển tiếp dữ liệu ghi trả hoàn chỉnh `w_wb_data` (bao gồm cả kết quả ALU, Load, MUL, CSR và địa chỉ JAL `PC+4`) từ Tầng 3 về Tầng 2 (`core_top.v:343-347`).
   - Khi có xung đột Load-to-Use (`o_stall_load_use = 1`), `stage_id_ex.v:292` khóa tín hiệu khởi động bộ nhân (`w_mul_start = w_mul_valid & i_valid & ~i_stall_load_use`) để bộ nhân không chốt toán hạng chưa nạp xong.
4. **Safe Trap Commit Model & Khử vòng lặp tổ hợp APB:**
   - `hazard_unit.v:71, 114-115` quy định: `o_trap_taken = i_exc_req | (i_int_req & ~w_mem_busy)`, `o_mem_en = ~i_exc_req` và `o_wb_en = (~w_mem_busy) & (~i_exc_req)`.
   - Khi xảy ra **ngắt bất đồng bộ** (`i_int_req`), `o_wb_en` và `o_mem_en` vẫn giữ mức `1`, cho phép lệnh đang ở Tầng 3 hoàn tất ghi trả và `CSR_Unit` lưu `mepc = i_next_commit_pc` (`PC_next`). Khi xảy ra **ngoại lệ đồng bộ** (`i_exc_req`), lệnh Tầng 3 bị hủy (`o_wb_en = 0`, `o_mem_en = 0`) và `mepc` lưu `i_pc`. Việc tách `o_mem_en` chỉ phụ thuộc `~i_exc_req` giúp loại bỏ hoàn toàn vòng lặp tổ hợp qua `apb_bridge` (`o_dmem_ready` → `w_mem_busy`).
5. **Đồng bộ hóa 2-FF cho Reset & Ngắt ngoài:**
   - Hai đường ngắt bất đồng bộ `i_ext_irq` và `i_timer_irq` đi qua hai khối `sync_2ff` (`core_top.v:526-538`) trước khi vào `CSR_Unit`.
   - Trong bản cập nhật ngày `2026-12-03`, `core_top.v:194-200` bổ sung `u_sync_rst_n` (`sync_2ff #(.WIDTH(1), .RST_VAL(0))` với `i_async = 1'b1`) tạo tín hiệu `w_rst_n_sync` (async-assert, sync-deassert) cấp cho toàn bộ các module tuần tự trong lõi nhằm đảm bảo recovery/removal timing khi giải phóng reset ở tần số 100 MHz.

![Giản đồ thời gian pipeline và trap](../OUTPUT/figures/fig3_pipeline_trap_waveform.png)

*Hình 3.1: Giản đồ thời gian minh họa độ trễ 2 chu kỳ giải phóng reset của `u_sync_rst_n`, cơ chế đọc half-cycle `dout1` của SRAM, chèn 1 chu kỳ stall Load-to-Use (`o_stall_load_use`) và mô hình commit an toàn khi có ngắt ngoài (`o_wb_en = 1`, `mepc = PC_next`) (vẽ bằng WaveDrom).*

---

# Chương 4: Firmware Nhúng & Tối Ưu Hóa Phần Cứng – Phần Mềm

## 4.1 Chuỗi khởi động `Start.S` và cấu trúc `link.ld` trong không gian 2KB

Do bộ nhớ nội bộ có dung lượng đúng **2 KB (`0x0000_0000` – `0x0000_07FF`)**, firmware được tổ chức gọn nhẹ trong `firmware/`:
- **`firmware/Start.S:4-46`:** Khởi tạo `_user_stack_top` vào `sp`, nạp `_kernel_stack_top` vào `mscratch`, gán địa chỉ `default_trap_handler` vào `mtvec`, vòng lặp xóa sạch vùng `.bss` (`_sbss` → `_ebss`), gọi `main()`, và dừng an toàn tại `infinity_loop`.
- **`firmware/link.ld:1-57`:** Cấu hình vùng `MEM (rwx)` dài `2K` tại `0x00000000`, sắp xếp tuần tự `.text` (`*(.init)` đứng đầu tại `0x000`), `.rodata`, `.data : ALIGN(4)` (cấp phát động ngay sau code/rodata, không gán cứng địa chỉ gây giới hạn dung lượng code), `.bss`, và dành 384 bytes trên đỉnh RAM cho Kernel Stack (`_kernel_stack_top = 0x0800`, `_user_stack_top = 0x0680`).

**Bảng 4.1: Quy hoạch phân vùng SRAM 2KB trong `firmware/link.ld`**

| Phân vùng / Ký hiệu | Địa chỉ / Quy tắc | Mục đích | Nguồn |
|---|---|---|---|
| `.text` (`*(.init)` + `*(.text*)`) | Bắt đầu từ `0x0000_0000`, căn 4 bytes | Vector khởi động `_start`, mã chương trình `main`, `swap`, `bubble_sort` | `firmware/link.ld:10-14` |
| `.rodata` & `.data` | Cấp phát động ngay sau `.text`, `ALIGN(4)` | Hằng số và mảng dữ liệu khởi tạo (`_my_array_start`) | `firmware/link.ld:17-31` |
| `.bss` (`_sbss` → `_ebss`) | Ngay sau `.data`, `ALIGN(4)` | Biến toàn cục chưa khởi tạo, được `Start.S` xóa về 0 | `firmware/link.ld:34-44` |
| User Stack (`_user_stack_top`) | `0x0680` (phát triển xuống dưới) | Ngăn xếp thực thi các hàm C thông thường | `firmware/link.ld:56` |
| Kernel Stack (`_kernel_stack_top`) | `0x0800` (384 bytes từ `0x0680`–`0x0800`) | Ngăn xếp ngữ cảnh ngắt/bẫy (lưu trong `mscratch`) | `firmware/link.ld:51-56`, `Start.S:9-10` |

*Ghi chú: Chương trình thử nghiệm `firmware/bublesoft.c:20-25` sắp xếp mảng 10 phần tử `{42, 15, 77, 8, 23, 57, 86, 11, 43, 64}` tăng dần.*

## 4.2 Cấu hình biên dịch (`Makefile`)

`Makefile:61-67` biên dịch firmware bằng `riscv64-unknown-elf-gcc` với kiến trúc `-march=rv32ic_zicsr -mabi=ilp32 -O2` kết hợp hai cờ tối ưu căn chỉnh `-falign-loops=4 -falign-functions=4` nhằm đưa đầu hàm và đầu vòng lặp về ranh giới 4-byte, tối đa hóa hiệu suất nạp từ Prefetch FIFO của `stage_if`, sau đó xuất `firmware.elf`, `firmware.asm` (`objdump -d`) và `memfile.hex` (`objcopy -O verilog --verilog-data-width=4`).

---

# Chương 5: Kiểm Chứng Chức Năng RTL & Gate-Level Simulation (GLS)

## 5.1 Kết quả chạy lại Linting & QuestaSim Regression trên RTL hiện hành (`2026-12-04`)

Để đảm bảo bằng chứng phản ánh chính xác mã nguồn RTL sau bản cập nhật `u_sync_rst_n` (`rtl/core/core_top.v`, `rtl/core/sync_2ff.v`), toàn bộ lệnh kiểm chứng tĩnh và hồi quy RTL đã được **chạy lại trực tiếp** vào ngày `2026-12-04`:

**Bảng 5.1: Kết quả chạy lại `make lint` và `make sim-all` ngày `2026-12-04`**

| STT | Công cụ / Testbench | Tập tin nguồn | Kết quả quan sát (`2026-12-04`) | Ghi chú kỹ thuật |
|---:|---|---|---|---|
| — | **Verilator 5.024 (`make lint`)** | 24 tệp trong `rtl/` | **PASS (`0` Errors, `0` Warnings)** | Không tắt cảnh báo `UNOPTFLAT` (`Makefile:194-203`) |
| 1 | `tb_bubble_sort` | `tb/tb_bubble_sort.v` | **PASS** (`472` cycles, `344` instrs, **CPI = `1.372`**, **IPC = `0.729`**) | Mảng `[8, 11, 15, 23, 42, 43, 57, 64, 77, 86]` đúng hoàn toàn; tăng +2 chu kỳ so với mốc `470` cũ do trễ 2-FF của `u_sync_rst_n` |
| 2 | `tb_phase2_math_ai` | `tb/tb_phase2_math_ai.v` | **PASS (`113/113`, `0` Errors)** | 8 test nhân RV32M + 5 test góc `smdot.i8` + 100 test ngẫu nhiên |
| 3 | `tb_phase3_hazards` | `tb/tb_phase3_hazards.v` | **PASS (`16/16`, `0` Errors)** | Forwarding EX/MEM, Load-to-Use stall, Store data forwarding, Branch mispredict |
| 4 | `tb_rvc_decompressor` | `tb/tb_rvc_decompressor.v` | **PASS (`31/31`, `0` Errors)** | Kiểm tra giải mã 16-bit RV32C ở cả 3 Quadrant và lệnh reserved |
| 5 | `tb_rvc_pipeline` | `tb/tb_rvc_pipeline.v` | **PASS (`6/6`, `0` Errors)** | Thực thi xen kẽ lệnh 16-bit và 32-bit lệch biên word |
| 6 | `tb_ai_benchmark` | `tb/tb_ai_benchmark.v` | **PASS (`24` cycles, Speedup `13.33×`)** | Thực thi 16 MAC INT8 với `smdot.i8` (so với ước lượng ~320 chu kỳ scalar; tăng +2 chu kỳ khởi động từ `u_sync_rst_n`) |
| 7 | `tb_phase5_datapath_p0` | `tb/tb_phase5_datapath_p0.v` | **PASS (`10/10`, `0` Errors)** | Đóng kín P0-1 (CSR read), P0-2 (CSR rs1), P0-3 (MUL stall gating), P0-4 (JAL PC+4 FWD) |
| 8 | `tb_phase6_control_traps` | `tb/tb_phase6_control_traps.v` | **PASS (`9/9`, `0` Errors)** | Đóng kín P0-5 (Safe IRQ commit), P0-6 (APB wait-state), P0-7 (DIV trap), R-12 (OOB 2KB), R-17 (`mtval`) |
| 9 | `tb_isa_compliance` | `tb/tb_isa_compliance.v` | **PASS (`31/31`, `0` Errors)** | Kiểm tra đầy đủ `LUI`, `AUIPC`, Shifts, Logic, `SLT/SLTU`, `BLTU/BGEU`, `SB/SH/SW`, `LB/LBU/LH/LHU/LW` |

*Ghi chú: Tổng cộng 9/9 testbench trong QuestaSim 2021.2_1 (gồm `216` assertions có hướng dẫn và `2` benchmark toàn trình) đạt `0 Errors, 0 Warnings` (`report_project/sim_all_20261204.log`).*

## 5.2 Kết quả kiểm chứng Post-Route Gate-Level Simulation (Cadence Xcelium 100 MHz)

Trên nhánh triển khai Cadence 100 MHz (`backend_flow/outputs/innovus/riscv_core_top_postroute.v` kèm back-annotation `riscv_core_top_postroute.sdf`), bộ hồi quy `gls_regression/run_gls_regression.sh` thực thi 4 bộ testbench × 2 góc trễ (`-maxdelays` và `-mindelays`) tại xung nhịp **100 MHz (`10.0 ns`)**.

**Bảng 5.2: Kết quả Xcelium Post-Route GLS 100 MHz (quan sát từ `gls_regression/logs/`, ngày `2026-12-03`)**

| Suite | Testbench nguồn | `-maxdelays` (Slow) | `-mindelays` (Fast) | Số lượng checks / Chu kỳ & Kiểm tra SDF |
|---|---|---|---|---|
| `bubble` | `gls_regression/tb_gls_100MHz.v` | **PASS** (`414 cycles`) | **PASS** (`414 cycles`) | Sắp xếp hoàn chỉnh mảng 10 phần tử tại SRAM; `SDFNET = 0` |
| `ai` | `gls_regression/tb_gls_ai_benchmark.v` | **PASS** (`23 cycles`) | **PASS** (`23 cycles`) | `Memory[0xA0] = 76` khớp golden cho 16-element INT8 `smdot.i8`; `SDFNET = 0` |
| `rv32im` | `gls_regression/tb_gls_isa_rv32im.v` | **PASS** (`22/22`, `217 cycles`) | **PASS** (`22/22`, `217 cycles`) | RV32I + RV32M (`MUL/MULH/MULHSU/MULHU`, Load-Use → MUL) + RV32C unaligned; `SDFNET = 0` |
| `system` | `gls_regression/tb_gls_system.v` | **PASS** (`8/8`, `135 cycles`) | **PASS** (`8/8`, `135 cycles`) | CSR `mtval`, DIV trap, IRQ commit & `MRET`, SRAM OOB `mcause=5`, APB MMIO wait-states; `SDFNET = 0` |

*Ghi chú: Trong `tb_gls_100MHz.v:78` và `tb_gls_ai_benchmark.v:137`, tín hiệu bất đồng bộ `rst_n` được thả ở thời điểm `+1 ns` sau `posedge clk` (tạo margin `9.0 ns` trước `posedge clk` kế tiếp) để đảm bảo recovery margin qua chuỗi `u_sync_rst_n` trên netlist post-route.*

![Tổng hợp luồng kiểm chứng và hai luồng triển khai vật lý song song](../OUTPUT/figures/fig2_dual_backend_flow.png)

*Hình 5.1: Sơ đồ luồng kiểm chứng RTL (chạy lại `2026-12-04`) và hai luồng triển khai ASIC song song trên SkyWater 130nm (vẽ bằng Draw.io).*

---

# Chương 6: Triển Khai Vật Lý ASIC Song Song (Luồng OpenLane v2 & Luồng Cadence 100 MHz)

Dự án sở hữu hai hồ sơ triển khai vật lý trên tiến trình **SkyWater 130nm** với **hai bộ công cụ EDA, hai thư viện standard cell (track khác nhau), hai kịch bản floorplan và hai bộ ràng buộc thời gian khác nhau**. Theo đúng phạm vi báo cáo đã khóa, hai luồng được trình bày **song song và độc lập** theo đúng ngữ cảnh kỹ thuật của từng luồng, không thực hiện so sánh hơn-kém trực tiếp.

## 6.1 Luồng A: OpenLane v2 (Mốc commit `8355b21`, tháng 10/2026)

* **Thư viện & Ràng buộc:** Standard cell `sky130_fd_sc_hd`, Macro SRAM `sky130_sram_2kbyte_1rw1r_32x512_8` đặt tại tọa độ `[50, 50]` (`config.json:50-72`), tệp ràng buộc `riscv_core_top.sdc` với chu kỳ mục tiêu **`12.0 ns` (`83.33 MHz`)**, `max_transition = 1.50 ns`, `max_fanout = 12`, `max_capacitance = 0.20 pF`.
* **Lưu ý phiên bản RTL:** Chạy trên RTL ở commit `8355b21` (chưa bao gồm sửa đổi `u_sync_rst_n` ngày `2026-12-03`).

**Bảng 6.1: Tổng hợp kết quả triển khai vật lý Luồng A — OpenLane v2 (`runs/phase8_pnr_signoff/`)**

| Nhóm chỉ số | Thông số quan sát | Giá trị | Nguồn đối chiếu (Tier 1) |
|---|---|---|---|
| **Tổng hợp (Yosys)** | Số lượng cells sau tổng hợp (pre-PnR) | `11,485` cells | `06-yosys-synthesis/reports/stat.rpt:15` |
| **Sau định tuyến (PnR)** | Tổng instances trước fill (`stdcell` + `1` macro) | `29,508` (`1,905` seq + `9,331` comb + `15,831` tap + `527` antenna + buf/inv) | `42-openroad-detailedrouting/or_metrics_out.json` |
| | Tổng instances sau fill insertion | `89,069` fill cells thêm vào | `50-openroad-fillinsertion/or_metrics_out.json` |
| | Diện tích Die / Core | `1,457,440 µm²` (`1.457 mm²`) / `1,415,050 µm²` (`1.415 mm²`) | `42-openroad-detailedrouting/or_metrics_out.json` |
| | Diện tích Stdcell / Macro SRAM | `167,010 µm²` / `284,538 µm²` (Tổng trước fill: `451,549 µm²`) | `42-openroad-detailedrouting/or_metrics_out.json` |
| | Routing DRC Violations & Wirelength | `0` DRC errors; Wirelength `862,962 µm`; `113,803` vias | `42-openroad-detailedrouting/or_metrics_out.json` |
| **Thời gian (OpenROAD STA)** | Setup WNS tại `nom_tt_025C_1v80` (`12.0 ns` SDC) | `-8.3878 ns` → `T_min = 20.3878 ns` (**`Fmax = 49.05 MHz`**) | `53-openroad-stapostpnr/summary.rpt` |
| | Hold WNS tại `nom_tt_025C_1v80` | `+0.1032 ns` (`0` Hold violations tại TT) | `53-openroad-stapostpnr/summary.rpt` |
| | Multi-corner Overall (SS/TT/FF min/nom/max) | Hold worst `-0.5159 ns` (`11` vio); Setup worst `-21.7055 ns` (trên `12.0 ns`) | `53-openroad-stapostpnr/summary.rpt` |
| **Nguồn & Công suất** | Worst IR Drop (`VPWR = 1.80 V`, TT) | `0.000577347 V` (`0.577 mV` ≈ **`0.032%` VDD**) | `54-openroad-irdropreport/or_metrics_out.json` |
| | Công suất ước lượng STA (`nom_tt_025C_1v80`, `1.80 V`) | **`17.92 mW`** (`Internal 80.5%`, `Switching 19.3%`, `Leakage 0.2%`) | `53-openroad-stapostpnr/nom_tt_025C_1v80/power.rpt` |
| **Đầu ra Layout** | Tệp đóng gói cuối (`final/`) | `riscv_core_top.gds` (`38 MB`), `riscv_core_top.def` (`23 MB`) | `runs/phase8_pnr_signoff/final/{gds,def}/` |

*Ghi chú: Báo cáo `PROJECT_PHASES_SUMMARY.md:185-186` trích số lượng `11,485` cells (là thống kê từ bước Yosys pre-PnR) và `Fmax = 49.04 MHz` (tương ứng `1000 / 20.3878 = 49.049 MHz` tại góc `nom_tt_025C_1v80`).*

## 6.2 Luồng B: Cadence Genus / Innovus / Tempus / Power (Mốc `2026-12-03`, Target 100 MHz)

* **Thư viện & Ràng buộc:** Standard cell 9-track **`sky130_scl_9T`** (`ss_1.62_125`, `tt_1.8_25`, `ff_1.98_0`), Macro SRAM OpenRAM (`TT_1p8V_25C` dùng chung trong MMMC), trích xuất ký sinh QRC (`qrc/qrcTechFile_RCgen`). Ràng buộc `backend_flow/constraints/functional.sdc` đặt xung nhịp **`10.0 ns` (`100 MHz`)**, `clock_uncertainty` `0.20 ns` (setup) / `0.05 ns` (hold), I/O budget `2.0 ns`, `max_transition = 0.35 ns`, `max_fanout = 32`, kèm false paths cho chân bất đồng bộ và đường half-cycle SRAM Load-to-Use đã bị chặn bởi `hazard_unit` (`functional.sdc:45-99`).
* **Floorplan:** Die `1100 µm × 850 µm` (`0.935 mm²`), lề core `50 µm` 4 phía (`Core = 1000 × 750 µm`), nối nguồn `vccd1 → VDD` và `vssd1 → VSS` (`backend_flow/common/project_config.tcl:61-65, 92-93`).

**Bảng 6.2: Tổng hợp kết quả triển khai vật lý & signoff Luồng B — Cadence 100 MHz (`2026-12-03`)**

| Giai đoạn / Công cụ | Thông số quan sát | Giá trị | Nguồn đối chiếu (Tier 1) |
|---|---|---|---|
| **Tổng hợp (Genus `23.17`)** | Leaf Instances (`ss_1.62_125`) | `12,185` (`1,887` sequential + `10,298` combinational) | `backend_flow/reports/genus/report_qor.rpt:30-33` |
| | Cell Area & Timing Slack | `465,510.827 µm²`; `0` violating paths (`VCLK +300.7 ps`, `sram_imem_fetch +300.4 ps`) | `backend_flow/reports/genus/report_qor.rpt:21-38` |
| **P&R (Innovus `23.37`)** | Instances & Area (Post-Route Hold Opt) | `18,259` instances (`564,102.161 µm²`), mật độ `60.35%`; tổng tính cả fillers là `39,362` | `report_qor_postroute.rpt:11`, `report_area_postroute.rpt:3`, `signoff_summary_100MHz.rpt:5` |
| | Kích thước Die / Core | `1100 × 850 µm` (`0.935 mm²`) / `1000 × 750 µm` (`0.750 mm²`) | `backend_flow/common/project_config.tcl:92-93` |
| | Timing Post-Route (Innovus) | Setup WNS = `+0.050 ns` (`FEP = 0`), Hold WNS = `+0.121 ns` (`FEP = 0`) | `backend_flow/reports/innovus/report_qor_postroute.rpt:11` |
| | Kiểm tra vật lý (DRC / Conn / Ant) | **`0` DRC**, **`0` Connectivity warnings**, **`0` Antenna violations** | `riscv_core_top_{drc,conn,antenna}.rpt` |
| **STA Signoff (Tempus `23.17`)** | **Nominal (OCV + CPPR + SI)** | Setup WNS = **`+0.028 ns`** (`TNS = 0`, `FEP = 0`, `Fmax_nom = 100.28 MHz`); Hold WNS = **`+0.128 ns`** (`FEP = 0`); SI Noise = **`0` glitch** | `signoff_sta/reports/timing_summary.rpt:10-26`, `si_noise.rpt:34-36` |
| | **Sensitivity (+10%/-10% SRAM Derate)** | Setup WNS = **`-0.023 ns`**, `TNS = -0.047 ns`, **`FEP = 5`** (`u_sram_2kb/clk1 → dout1[31] → u_stage_if_r_pc_reg[28]/D`); Hold WNS = `+0.128 ns` (`FEP = 0`) | `signoff_sta/reports/timing_summary_sram_derated.rpt:10-26`, `setup_late_sram_derated.rpt:8-72` |
| | DRV Checks (`all_violators.rpt`) | `max_transition`: `-0.039 ns` (`24` FEP, chủ yếu pin SRAM spec `0.040 ns`); `min_cap`: `-0.001` (`1679` FEP); `max_fanout`: `-22` (`47` FEP) | `signoff_sta/reports/timing_summary.rpt:33-38`, `all_violators.rpt:30-100` |
| **Power Signoff (Innovus VCD)** | VCD Activity (`ai_100MHz.vcd`, `VDD = 1.62 V`, `view_setup`) | Annotation **`20401/20401 = 100%`**, Total Power = **`26.16 mW`** (`Internal 15.57 mW [59.53%]`, `Switching 10.54 mW [40.28%]`, `Leakage 0.0472 mW [0.18%]`; SRAM `5.529 mW [21.14%]`) | `signoff_power/reports/power_ai_100MHz_vcd.rpt:26-101` |
| **Đầu ra Signoff** | Tệp tại `backend_flow/outputs/innovus/` | `riscv_core_top_postroute.v` (`2.64 MB`), `_lvs.v` (`4.30 MB`), `.def` (`3.35 MB`), `.spef` (`12.58 MB`), `.sdf` (`11.66 MB`), `.sdc` (`462 KB`), `.gds` (`41.36 MB`) | `backend_flow/reports/innovus/signoff_summary_100MHz.rpt:9-15` |

*Ghi chú: `riscv_core_top.gds` trong Luồng B mới hợp nhất GDS của macro SRAM; phần standard cells đang sử dụng LEF abstracts (`signoff_summary_100MHz.rpt:18-19`).*

---

# Chương 7: Hạn Chế Kỹ Thuật, Rủi Ro & Hướng Phát Triển

**Bảng 7.1: Tổng hợp các hạn chế kỹ thuật, bằng chứng và hướng khắc phục**

| ID | Hạn chế / Rủi ro phát hiện | Mức độ | Bằng chứng nguồn | Hướng giải quyết đề xuất |
|---|---|---|---|---|
| **LIM-01** | **Setup `-0.023 ns` (5 FEP) trên Luồng B khi áp derate SRAM +10%:** OpenRAM chỉ cung cấp `.lib` góc `TT_1p8V_25C`; dưới kiểm tra nhạy `+10%` late derate, đường half-cycle từ `u_sram_2kb/clk1 → dout1[31]` tới `u_stage_if_r_pc_reg[28]/D` âm `23 ps` tại `100 MHz`. | Trung bình–Cao | `signoff_sta/reports/timing_summary_sram_derated.rpt:10`, `setup_late_sram_derated.rpt:8-72` | Chạy ECO tối ưu buffer/logic trên đường `dout1 → r_pc`, hoặc đặt chu kỳ signoff `10.05–10.1 ns` (`~99 MHz`), hoặc characterize Liberty `SS` cho SRAM. |
| **LIM-02** | **GDSII của Luồng B dùng LEF abstract cho standard cells:** Chưa merge `sky130_scl_9T.gds` vào `riscv_core_top.gds`. | Cao (cho tapeout Cadence) | `backend_flow/reports/innovus/signoff_summary_100MHz.rpt:18-19` | Bổ sung `sky130_scl_9T.gds` và `streamOut.map` đầy đủ rồi chạy DRC/LVS mức Calibre/Magic trước tapeout. |
| **LIM-03** | **DRV flags & thiếu well-tap cell riêng trong `sky130_scl_9T_phyCells.lef`:** `max_transition` vượt trên các chân SRAM (do ngưỡng `0.040 ns` rất nhỏ trong `.lib` OpenRAM, thực tế `0.052–0.079 ns`), `min_capacitance` trên chân `QN` bỏ trống, và `missing_requirements.md:25` cảnh báo chưa chèn tapcell riêng. | Trung bình | `signoff_sta/reports/all_violators.rpt:30-100`, `backend_flow/missing_requirements.md:25` | Kiểm tra quy tắc well-tap của thư viện `sky130_scl_9T` và giảm transition trên `wmask0[0]` (`0.079 ns`). |
| **LIM-04** | **Chênh lệch đồng bộ giữa tài liệu cũ (`SPEC.md`, `README.md`, OpenLane2 `runs/`) và bản RTL mới:** `u_sync_rst_n` chưa được cập nhật vào `SPEC.md` và chưa chạy lại OpenLane2 trên bản RTL có `u_sync_rst_n`; các log Cadence ngày `03/12` chứa đường dẫn tuyệt đối của host cũ (`/home/binh/Desktop/riscv_project`). | Thấp–Trung bình | `git diff rtl/core/core_top.v`, `SPEC.md`, `signoff_power/reports/power_ai_100MHz_vcd.rpt:12-44` | Cập nhật `SPEC.md`, commit các file nguồn Cadence flow & RTL vào Git, chạy lại Luồng A nếu tiếp tục duy trì nhánh OpenLane2. |
| **LIM-05** | **Chưa tích hợp DFT Scan, JTAG Debug và các ngoại vi APB thực tế:** Thiết kế hiện tại tập trung vào lõi CPU + SRAM + APB Master interface. | Phạm vi mở rộng | `backend_flow/missing_requirements.md:34`, `rtl/core/core_top.v:26-35` | Tích hợp UART/GPIO/SPI/Timer qua APB interconnect và chèn DFT scan chain cho hướng phát triển SoC hoàn chỉnh. |

*Ghi chú: Ngoài ra, `Makefile:46` dùng wildcard `tb/*.v` nên khi xuất hiện `tb/tb_gls_100MHz.v` và `tb/tb_gls_ai_benchmark.v`, chúng cũng được `vlog` biên dịch cùng 9 RTL testbench (chạy sạch 0 lỗi 0 cảnh báo nhưng nên tách biệt rõ với `gls_regression/` để giữ sạch cây thư mục).*

---

# Chương 8: Kết Luận & Tài Liệu Tham Khảo

## 8.1 Kết luận chung

Đồ án đã thiết kế, kiểm chứng và triển khai thành công lõi vi xử lý 32-bit **`riscv_core_top`** (`RV32IMC_Zicsr + smdot.i8`) trên công nghệ SkyWater 130nm với đầy đủ bằng chứng xác thực:

1. **Hoàn thiện kiến trúc RTL 3 tầng (`24` tệp RTL):** Tích hợp bộ giải nén 16-bit RV32C + Prefetch FIFO 2-word, bộ nhân tuần tự 8 chu kỳ, đơn vị tăng tốc AI `smdot.i8` 1 chu kỳ, chuyển tiếp dữ liệu hoàn chỉnh từ Tầng 3 về Tầng 2, kiểm tra biên SRAM 2KB phần cứng, cầu nối AMBA 4 APB Master, Safe Trap Commit Model và bộ đồng bộ 2-FF cho ngắt ngoài và reset (`u_sync_rst_n`).
2. **Kiểm chứng RTL & GLS toàn diện:** Lần chạy lại trực tiếp ngày `2026-12-04` trên RTL hiện hành đạt **`0` lỗi / `0` cảnh báo Verilator lint** và **9/9 testbench QuestaSim PASS 100%** (`216` assertions có hướng dẫn + `2` benchmark: Bubble Sort `472` chu kỳ / `CPI = 1.372`; AI `smdot.i8` `24` chu kỳ / `Speedup = 13.33×`). Bộ hồi quy Xcelium Post-Route GLS `100 MHz` với SDF max/min đạt **8/8 runs PASS** (`SDFNET = 0`).
3. **Triển khai vật lý song song hai luồng:** Luồng OpenLane v2 (`sky130_fd_sc_hd`, `12.0 ns`) đạt `0` routing DRC, `49.05 MHz` (TT `1.80 V`), IR drop `0.032%`, công suất STA `17.92 mW`, xuất đầy đủ GDS `38 MB`. Luồng Cadence Genus/Innovus/Tempus (`sky130_scl_9T`, `10.0 ns / 100 MHz`) đạt `0` DRC/Connectivity/Antenna, nominal Setup WNS `+0.028 ns` / Hold `+0.128 ns`, `0` SI glitch, công suất AI VCD `26.16 mW` (`1.62 V`), đồng thời chỉ rõ 5 path `-0.023 ns` khi derate SRAM `+10%` và yêu cầu merge `sky130_scl_9T.gds` trước tapeout.

## 8.2 Tài liệu tham khảo nội bộ (Traceability Index)

* [1] Mã nguồn RTL lõi: `rtl/defines/riscv_core_defines.vh`, `rtl/core/*.v`, `rtl/bus/apb_bridge.v`, `rtl/memory/sky130_sram_2kbyte_1rw1r_32x512_8.v`
* [2] Firmware & Build: `firmware/Start.S`, `firmware/bublesoft.c`, `firmware/link.ld`, `Makefile`
* [3] Đặc tả & Kế hoạch 8 pha: `SPEC.md`, `README.md`, `PROJECT_PHASES_SUMMARY.md`, `PHASE1_PLAN.md`..`PHASE8_PLAN.md`
* [4] Nhật ký kiểm chứng RTL chạy lại (`2026-12-04`): `report_project/sim_all_20261204.log`
* [5] Hồ sơ Luồng A (OpenLane v2): `config.json`, `riscv_core_top.sdc`, `runs/phase8_pnr_signoff/`
* [6] Hồ sơ Luồng B (Cadence `2026-12-03`): `backend_flow/`, `gls_regression/logs/`, `signoff_sta/reports/`, `signoff_power/reports/`
* [7] Bộ tri thức ngữ cảnh dự án: `PROJECT_CONTEXT/00_START_HERE.md` .. `10_CHANGELOG.md`
