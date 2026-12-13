# CONSISTENCY CHECK — Kiểm Tra Tính Nhất Quán (`CONSISTENCY_CHECK.md`)

| Hạng mục kiểm tra | Trạng thái | Ghi chú kiểm tra xuyên suốt `REPORT_DRAFT.md` |
|---|---|---|
| **Thuật ngữ & Tên module** | `PASS` | Thống nhất `riscv_core_top`, `stage_if`, `stage_id_ex`, `stage_mem_wb`, `u_sram_2kb`, `u_sync_rst_n`, `CSR_Unit`, `apb_bridge`, `smdot.i8`. |
| **Số liệu xuyên suốt các chương** | `PASS` | `472` chu kỳ / `344` lệnh / `CPI = 1.372` / `24` chu kỳ AI (`13.33×`) nhất quán ở Ch. 5, Ch. 8 và `fig2`; `49.05 MHz` (`1000/20.3878`) ở Ch. 6, Ch. 8; `+0.028 ns` nominal & `-0.023 ns` derated ở Ch. 6, Ch. 7, Ch. 8. |
| **Đơn vị & Ký hiệu** | `PASS` | Dùng chuẩn Unicode (`µm²`, `mm²`, `ns`, `MHz`, `mW`, `×`, `→`), không còn ký tự LaTeX thô (`$$`, `$`, `\times`, `\mu`). |
| **Đánh số Chương, Bảng, Hình** | `PASS` | Chương 1–8; Bảng 1.1, 2.1, 2.2, 2.3, 3.1, 4.1, 5.1, 5.2, 6.1, 6.2, 7.1; Hình 2.1, 3.1, 5.1. |
| **Vị trí Tiêu đề Bảng / Hình** | `PASS` | Tên bảng đặt **phía trên** bảng kèm `*Ghi chú:*` phía dưới; chú thích hình đặt **phía dưới** hình. |
| **Liên kết ảnh nhúng** | `PASS` | `../OUTPUT/figures/fig1_top_architecture.png`, `fig3_pipeline_trap_waveform.png`, `fig2_dual_backend_flow.png` đều tồn tại và đã kiểm tra trực quan. |
| **Chính sách Zero AI Watermark** | `PASS` | Không chứa bất kỳ dòng watermark/tác giả tự động nào. |
