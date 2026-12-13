# REPORT OUTLINE — Đề Cương Báo Cáo Đồ Án Tốt Nghiệp

**Spec Reference:** `report_project/SPEC/REPORT_SPEC.md` (`SPEC_VERSION = 1.0`, `LOCKED`)

---

```yaml
- section_id: CH1
  title: "Chương 1: Tổng Quan Bài Toán, Yêu Cầu & Phạm Vi Thiết Kế"
  objective: "Trình bày bối cảnh ứng dụng Edge IoT/TinyML, tập hợp yêu cầu kỹ thuật của lõi riscv_core_top và phạm vi thiết kế."
  key_questions: ["Mục tiêu của lõi vi xử lý là gì?", "Các phần mở rộng ISA và ngoại vi nào nằm trong/ngoài phạm vi?"]
  required_evidence: [E001, E002, E009, E010]
  required_tables: ["Bảng 1.1: Thông số kỹ thuật tổng quan lõi riscv_core_top"]
  required_figures: []
  expected_conclusion: "Xác lập khung yêu cầu hoàn chỉnh cho vi xử lý RV32IMC_Zicsr + smdot.i8 tích hợp SRAM 2KB và APB Master."
  source_ids: [S001, S002, S011]

- section_id: CH2
  title: "Chương 2: Kiến Trúc Tập Lệnh & Vi Kiến Trúc Lõi riscv_core_top"
  objective: "Mô tả kiến trúc đường ống 3 tầng, phân cấp khối chức năng, tập lệnh hỗ trợ và bản đồ bộ nhớ/CSR."
  key_questions: ["Đường ống 3 tầng phân chia nhiệm vụ ra sao?", "Lệnh smdot.i8 và RV32C tích hợp vào pipeline như thế nào?"]
  required_evidence: [E001, E002, E003, E005, E009, E010]
  required_tables: ["Bảng 2.1: Phân bố tập lệnh & cơ chế xử lý", "Bảng 2.2: Bản đồ bộ nhớ hệ thống", "Bảng 2.3: Danh mục thanh ghi CSR Machine-Mode"]
  required_figures: ["Hình 2.1: Kiến trúc tổng thể lõi riscv_core_top (fig1_top_architecture.png)"]
  expected_conclusion: "Kiến trúc 3 tầng tuyến tính tách biệt rõ Fetch, Decode/Execute và Memory/Write-Back, giảm nút thắt critical path."
  source_ids: [S001, S002]

- section_id: CH3
  title: "Chương 3: Thiết Kế Chi Tiết Các Khối RTL, Đường Ống, Bộ Nhớ & Ngoại Vi"
  objective: "Phân tích sâu 24 tệp RTL: Stage IF, ID/EX, MEM/WB, Forwarding, Hazard, Safe Trap Commit, Reset/IRQ 2-FF Sync, SRAM 2KB và APB4."
  key_questions: ["Cơ chế tránh vòng lặp tổ hợp APB và Safe Trap Commit hoạt động ra sao?", "Làm thế nào giải quyết hazard và đồng bộ reset/IRQ?"]
  required_evidence: [E003, E004, E005, E006, E007, E008, E009, E010]
  required_tables: ["Bảng 3.1: Danh mục 24 tệp RTL và vai trò thiết kế"]
  required_figures: ["Hình 3.1: Giản đồ thời gian đồng bộ Reset, SRAM Half-Cycle, Load-Use Stall & Async IRQ Commit (fig3_pipeline_trap_waveform.png)"]
  expected_conclusion: "Toàn bộ datapath và control path bảo đảm tính toàn vẹn dữ liệu, chống metastable và bảo vệ biên bộ nhớ 2KB."
  source_ids: [S001]

- section_id: CH4
  title: "Chương 4: Firmware Nhúng & Tối Ưu Hóa Phần Cứng – Phần Mềm"
  objective: "Trình bày chuỗi khởi động Start.S, cấu trúc phân vùng link.ld 2KB, cờ biên dịch RV32IC và tối ưu hóa căn chỉnh vòng lặp."
  key_questions: ["Firmware khởi tạo stack/mtvec/.bss như thế nào trong giới hạn 2KB?", "Vai trò của cờ biên dịch căn chỉnh 4-byte?"]
  required_evidence: [E011, E014]
  required_tables: ["Bảng 4.1: Quy hoạch phân vùng SRAM 2KB trong firmware/link.ld"]
  required_figures: []
  expected_conclusion: "Cấp phát động .data kết hợp cờ -falign-loops=4 giúp khai thác hiệu quả không gian 2KB và Prefetch FIFO."
  source_ids: [S002, S003, S014]

- section_id: CH5
  title: "Chương 5: Kiểm Chứng Chức Năng RTL & Gate-Level Simulation (GLS)"
  objective: "Báo cáo đầy đủ kết quả chạy lại kiểm chứng RTL ngày 2026-12-04 (Verilator lint + QuestaSim 9 TBs) và kết quả Xcelium Post-Route GLS 100 MHz (8 runs)."
  key_questions: ["Bản RTL mới nhất (có u_sync_rst_n) có pass 100% lint và regression không?", "Kết quả GLS hậu định tuyến với SDF min/max ra sao?"]
  required_evidence: [E012, E013, E014, E015, E016, E017]
  required_tables: ["Bảng 5.1: Kết quả chạy lại Verilator Lint & QuestaSim 9 Testbenches (2026-12-04)", "Bảng 5.2: Kết quả Xcelium Post-Route GLS 100 MHz (2026-12-03)"]
  required_figures: ["Hình 5.1: Tổng hợp luồng kiểm chứng RTL và hai luồng triển khai vật lý song song (fig2_dual_backend_flow.png)"]
  expected_conclusion: "RTL mới nhất đạt 0 lỗi/cảnh báo lint và 9/9 testbench PASS (216 directed checks + 2 benchmarks); GLS 100 MHz đạt 8/8 PASS với SDFNET=0."
  source_ids: [S003, S004, S014]

- section_id: CH6
  title: "Chương 6: Triển Khai Vật Lý ASIC Song Song (Luồng OpenLane v2 & Luồng Cadence 100 MHz)"
  objective: "Trình bày song song, độc lập theo từng bối cảnh công nghệ/constraint các kết quả PPA, timing, DRC/LVS, IR Drop và power của Luồng A (OpenLane2) và Luồng B (Cadence)."
  key_questions: ["Luồng A đạt kết quả gì ở target 12.0 ns trên sky130_fd_sc_hd?", "Luồng B đạt kết quả gì ở target 10.0 ns (100 MHz) trên sky130_scl_9T?"]
  required_evidence: [E018, E019, E020, E021, E022, E023, E024, E025, E026]
  required_tables: ["Bảng 6.1: Kết quả tổng hợp và P&R Luồng A — OpenLane v2 (Mốc 8355b21)", "Bảng 6.2: Kết quả Genus/Innovus/Tempus/Power Luồng B — Cadence 100 MHz (03/12/2026)"]
  required_figures: []
  expected_conclusion: "Hai luồng độc lập đều hoàn tất P&R với 0 routing DRC; Luồng A đạt 49.04 MHz TT (38 MB GDS); Luồng B đạt 100 MHz nominal (+0.028 ns WNS) và ghi nhận -0.023 ns khi derate SRAM +10%."
  source_ids: [S005, S006, S007, S008, S009, S010, S013, S015]

- section_id: CH7
  title: "Chương 7: Hạn Chế Kỹ Thuật, Rủi Ro & Hướng Phát Triển"
  objective: "Phân tích trung thực các sai lệch, hạn chế signoff (SRAM TT-only lib, -0.023 ns derated, DRV flags, LEF abstract GDS trên nhánh Cadence, thiếu tapcell/DFT) và đề xuất cải tiến dựa trên bằng chứng."
  key_questions: ["Những điểm nào cản trở tapeout trực tiếp trên nhánh Cadence?", "Cần bổ sung gì cho thiết kế và kiểm chứng ở bước tiếp theo?"]
  required_evidence: [E019, E024, E025]
  required_tables: ["Bảng 7.1: Tổng hợp hạn chế kỹ thuật, bằng chứng và hướng khắc phục"]
  required_figures: []
  expected_conclusion: "Xác định rõ lộ trình đóng kín 4 điểm tồn đọng (SRAM corner, stdcell GDS merge, cập nhật SPEC.md và chạy lại OpenLane2 cho bản RTL mới)."
  source_ids: [S001, S006, S007, S011, S013]

- section_id: CH8
  title: "Chương 8: Kết Luận & Tài Liệu Tham Khảo"
  objective: "Tóm tắt đóng góp đạt được dựa trên bằng chứng đã xác thực và liệt kê đầy đủ tài liệu tham khảo nội bộ."
  key_questions: ["Các mục tiêu đồ án đã hoàn thành đến mức nào?"]
  required_evidence: [E012, E013, E017, E018, E022, E023, E026]
  required_tables: []
  required_figures: []
  expected_conclusion: "Khẳng định mức độ hoàn thiện của lõi riscv_core_top kèm trung thực về trạng thái signoff từng luồng."
  source_ids: [S001, S004, S006, S007, S008, S014, S015]
```
