# FACT CHECK & LOGIC CHECK (`FACT_CHECK.md`)

## 1. Kiểm tra tính xác thực từng nhóm tuyên bố (`FACT_CHECK`)

| Nhóm kiểm tra | Số lượng điểm kiểm | Trạng thái | Ghi chú chi tiết |
|---|---|---|---|
| **Thông số kiến trúc RTL & ISA** | 12/12 | `VERIFIED` | Đối chiếu trực tiếp từng dòng từ `rtl/defines/`, `rtl/core/`, `rtl/bus/`, `rtl/memory/`. Không suy diễn lệnh ngoài code. |
| **Firmware & Memory Map** | 5/5 | `VERIFIED` | Đối chiếu `firmware/link.ld`, `Start.S`, `bublesoft.c`, `Makefile`. |
| **Số liệu chạy lại `make lint` & `make sim-all` (`2026-12-04`)** | 11/11 | `VERIFIED` | Tự động chạy lại trực tiếp, phân biệt rõ sự thay đổi `+2` chu kỳ (`470 → 472`, `22 → 24`) do `u_sync_rst_n`. |
| **Số liệu Xcelium GLS (`2026-12-03`)** | 8/8 | `VERIFIED` | Đọc trực tiếp cả 8 tệp `gls_regression/logs/gls_*.log`. |
| **Số liệu Luồng A — OpenLane2 (`8355b21`)** | 8/8 | `VERIFIED` | Dùng trực tiếp `06-yosys-synthesis/reports/stat.rpt`, `or_metrics_out.json`, `summary.rpt`, `power.rpt` thay vì chỉ tin bảng tóm tắt thứ cấp. |
| **Số liệu Luồng B — Cadence 100 MHz (`2026-12-03`)** | 10/10 | `VERIFIED` | Đối chiếu trực tiếp báo cáo Genus, Innovus, Tempus (cả nominal và SRAM-derated), SI noise, DRV và VCD Power. |
| **Giới hạn & Sai lệch kỹ thuật (`LIM-01`..`LIM-05`)** | 5/5 | `VERIFIED` | Không che giấu path âm `-0.023 ns` derated, lỗi DRV, hay cảnh báo LEF abstract GDS. |

## 2. Kiểm tra Logic (`LOGIC_CHECK`)

- **Kết luận có bám sát bằng chứng?** Có — Chương 8 ghi rõ cả thành tựu lẫn giới hạn (5 path `-0.023 ns` derated và `sky130_scl_9T.gds` chưa merge).
- **Có giả định ẩn không?** Không — mọi bối cảnh (phạm vi song song, giải thích `+2` chu kỳ reset sync, khác biệt corner TT `1.80 V` vs SS `1.62 V`) đều được nêu công khai.
- **Tách biệt Luồng A và Luồng B công bằng?** Có — tuân thủ yêu cầu "không so sánh, trình bày song song", tách hẳn thành Mục 6.1 (Bảng 6.1) và Mục 6.2 (Bảng 6.2).
- **Phép tính toán học đúng?** Có — kiểm chứng trong `CALCULATION_LEDGER.md` (`C01`–`C08`).
