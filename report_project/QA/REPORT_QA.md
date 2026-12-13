# REPORT QA SCORECARD (`REPORT_QA.md`)

**Report:** `report_project/REPORT/REPORT_FINAL.md`  
**Spec:** `report_project/SPEC/REPORT_SPEC.md` (`SPEC_VERSION = 1.0`, `LOCKED`)  
**QA Date:** `2026-12-04`

---

## 1. Bảng Cổng Kiểm Tra Bắt Buộc (Mandatory QA Gates)

| Gate | Kết quả | Chi tiết kiểm chứng |
|---|---|---|
| `SPEC_VALID` | **PASS** | Đã khóa đầy đủ 8 trường bắt buộc tại `report_project/SPEC/SPEC_LOCKED.md` |
| `SOURCE_VALID` | **PASS** | Toàn bộ 15 nhóm nguồn (`S001`–`S015`) được đăng ký & phân loại xung đột tại `SOURCE_REGISTER.md` |
| `DATA_VALID` | **PASS** | Đã kiểm chứng chéo `DC-01`..`DC-04` (phát hiện & giải trình chênh lệch Yosys vs OpenROAD post-route, `+2` chu kỳ `u_sync_rst_n`, corner STA) |
| `EVIDENCE_TRACEABLE` | **PASS** | Mọi dữ liệu đều truy xuất qua `EVIDENCE_MATRIX.md` (`E001`–`E026`) |
| `CALCULATION_VALID` | **PASS** | Toàn bộ phép tính kiểm tra lại trong `CALCULATION_LEDGER.md` (`C01`–`C08`) |
| `CITATION_VALID` | **PASS** | Đã kiểm toán toàn bộ đường dẫn nguồn & hình vẽ tại `CITATION_AUDIT.md` (`0` lỗi) |
| `FACT_CHECK` | **PASS** | Toàn bộ 59 điểm kiểm tra trong `FACT_CHECK.md` đạt `VERIFIED` |
| `LOGIC_CHECK` | **PASS** | Kết luận bám sát bằng chứng; trình bày song song Luồng A & Luồng B đúng yêu cầu |
| `CONSISTENCY_CHECK` | **PASS** | Số liệu thống nhất xuyên suốt giữa văn bản, bảng, ledger và hình `fig1`–`fig3` |
| `FORMAT_CHECK` | **PASS** | Chuẩn Unicode không LaTeX thô, bảng có tiêu đề trên & ghi chú dưới, hình Draw.io/WaveDrom đã duyệt trực quan |
| `REQUIREMENT_COVERAGE` | **PASS** | Xem ma trận phủ yêu cầu bên dưới (100% `COVERED`) |

---

## 2. Report Completeness Matrix

| Requirement (từ `REPORT_SPEC.md`) | Section | Evidence | Status |
|---|---|---|---|
| Kiến trúc RTL `riscv_core_top` (24 tệp, 3 tầng, ISA, CSR, SRAM, APB, sync) | Chương 1, 2, 3 | `E001`–`E010` | `COVERED` |
| Firmware nhúng & bản đồ bộ nhớ 2KB | Chương 4 | `E011`, `E014` | `COVERED` |
| Chạy lại `make lint` & `make sim-all` trên RTL hiện tại | Chương 5 (Bảng 5.1) | `E012`–`E016` | `COVERED` |
| Kiểm chứng Post-Route GLS 100 MHz (Xcelium 8 runs) | Chương 5 (Bảng 5.2) | `E017` | `COVERED` |
| Trình bày song song Luồng A (OpenLane2) & Luồng B (Cadence 100 MHz) | Chương 6 (Bảng 6.1, 6.2) | `E018`–`E026` | `COVERED` |
| Hình vẽ kiến trúc (Draw.io) & waveform (WaveDrom) | Hình 2.1, 3.1, 5.1 | `fig1`–`fig3` | `COVERED` |
| Phân tích hạn chế, rủi ro & hướng phát triển | Chương 7 (Bảng 7.1) | `E019`, `E024`, `E025` | `COVERED` |

---

## 3. Quyết Định Cuối Cùng (Finalization Decision)

```text
ALL MANDATORY CHECKS PASS (11 / 11)
→ REPORT_STATUS = FINAL
```
