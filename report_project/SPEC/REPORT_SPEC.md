# REPORT SPEC — Dự Án `RISCV_IOT_AIACCELATOR` (`riscv_core_top`)

```text
REPORT STATUS
─────────────────────────────
Project:    RISCV_IOT_AIACCELATOR (riscv_core_top)
Report:     Báo Cáo Đồ Án Tốt Nghiệp (Technical / Hardware RTL Report)
Spec:       LOCKED (SPEC_VERSION = 1.0)
Sources:    VALIDATED (report_project/SOURCES/SOURCE_REGISTER.md)
Evidence:   EXTRACTED & VALIDATED (report_project/EVIDENCE/EVIDENCE_MATRIX.md)
Analysis:   COMPLETE (report_project/ANALYSIS/CALCULATION_LEDGER.md)
Draft:      COMPLETE (report_project/REPORT/REPORT_DRAFT.md)
QA:         PASS (11/11 Gates — report_project/QA/REPORT_QA.md)
Final:      FINAL (report_project/REPORT/REPORT_FINAL.md)
─────────────────────────────

Current Gate:       FINAL
Blocking Issues:    None
Next Required Action: Sẵn sàng sử dụng report_project/REPORT/REPORT_FINAL.md
```

---

## `REPORT_SPEC` (LOCKED v1.0)

