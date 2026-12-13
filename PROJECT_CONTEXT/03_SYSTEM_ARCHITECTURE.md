# 03_SYSTEM_ARCHITECTURE — Kiến Trúc Hệ Thống

## 1. Phân cấp hệ thống từ Top-Level (`riscv_core_top`)

`riscv_core_top` (`rtl/core/core_top.v:9-579`) nối kết một macro SRAM 2KB nội bộ, một cầu nối APB Master, bộ đồng bộ reset + ngắt ngoài 2-FF, và 3 tầng đường ống xử lý lệnh.

```mermaid
flowchart LR
    EXT_RST["i_rst_n"] --> SYNC_RST["u_sync_rst_n (sync_2ff)"]
    EXT_IRQ["i_ext_irq / i_timer_irq"] --> SYNC_IRQ["u_sync_ext_irq / u_sync_timer_irq (sync_2ff)"]
    CLK["i_clk"] --> CORE_MODULES["Toàn bộ khối tuần tự & SRAM"]

    subgraph CORE ["riscv_core_top (rtl/core/core_top.v)"]
        IF["Stage 1: stage_if\n(PC, 2-word FIFO, RVC, BTFN, Early JAL)"]
        IFID["pipe_reg_if_id"]
        IDEX["Stage 2: stage_id_ex\n(Decoder, RF, Imm, ALU, MUL-8T, SIMD, BRMP)"]
        EXMEM["pipe_reg_ex_mem"]
        MEMWB["Stage 3: stage_mem_wb\n(be_gen, st_align, load_align, WB MUX)"]
        FWD["forwarding_unit\n(Single-stage WB->ID/EX + Load-Use)"]
        HZ["hazard_unit\n(Stall/Flush, Trap Grant, Safe Commit)"]
        CSR["CSR_Unit (csr.v)"]
        SRAM["u_sram_2kb\n2KB Dual-Port 1RW1R\nPort1=IF, Port0=Data(Stage2->3)"]
        APB["apb_bridge\n(AMBA 4 APB Master)"]
    end

    IF --> IFID --> IDEX --> EXMEM --> MEMWB
    MEMWB -->|w_fwd_data| FWD
    MEMWB -->|w_wb_data / w_wb_we| IDEX
    SRAM -->|Port 1 dout1| IF
    IDEX -->|addr0/din0/csb0/web0| SRAM
    SRAM -->|Port 0 dout0| MEMWB
    MEMWB <-->|0x40xx_xxxx| APB
    SYNC_IRQ --> CSR
    CSR <--> HZ
    HZ --> IF & IFID & IDEX & EXMEM & MEMWB
```

*Nguồn đối chiếu:* `rtl/core/core_top.v:164-580`.

## 2. Cơ chế hoạt động từng tầng đường ống

### Tầng 1 — Instruction Fetch (`rtl/core/stage_if.v`)
- **Nạp SRAM Port 1:** Phát địa chỉ `o_imem_addr` và `o_imem_cen` (`stage_if.v:187-192`). SRAM `sky130_sram_2kbyte_1rw1r_32x512_8` lấy mẫu input tại `posedge clk1` và xuất `dout1` tại `negedge clk1` (`sky130_sram_2kbyte_1rw1r_32x512_8.v:65-107`).
- **Prefetch FIFO 2-entry & Aligner (Decoupled Payload):** Chứa tối đa 2 word 32-bit (`r_fifo_data[1:0]`, `stage_if.v:88-105`), hỗ trợ giải nén lệnh 16-bit RV32C (`rvc_decompressor`) với 0 chu kỳ trễ và ghép lệnh 32-bit nằm vắt qua ranh giới word (`w_unaligned = r_pc[1]`). Ở Phase 9, block cập nhật `r_fifo_data[0:1]` được tách riêng không phụ thuộc `w_redirect` (`stage_if.v:258-291`) để loại bỏ race từ `dout1` (vì `r_fifo_valid` tự về `2'b00` khi redirect).
- **Chuyển hướng luồng sớm, RVC Bypass & BRMP 2 chu kỳ:**
  - Early JAL & dự đoán tĩnh BTFN (nhánh lùi đoán taken, nhánh tiến đoán not taken) dùng nhánh **RVC Decompressor Bypass** giải mã trực tiếp `C.J/C.JAL` và `C.BEQZ/C.BNEZ` từ `w_hw0` song song với `u_rvc_dec` (`stage_if.v:136-158`), kết hợp pre-mux immediate và bộ cộng song song `w_if_fnext_raw = (r_pc + 32'd4) + w_if_imm` (`stage_if.v:161-172, 207`).
  - Mức ưu tiên redirect (`stage_if.v:78-83`): (1) `i_csr_pc_sel` (Trap/MRET), (2) `r_redirect_valid` (JALR hoặc Branch Mispredict từ Stage 2; `r_redirect_target` chọn theo tín hiệu sớm `i_jalr_en` tại `stage_if.v:65` để bỏ `o_branch_mispredict` khỏi mux select, kèm flush 2 chu kỳ trong `hazard_unit.v:93-104`), (3) `w_if_redirect`.

