# SPEC_LOCKED — Khóa Đặc Tả Báo Cáo

- **SPEC_STATUS:** `LOCKED`
- **SPEC_VERSION:** `1.0`
- **Locked At:** `2026-12-04 18:26 (+07:00)`
- **Authoritative Spec:** `report_project/SPEC/REPORT_SPEC.md`

## Xác nhận Hoàn Thành Các Trường Bắt Buộc

| Trường | Giá trị đã khóa |
|---|---|
| `purpose` | Báo cáo Đồ án Tốt nghiệp |
| `audience` | Hội đồng bảo vệ Đồ án Tốt nghiệp & Đánh giá kỹ thuật vi mạch |
| `objective` | Hệ thống hóa kiến trúc RTL `riscv_core_top`, kết quả kiểm chứng RTL (chạy lại) + GLS 100 MHz, và kết quả triển khai vật lý song song trên 2 luồng Sky130 |
| `scope` | Trình bày song song (không so sánh hơn-kém) Luồng OpenLane2 (`49.04 MHz`, Phases 1–8) và Luồng Cadence (`100 MHz`, `2026-12-03`), cùng toàn bộ RTL/Firmware/Verification |
| `source_policy` | Local repo + kết quả chạy lại `make lint` / `make sim-all` ngày `2026-12-04` |
| `deliverable` | Markdown (`report_project/REPORT/REPORT_FINAL.md`) + hình vẽ Draw.io / WaveDrom (`report_project/OUTPUT/figures/`) |
| `report_structure` | Technical / Hardware RTL Report (8 chương) |
| `acceptance_criteria` | Chạy lại `make lint` & `make sim-all`, có hình vẽ Draw.io/WaveDrom, đầy đủ Evidence/Claim/Citation/QA gates PASS |