```yaml
report:
  title: "Báo Cáo Kỹ Thuật Đồ Án Tốt Nghiệp: Thiết Kế & Triển Khai Vi Xử Lý RISC-V 32-bit IoT & AI Accelerator Core (riscv_core_top)"
  type: "Graduation Thesis — Technical / Hardware RTL & ASIC Implementation Report"

  purpose: "Tổng hợp đầy đủ cơ sở lý thuyết kiến trúc, triển khai phần cứng RTL, kiểm chứng chức năng/GLS và kết quả thiết kế vật lý ASIC phục vụ báo cáo đồ án tốt nghiệp."
  audience: "Hội đồng bảo vệ Đồ án Tốt nghiệp & Giảng viên hướng dẫn / Đánh giá kỹ thuật vi mạch."
  objective: "Trình bày có hệ thống, đầy đủ bằng chứng truy xuất nguồn về kiến trúc vi xử lý RISC-V 32-bit (RV32IMC_Zicsr + smdot.i8), kết quả kiểm chứng RTL/GLS thực tế sau các bản cập nhật cuối cùng, và kết quả triển khai vật lý song song trên hai luồng SkyWater 130nm (OpenLane v2 & Cadence Genus/Innovus/Tempus)."

  key_questions:
    - "Kiến trúc vi xử lý riscv_core_top (pipeline 3 tầng, RV32IMC_Zicsr, smdot.i8, SRAM 2KB, AMBA 4 APB, Safe Trap Commit, Reset/IRQ Sync) được thiết kế và liên kết như thế nào?"
    - "Kết quả kiểm chứng lại RTL (Verilator lint, QuestaSim 9 testbenches) trên mã nguồn mới nhất (có u_sync_rst_n) và kết quả Xcelium Post-Route GLS 100 MHz (8 runs) ra sao?"
    - "Kết quả PPA, timing, DRC/LVS, power trên 2 luồng triển khai vật lý song song (OpenLane2 12.0 ns vs Cadence 10.0 ns / 100 MHz) đạt được những thông số nào và còn tồn tại giới hạn kỹ thuật gì?"

  scope:
    included:
      - "Toàn bộ RTL core riscv_core_top (24 tệp Verilog/header trong rtl/)"
      - "Firmware thử nghiệm & linker map 2KB (firmware/Start.S, bublesoft.c, link.ld)"
      - "Kiểm chứng RTL chạy lại trực tiếp (make lint, make sim-all: 9 testbenches)"
      - "Kiểm chứng Post-Route Gate-Level Simulation (Xcelium 8 runs trong gls_regression/)"
      - "Trình bày song song (không so sánh hơn-kém trực tiếp) kết quả 2 luồng vật lý: (A) OpenLane v2 Phases 1-8 (49.04 MHz, sky130_fd_sc_hd) và (B) Cadence Genus/Innovus/Tempus/Power 100 MHz (sky130_scl_9T)"
    excluded:
      - "So sánh đánh giá hơn-kém trực tiếp giữa OpenLane2 và Cadence flow (trình bày song song độc lập theo đúng bối cảnh thư viện/constraint của từng luồng)"
      - "Chế tạo silicon thực tế, đóng gói chip (packaging), và DFT scan / JTAG debug (không có trong thiết kế)"

  time_period: "Phases 1–8 (09–10/2026) đến Cadence 100 MHz Signoff & RTL Re-verification (12/2026)"
  language: "Vietnamese (giữ nguyên tên module, tín hiệu, tập lệnh, công cụ EDA bằng tiếng Anh)"
  tone: "Academic / Technical Engineering"

  depth:
    level: "Technical Detailed (Graduation Thesis Grade)"

  deliverables:
    primary: "Markdown (report_project/REPORT/REPORT_FINAL.md)"
    secondary:
      - "Gói truy xuất báo cáo đầy đủ (SPEC, SOURCES, EVIDENCE, ANALYSIS, QA)"
      - "Hình vẽ kiến trúc & giản đồ thời gian xuất từ Draw.io / WaveDrom (SVG/PNG) tại report_project/OUTPUT/figures/"

  source_policy:
    allowed_sources:
      - "Local repository /home/ngobinh/RISCV_IOT_AIACCELATOR"
      - "Kết quả chạy trực tiếp make lint và make sim-all trong phiên làm việc 2026-12-04"
    required_sources:
      - "RTL source (rtl/), Firmware (firmware/), Testbenches (tb/, gls_regression/)"
      - "Log chạy lại make lint & make sim-all (2026-12-04)"
      - "Báo cáo & log OpenLane2 (runs/phase8_pnr_signoff/, PROJECT_PHASES_SUMMARY.md)"
      - "Báo cáo & log Cadence Genus/Innovus/Tempus/Xcelium/Power (2026-12-03)"
    citation_style: "Source Path + Symbol/Line Reference"
    freshness_requirement: "Ưu tiên kết quả chạy lại ngày 2026-12-04 cho RTL sim/lint; log 2026-12-03 cho Cadence signoff; commit 8355b21 cho OpenLane2"

  evidence_policy:
    unsupported_claim_action: "MARK_MISSING_EVIDENCE_OR_UNVERIFIED"
    minimum_evidence_level: "DIRECT_FACT / CALCULATED_FACT / SOURCE_SUPPORTED_ANALYSIS"

  structure:
    sections:
      - "Chương 1: Tổng Quan Bài Toán, Yêu Cầu & Phạm Vi Thiết Kế"
      - "Chương 2: Kiến Trúc Tập Lệnh & Vi Kiến Trúc Lõi `riscv_core_top`"
      - "Chương 3: Thiết Kế Chi Tiết Các Khối RTL, Đường Ống, Bộ Nhớ & Ngoại Vi"
      - "Chương 4: Firmware Nhúng & Tối Ưu Hóa Phần Cứng – Phần Mềm"
      - "Chương 5: Kiểm Chứng Chức Năng RTL & Gate-Level Simulation (GLS)"
      - "Chương 6: Triển Khai Vật Lý ASIC Song Song (Luồng OpenLane v2 & Luồng Cadence 100 MHz)"
      - "Chương 7: Hạn Chế Kỹ Thuật, Rủi Ro & Hướng Phát Triển"
      - "Chương 8: Kết Luận & Tài Liệu Tham Khảo"

  visualization:
    required: true
    preferred_types:
      - "Draw.io block/architecture/pipeline diagrams (.drawio -> .png/.svg)"
      - "WaveDrom cycle-accurate timing waveforms (.json -> .svg/.png)"
      - "Structured data tables (PPA, Module Catalog, Verification Matrix)"

  data:
    required_tables:
      - "Thông số tổng quan & yêu cầu thiết kế"
      - "Danh mục 24 tệp RTL & phân cấp module"
      - "Bảng bản đồ bộ nhớ & CSR"
      - "Bảng kết quả kiểm chứng RTL (9 testbenches) & GLS (8 runs)"
      - "Bảng kết quả vật lý Luồng A (OpenLane2) và Luồng B (Cadence 100 MHz) trình bày song song"
    required_metrics:
      - "CPI / IPC, Cycle counts (Bubble Sort, AI 16-MAC)"
      - "Setup WNS/TNS/FEP, Hold WNS, Fmax, DRV, SI Glitch"
      - "Instance count, Area, Die size, Density, DRC/Conn/Antenna"
      - "Power breakdown (Internal, Switching, Leakage, Total mW)"

  quality:
    fact_check: true
    citation_check: true
    numerical_check: true
    consistency_check: true
    formatting_check: true

  constraints:
    page_limit: "Không giới hạn cứng; đầy đủ cho đồ án tốt nghiệp kỹ thuật"
    word_limit: "Không giới hạn cứng"
    deadline: "2026-12-04"

  assumptions:
    - "Trình bày song song hai luồng OpenLane2 và Cadence mà không so sánh hơn-kém trực tiếp"
    - "Mọi hình vẽ sơ đồ khối và waveform sẽ được xuất thành tệp nguồn (.drawio / .json) và ảnh (.png/.svg) nhúng vào báo cáo Markdown"

  open_questions: []

  acceptance_criteria:
    - "SPEC đã khóa trước khi viết outline/draft"
    - "Đã chạy lại thành công make lint và make sim-all trên bản RTL hiện tại và ghi nhận đúng kết quả quan sát"
    - "Có sơ đồ khối kiến trúc (Draw.io) và giản đồ thời gian (WaveDrom) tự động sinh từ file nguồn và kiểm tra trực quan"
    - "Mọi số liệu đều truy xuất được về EVIDENCE_MATRIX.md, CALCULATION_LEDGER.md, CLAIM_LEDGER.md và CITATION_AUDIT.md"
    - "Toàn bộ 11 cổng QA trong REPORT_QA.md đạt PASS"
```