### Tầng 2 — Decode & Execute (`rtl/core/stage_id_ex.v`)
- **Giải mã & Register File:** `instruction_decoder` (`instruction_decoder.v`) giải mã RV32I, RV32M (4 lệnh nhân), `smdot.i8`, CSR/System; `register_file` (`register_file.v`) đọc bất đồng bộ 2 cổng, ghi đồng bộ `posedge i_clk` từ Tầng 3 (`w_wb_data`, `x0` cứng bằng `0`).
- **Forwarding & Load-to-Use:** `forwarding_unit` (`forwarding_unit.v:50-95`) chuyển tiếp `w_fwd_data` từ Tầng 3 về Operand A, Operand B và Store Data (`FWD_EX_MEM = 2'b10`, `core_top.v:347-348`); phát hiện Load-to-Use (`o_stall_load_use`) để chèn 1 chu kỳ stall.
- **Đơn vị thực thi:**
  - `alu.v`: Dùng chung 1 bộ cộng/trừ 33-bit cho ADD/SUB/SLT/SLTU; có cổng gating dữ liệu ngõ vào `w_alu_active` (`stage_id_ex.v:263-265`).
  - `booth_multiplier_32b.v`: Bộ nhân tuần tự 4-bit/chu kỳ (8 chu kỳ `S_CALC`, `r_cnt` 0..7), khởi động bị khóa bởi `~i_stall_load_use` (`stage_id_ex.v:292`), và tại `S_DONE` luôn quay về `S_IDLE` vô điều kiện (`booth_multiplier_32b.v:110-114`) để tránh tái kích hoạt ảo.
  - `simd_mac_unit.v`: 4 bộ nhân 8x8 có dấu song song + cây cộng 2 tầng, trả kết quả 32-bit trong 1 chu kỳ (`simd_mac_unit.v:15-45`).
- **Khởi tạo truy cập SRAM Port 0 sớm:** Để khớp SRAM đồng bộ 1 chu kỳ, tín hiệu điều khiển Port 0 (`w_sram_csb0`, `w_sram_web0`, `w_sram_wmask0`, `w_sram_addr0 = w_id_ex_mem_addr[10:2]`, `w_sram_din0`) được tạo ngay từ Tầng 2 (`core_top.v:167-190`), còn dữ liệu đọc `dout0` được căn chỉnh và ghi trả ở Tầng 3 (`stage_mem_wb.v:88-107`).

### Tầng 3 — Memory Access, CSR & Write-Back (`rtl/core/stage_mem_wb.v`, `csr.v`, `apb_bridge.v`)
- Phân tách địa chỉ MMIO (`w_ex_is_device = (i_ex_result[31:24] == 8'h40)`, `stage_mem_wb.v:60`) với vùng SRAM.
- Kiểm tra vượt biên SRAM: `w_sram_oob_error = ~w_ex_is_device & (w_dmem_addr[31:11] != 21'd0) & (w_ex_mem_mem_read | w_ex_mem_mem_write) & w_ex_mem_valid` (`core_top.v:130`) -> kích hoạt `mcause = 5` (Load Access Fault) hoặc `7` (Store Access Fault) và lưu địa chỉ lỗi vào `mtval` (`csr.v:134-136`).
- **Fast Forwarding Output (`stage_mem_wb.v:53, 111`):** Bổ sung `o_fwd_data = i_result_src[1] ? (i_result_src[0] ? i_csr_data : i_pc_plus_4) : i_ex_result;` cấp `w_fwd_data` cho forwarding, loại nhánh `load_align` (`w_formatted_rdata`) khỏi đường chuyển tiếp về `stage_id_ex` nhằm cắt đường trễ từ `u_sram_2kb/dout0`.
- `apb_bridge.v`: FSM 3 trạng thái `S_IDLE -> S_SETUP -> S_ACCESS`, hỗ trợ `i_apb_pready` wait states và `i_apb_pslverr`.

## 3. Miền xung nhịp, Reset & Mô hình Trap (`CONFIRMED`)

- **Clock duy nhất:** `i_clk` cấp trực tiếp cho toàn bộ lõi và cả 2 cổng SRAM (`clk0`, `clk1`). Lưu ý SRAM lấy mẫu đầu vào ở `posedge` và đọc/ghi nội bộ ở `negedge` (`sky130_sram_2kbyte_1rw1r_32x512_8.v:46-107`).
- **Reset (bổ sung sau commit `8355b21`):** `core_top.v:195-201` thêm `u_sync_rst_n` (`sync_2ff` với `RST_VAL=0`, `i_async=1'b1`) tạo `w_rst_n_sync` (async-assert, sync-deassert) cấp cho toàn bộ submodule tuần tự; các chân reset tại submodule là active-low bất đồng bộ (`negedge i_rst_n`).
- **Safe Trap Commit Model (`hazard_unit.v:71, 114-115` & `csr.v:105-150`):**
  - Ngắt bất đồng bộ (`i_int_req`): chỉ nhận khi `i_valid == 1` và đợi xong APB (`~w_mem_busy`); cho phép lệnh Tầng 3 commit (`o_wb_en = 1`, `o_mem_en = 1`) và lưu `mepc = i_next_commit_pc` (`PC+2` hoặc `PC+4`).
  - Ngoại lệ đồng bộ (`i_exc_req`): hủy Tầng 3 (`o_mem_en = ~i_exc_req`, `o_wb_en = (~w_mem_busy) & (~i_exc_req)`), ngắt vòng lặp tổ hợp APB, và lưu `mepc = i_pc`.

## 4. Bản đồ bộ nhớ (`CONFIRMED`)

| Dải địa chỉ | Đích | Ghi chú nguồn |
|---|---|---|
| `0x0000_0000` – `0x0000_07FF` (2 KB) | `u_sram_2kb` (512 x 32-bit) | `firmware/link.ld:4`, `core_top.v:167, 188, 222` |
| `0x4000_0000` – `0x40FF_FFFF` (`addr[31:24] == 8'h40`) | AMBA 4 APB Master (`apb_bridge`) | `core_top.v:166`, `stage_mem_wb.v:59` |
| Địa chỉ khác khi Load/Store hợp lệ | Access Fault Trap (`mcause = 5 / 7`) | `core_top.v:129`, `csr.v:134-136` |
