# RISC-V IoT & AI Accelerator Core

[![Language](https://img.shields.io/badge/Language-Verilog--2001-blue.svg)](#)
[![ISA](https://img.shields.io/badge/ISA-RV32IC__Zicsr__M%20%2B%20SIMD-green.svg)](#)
[![Simulator](https://img.shields.io/badge/Simulator-QuestaSim%20%7C%20Verilator-orange.svg)](#)
[![Technology](https://img.shields.io/badge/PDK-SkyWater%20130nm-red.svg)](#)
[![Verification](https://img.shields.io/badge/Regression-9%2F9%20PASS%20(100%25)-brightgreen.svg)](#)

Lõi vi xử lý RISC-V 32-bit hiệu năng cao với kiến trúc đường ống 3 tầng tuyến tính (**3-Stage Linear Pipeline**), tích hợp bộ nhân tuần tự Radix-16 8 chu kỳ (RV32M), bộ tăng tốc AI Packed SIMD 4x INT8 1 chu kỳ (`smdot.i8`), bộ giải nén tập lệnh nén 16-bit RV32C, khối CSR Machine-Mode tích hợp mô hình bẫy ngắt an toàn, bộ nhớ nội bộ 2KB Dual-Port SRAM SkyWater 130nm có bảo vệ biên phần cứng, và cầu nối bus AMBA 4 APB Master hỗ trợ wait-states dành cho các ứng dụng Edge IoT và AI Accelerator.

---

## 🌟 Tính Năng Nổi Bật (Key Features)

- **Tập lệnh hoàn chỉnh (ISA):**
  - **RV32I Base Integer:** Đầy đủ 40 lệnh số nguyên cơ bản (Arithmetic, Logic, Shifts, Branches, Jumps, Sub-word Memory Access).
  - **RV32M Extension:** 4 lệnh nhân phần cứng 32x32 (`MUL`, `MULH`, `MULHSU`, `MULHU`). Các lệnh chia/lấy dư (`DIV/REM`) được bẫy chính xác thành ngoại lệ Illegal Instruction (`mcause = 2`).
  - **RV32C Extension:** Bộ giải nén song song `rvc_decompressor` kết hợp hàng đợi đệm Prefetch FIFO 2-word, nạp và thực thi trực tiếp các lệnh nén 16-bit.
  - **Zicsr Privileged Extension:** Hệ thống thanh ghi Machine-Mode CSR đầy đủ (`mstatus`, `mie`, `mtvec`, `mscratch`, `mepc`, `mcause`, `mtval`, `mip`, `mvendorid`, `marchid`, `mimpid`, `mhartid`).
  - **Custom Packed SIMD 4x INT8 (`smdot.i8`):** Thực hiện 4 phép nhân số nguyên 8-bit có dấu và cộng dồn cây nhị phân trong **1 chu kỳ clock duy nhất**, đạt **24 chu kỳ** (**tăng tốc 13.33x** trên RTL hiện tại) và **23 chu kỳ** (**13.91x** trên GLS 100 MHz) cho benchmark 16 phần tử INT8.

- **Đường ống 3 tầng tuyến tính (3-Stage Decoupled Pipeline):**
  - **Tầng 1 (IF - Instruction Fetch):** Quản lý PC, Prefetch FIFO 2-word (tách block payload `r_fifo_data` khỏi `w_redirect`), giải mã lệnh nén RVC kết hợp nhánh **RVC Decompressor Bypass** + bộ cộng `fetch_next` song song cho Early JAL/BTFN, và thanh ghi chuyển hướng 2 chu kỳ (`r_redirect_target` chọn theo tín hiệu sớm `i_jalr_en`).
  - **Tầng 2 (ID/EX - Instruction Decode & Execute):** Giải mã lệnh, đọc tập thanh ghi bất đồng bộ (Async Read Register File), sinh số tức thời Imm Gen, tính toán ALU (bộ cộng chia sẻ 33-bit), bộ nhân tuần tự Radix-16 8 chu kỳ (`S_DONE` chuyển vô điều kiện về `S_IDLE` tránh tái kích hoạt ảo), khối SIMD MAC, bộ so sánh nhánh tức thời và phát hiện xung đột sớm.
  - **Tầng 3 (MEM/WB - Memory Access & Write-Back):** Căn chỉnh dữ liệu đọc/ghi (Load/Store Align), sinh mặt nạ byte `be_gen`, giao tiếp SRAM Port 0, cầu nối bus AMBA 4 APB Master, khối CSR Unit, bộ chọn ghi trả Write-Back MUX (`w_wb_data` về Register File) và bus chuyển tiếp nhanh `o_fwd_data` (`w_fwd_data`, loại `load_align`).

- **Cơ chế Chuyển tiếp Dữ liệu & Quản lý Xung đột:**
  - **Single-Stage Fast Forwarding (`w_fwd_data`):** Chuyển tiếp trực tiếp bus nhanh `o_fwd_data` (ALU/MUL/SIMD, CSR, JAL link `PC+4`) từ Tầng 3 về Tầng 2 mà không đi qua `load_align` (nhờ `o_stall_load_use` khóa Load-to-Use 1 chu kỳ để `w_wb_data` ghi trả sạch vào Register File).
  - **Khóa an toàn bộ nhân (Multiplier Stall Gating):** Khóa kích hoạt bộ nhân khi gặp xung đột Load-to-Use stall, ngăn ngừa chốt sai toán hạng nạp; chuyển vô điều kiện `S_DONE -> S_IDLE`.
  - **Khử vòng lặp tổ hợp APB:** Điều khiển bus request độc lập với tín hiệu bẫy ngoại lệ (`o_mem_en = ~i_exc_req`), đạt **0 cảnh báo UNOPTFLAT** trên Verilator.

- **Mô hình Bẫy Ngắt An Toàn (Safe Trap & Interrupt Commit Model):**
  - **Ngắt bất đồng bộ (Async IRQ):** Cho phép lệnh hiện tại tại Tầng 3 commit hoàn tất (`o_wb_en = 1`), lưu `mepc = PC+4`, và xóa các tầng trước. Ngắt chỉ được chấp nhận khi lệnh Tầng 3 hợp lệ (`i_valid = 1`), không bẫy ngắt trên bong bóng NOP.
  - **Ngoại lệ đồng bộ (Sync Exception):** Ngắt bỏ ghi trả Tầng 3 (`o_wb_en = 0`), lưu `mepc = PC` của lệnh gây lỗi.
  - **Bộ đồng bộ hóa 2 tầng Flip-Flop (`sync_2ff`):** Đồng bộ hóa an toàn chống siêu ổn định (`ASYNC_REG = "TRUE", keep = "true"`) cho ngắt ngoài (`i_ext_irq`, `i_timer_irq`) và giải phóng reset (`u_sync_rst_n` tạo `w_rst_n_sync`, async-assert / sync-deassert).

- **Hệ thống Bộ nhớ & Bus Ngoại vi:**
  - **Internal SRAM (2KB):** Macro OpenRAM SkyWater 130nm Dual-Port 1RW1R (`sky130_sram_2kbyte_1rw1r_32x512_8`).
  - **Hardware 2KB Bounds Check:** Mạch giám sát địa chỉ phần cứng phát hiện truy cập SRAM ngoài biên 2KB (`addr >= 2048` không thuộc MMIO) và phát sinh ngoại lệ Load/Store Access Fault (`mcause = 5 / 7`), lưu địa chỉ vi phạm vào `mtval`.
  - **AMBA 4 APB Master Bridge:** FSM 3 trạng thái (`S_IDLE`, `S_SETUP`, `S_ACCESS`), hỗ trợ wait-states (`i_apb_pready`), báo lỗi slave (`i_apb_pslverr`) và mặt nạ byte `o_apb_pstrb`.

---

## 📁 Cấu Trúc Thư Mục (Project Layout)

```
RISCV_IOT_AIACCELATOR/
├── rtl/                                  # Mã nguồn phần cứng (RTL Design)
│   ├── defines/                          # Định nghĩa Opcodes, Constants & Localparams
│   │   └── riscv_core_defines.vh
│   ├── core/                             # Lõi CPU và các module Pipeline
│   │   ├── core_top.v                    # Top-level Module lõi riscv_core_top
│   │   ├── stage_if.v                    # Tầng 1: Instruction Fetch, FIFO & RVC
│   │   ├── pipe_reg_if_id.v              # Thanh ghi ngăn cách Tầng 1 -> Tầng 2
│   │   ├── stage_id_ex.v                 # Tầng 2: Decode & Execute Datapath
│   │   ├── pipe_reg_ex_mem.v             # Thanh ghi ngăn cách Tầng 2 -> Tầng 3
│   │   ├── stage_mem_wb.v                # Tầng 3: Memory Access & Write-Back MUX
│   │   ├── instruction_decoder.v         # Bộ giải mã lệnh RV32I/M, SIMD & CSR
│   │   ├── register_file.v               # Tập thanh ghi 32x32-bit (x0 - x31)
│   │   ├── imm_gen.v                     # Bộ sinh Immediate (I, S, B, U, J)
│   │   ├── alu.v                         # ALU 32-bit với bộ cộng chia sẻ 33-bit
│   │   ├── booth_multiplier_32b.v        # Bộ nhân Radix-16 8 chu kỳ Shift-Add
│   │   ├── simd_mac_unit.v               # Bộ tăng tốc Packed SIMD 4x INT8 (smdot.i8)
│   │   ├── branch_comparator.v           # Bộ đánh giá điều kiện rẽ nhánh
│   │   ├── forwarding_unit.v             # Khối chuyển tiếp dữ liệu Single-Stage
│   │   ├── hazard_unit.v                 # Khối điều phối xung đột, Stall/Flush & Trap
│   │   ├── csr.v                         # Khối Machine-Mode CSR & Trap Controller
│   │   ├── sync_2ff.v                    # Bộ đồng bộ hóa 2 tầng Flip-Flop (Reset & IRQ)
│   │   ├── rvc_decompressor.v            # Bộ giải mã lệnh nén 16-bit RV32C
│   │   ├── be_gen.v                      # Khối sinh mặt nạ byte Byte-Enable Mask
│   │   ├── st_align.v                    # Khối căn chỉnh dữ liệu ghi (Store Align)
│   │   └── load_align.v                  # Khối căn chỉnh & mở rộng dữ liệu đọc (Load Align)
│   ├── bus/                              # Giao tiếp Bus ngoại vi
│   │   └── apb_bridge.v                  # Cầu nối chuẩn AMBA 4 APB Master
│   └── memory/                           # Mô hình bộ nhớ nội bộ
│       └── sky130_sram_2kbyte_1rw1r_32x512_8.v  # Macro SRAM 2KB OpenRAM Sky130
├── tb/                                   # Hệ thống Testbench kiểm chứng (9 Testbenches)
│   ├── tb_bubble_sort.v                  # Testbench thực thi firmware Bubble Sort
│   ├── tb_phase2_math_ai.v               # Testbench kiểm chứng Multiplier & SIMD MAC
│   ├── tb_phase3_hazards.v               # Testbench kiểm chứng Load-use & Branch penalty
│   ├── tb_rvc_decompressor.v             # Testbench kiểm chứng giải mã lệnh nén 16-bit
│   ├── tb_rvc_pipeline.v                 # Testbench kiểm chứng thực thi xen kẽ RVC
│   ├── tb_ai_benchmark.v                 # Testbench đo lường hiệu năng AI Kernel
│   ├── tb_phase5_datapath_p0.v           # Testbench nghiệm thu đóng kín 4 lỗi Datapath P0
│   ├── tb_phase6_control_traps.v         # Testbench nghiệm thu bẫy ngắt & APB P0
│   ├── tb_isa_compliance.v               # Testbench kiểm chứng toàn bộ tập lệnh RV32I
│   ├── tb_gls_100MHz.v                   # Testbench GLS Bubble Sort 100 MHz
│   └── tb_gls_ai_benchmark.v             # Testbench GLS AI Benchmark 100 MHz
├── firmware/                             # Phần mềm nhúng C / Assembly
│   ├── Start.S                           # Khởi tạo Stack, Trap Vector và dọn BSS
│   ├── bublesoft.c                       # Thuật toán sắp xếp nổi bọt (Bubble Sort)
│   ├── link.ld                           # Linker script cấu hình bộ nhớ cấp phát động
│   ├── firmware.elf                      # Tệp thực thi nhị phân ELF
│   ├── firmware.asm                      # Tệp mã máy dịch ngược (Disassembly)
│   └── memfile.hex                       # Tệp mã máy Hex nạp vào SRAM mô phỏng
├── backend_flow/                         # Luồng tổng hợp & P&R Cadence Genus/Innovus (100 MHz)
├── gls_regression/                       # Hồi quy Post-Route GLS Xcelium (4 TB x 2 corners)
├── signoff_sta/                          # Signoff STA Cadence Tempus (OCV/SI/SRAM-derated)
├── signoff_power/                        # Phân tích công suất VCD 100 MHz (Innovus)
├── report_project/                       # Báo cáo Đồ án Tốt nghiệp & hồ sơ truy xuất QA
├── PROJECT_CONTEXT/                      # Cơ sở tri thức ngữ cảnh dự án
├── config.json                           # Cấu hình PnR OpenLane v2 Sky130 (`12.0 ns`)
├── riscv_core_top.sdc                    # Ràng buộc thời gian OpenLane SDC (`12.0 ns`)
├── Makefile                              # Tệp tự động hóa build, sim & Verilator lint
├── PROJECT_PHASES_SUMMARY.md             # Tổng hợp tiến trình Phases 1–9 & đóng kín 100 MHz
├── PHASE9_PLAN.md                        # Kế hoạch & đối chiếu RTL Phase 8 vs Phase 9
├── run_full_flow.sh                      # Master script 6 bước RTL -> Genus -> Innovus -> Tempus -> GLS -> Power
├── view_layout.sh                        # Script mở nhanh Innovus postRoute GUI
├── SPEC.md                               # Đặc tả kiến trúc RTL hoàn chỉnh (V3.2.0)
└── README.md                             # Tài liệu hướng dẫn sử dụng và báo cáo tổng quan
```

---

## 🛠️ Yêu Cầu Môi Trường (Prerequisites)

Để biên dịch firmware, chạy mô phỏng và PnR vật lý, hệ thống cần:
- **RISC-V GNU Toolchain:** `riscv64-unknown-elf-gcc`, `objcopy`, `objdump` (hỗ trợ `-march=rv32ic_zicsr`).
- **Bộ mô phỏng HDL (Simulator):** Siemens QuestaSim / ModelSim (`vlog`, `vsim`, `vlib`, `vmap`).
- **Bộ kiểm tra tĩnh mã nguồn (Linter):** Verilator (phiên bản >= 5.024).
- **Bộ công cụ thiết kế vật lý ASIC:**
  - **Luồng A (Open-source):** OpenLane v2 (Yosys, OpenROAD, Magic, KLayout) cùng `sky130_fd_sc_hd` + OpenRAM 2KB SRAM.
  - **Luồng B (Commercial 100 MHz):** Cadence Genus `23.10`, Innovus `23.10`, Tempus `23.10`, Xcelium `24.09` cùng `sky130_scl_9T` + OpenRAM 2KB SRAM + QRC techfile.

---

## 🚀 Hướng Dẫn Sử Dụng (Quick Start)

Dự án cung cấp file [Makefile](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/Makefile) quản lý tập trung toàn bộ các tác vụ:

### 1. Xem danh sách lệnh hỗ trợ
```bash
make help
```

### 2. Biên dịch Firmware C/Assembly
Biên dịch chương trình C và Assembly thành file ELF, file Disassembly `.asm` và file Verilog Hex `.hex` với cờ căn chỉnh loop và hàm:
```bash
make firmware
# hoặc lệnh rút gọn:
make fw
```

### 3. Chạy Mô Phỏng Firmware Bubble Sort (Batch Mode)
Biên dịch RTL, Testbench và chạy thuật toán sắp xếp mảng:
```bash
make sim
```

### 4. Chạy Toàn Bộ Bộ Kiểm Chứng Hồi Quy (9 Testbenches)
Chạy tự động toàn bộ 9 testbench kiểm chứng chức năng:
```bash
make sim-all
```

### 5. Chạy Từng Testbench Chuyên Biệt
```bash
make sim-phase5    # Kiểm tra đóng kín lỗi Datapath P0-1 .. P0-4
make sim-phase6    # Kiểm tra bẫy ngắt P0-5, APB P0-6, DIV trap P0-7, EBREAK, mtval, Bounds check
make sim-isa       # Kiểm tra 31 test cases tập lệnh cơ sở RV32I (LUI, AUIPC, Shifts, Logic, SLT, Branch, Sub-word Mem)
```

### 6. Chạy Mô Phỏng Giao Diện Đồ Họa (GUI Mode với Waveform)
```bash
make sim-gui
```

### 7. Kiểm Tra Cú Pháp & Linting Tĩnh (Verilator)
Kiểm tra tĩnh trên 24 module RTL không còn cờ tắt cảnh báo `-Wno-UNOPTFLAT`:
```bash
make lint
```

### 8. Dọn Dẹp File Tạm
```bash
make clean        # Dọn dẹp artifacts mô phỏng (work, log, wlf)
make clean-all    # Dọn dẹp toàn bộ (bao gồm firmware binaries)
```

---

## 📊 Kết Quả Mô Phỏng Thực Tế (Simulation Benchmark)

Thuật toán sắp xếp nổi bọt mảng 10 phần tử `{42, 15, 77, 8, 23, 57, 86, 11, 43, 64}` đo trực tiếp trên bản RTL hiện tại (`make sim-all`, có bộ đồng bộ reset `u_sync_rst_n` làm trễ giải phóng reset `+2` chu kỳ so với mốc `470` chu kỳ trước đó):

```text
========================================
   BAT DAU MO PHONG BUBBLE SORT CORE    
========================================
[TB] Phat hien my_array tai word index mem[44] (byte addr 0x0b0)
 -> Swap lan 1: [15, 15, 77, 8, 23, 57, 86, 11, 43, 64]
 -> Swap lan 2: [15, 42, 77, 8, 23, 57, 86, 11, 43, 64]
 ...
 -> Swap lan 44: [8, 11, 15, 23, 42, 43, 57, 64, 77, 86]
 -> Ket qua cuoi cung: [8, 11, 15, 23, 42, 43, 57, 64, 77, 86]
[TEST PASSED] Bubble Sort thanh cong, mang duoc sap xep hoan hao!

========================================
    PHAT HIEN CHUONG TRINH HOAN TAT     
-> Core da dung tai infinity_loop (PC = 0x32)
========================================
        PERFORMANCE REPORT              
========================================
 1. Total Clock Cycles     : 472
 2. Total Instructions     : 344
 3. Total Branch Taken     : 72
 4. Branch Mispredictions  : 38
----------------------------------------
 -> CPI (Cycles/Instr)     : 1.372
 -> IPC (Instr/Cycle)      : 0.729
========================================
```

### Tổng Hợp Kết Quả Kiểm Chứng (`make lint`, `make sim-all` & Xcelium GLS 100 MHz — `2026-12-13`)

- **Verilator Lint (`make lint`):** `Verilator 5.024`, `24` modules, **0 Errors, 0 Warnings** (`0.066 s`, không tắt `UNOPTFLAT`).
- **QuestaSim RTL Regression (`make sim-all`):** **9/9 Testbenches PASS (218 test points = 216 directed assertions + 2 benchmarks, `9,505 ns`)**:
  - `tb_bubble_sort`: `472` cycles, `CPI = 1.372` | `tb_ai_benchmark`: `24` cycles (`13.33x`, `Mem[0xA0] = 76`)
  - `tb_phase2_math_ai`: `113/113` | `tb_phase3_hazards`: `16/16` | `tb_rvc_decompressor`: `31/31` | `tb_rvc_pipeline`: `6/6`
  - `tb_phase5_datapath_p0`: `10/10` | `tb_phase6_control_traps`: `9/9` | `tb_isa_compliance`: `31/31`
- **Cadence Xcelium `24.09-s013` Post-Route GLS 100 MHz (`gls_regression/`):** **8/8 Runs PASS** với SDF `-maxdelays` & `-mindelays` (`0` SDF annotation errors): `bubble` (`414` cycles), `ai` (`23` cycles), `rv32im` (`22/22`, `217` cycles), `system` (`8/8`, `135` cycles).

### Tổng Hợp Triển Khai Vật Lý Song Song (SkyWater 130nm)

| Chỉ tiêu | Luồng A: OpenLane v2 (`runs/phase8_pnr_signoff/`, Oct 2026) | Luồng B: Cadence Genus/Innovus/Tempus (`backend_flow/`, Phase 9 `2026-12-13`) |
| :--- | :--- | :--- |
| **Thư viện & Target** | `sky130_fd_sc_hd`, `12.0 ns` (`83.33 MHz`) | `sky130_scl_9T`, `10.0 ns` (`100 MHz`) |
| **Instances / Die** | `11,485` Yosys cells (`29,508` insts post-route), Die `1.457 mm²` | `12,161` Genus cells (`62` RC ICG = `52.85%` FFs); `16,393` insts post-route (`38,116` w/ fillers), Die `0.8715 mm²` (`1050 × 830 µm`) |
| **Timing Signoff** | `49.04 MHz` tại `nom_tt_025C_1v80` (Hold `+0.1032 ns`); multi-corner có `11` hold / `7,124` setup vio | Innovus `+0.069 ns` / `+0.121 ns`; Tempus Nominal **`+0.050 ns`** / **`+0.064 ns`** (`reg2reg +0.121 ns`, `FEP = 0`); SRAM +10% derated **`+0.040 ns`** (`FEP = 0`) |
| **DRC & Power** | `0` Routing DRC, IR Drop `0.032%` VDD, `17.92 mW` (TT 1.80V), GDS `38 MB` | `0` DRC / Conn / Antenna / SI glitch / `max_fanout` FEP, **`22.79 mW`** (`18535/18535 = 100%` VCD log @ `1.62 V`), GDS `40.68 MB` (stdcells còn dùng LEF abstract) |

---

## 📖 Tài Liệu Kiến Trúc Tham Khảo (Documentation)
- Kế hoạch & Đối chiếu RTL Phase 9: [PHASE9_PLAN.md](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/PHASE9_PLAN.md)
- Đặc tả thiết kế RTL (V3.2.0): [SPEC.md](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/SPEC.md)
- Tổng hợp tiến trình Phases 1–9: [PROJECT_PHASES_SUMMARY.md](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/PROJECT_PHASES_SUMMARY.md)
- Báo cáo Đồ án Tốt nghiệp (snapshot `2026-12-04`): [REPORT_FINAL.md](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/report_project/REPORT/REPORT_FINAL.md)
- Bộ ngữ cảnh điều hướng dự án: [00_START_HERE.md](file:///home/ngobinh/RISCV_IOT_AIACCELATOR/PROJECT_CONTEXT/00_START_HERE.md)
