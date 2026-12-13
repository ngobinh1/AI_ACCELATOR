# CITATION AUDIT — Kiểm Toán Trích Dẫn (`CITATION_AUDIT.md`)

Kiểm tra theo chuỗi: `Citation exists? → Source exists? → Source supports claim? → Location is correct? → Date/version appropriate?`

| Citation / Source Path | Tồn tại trên đĩa? | Hỗ trợ đúng Claim? | Vị trí / Dòng chính xác? | Ngày / Phiên bản phù hợp? | Kết luận |
|---|---|---|---|---|---|
| `rtl/core/core_top.v` | Yes | Yes (Top, SRAM, APB, `u_sync_rst_n`, `w_sram_oob_error`) | Verified (`L4-9, L129, L166-224, L194-200, L256-578`) | `2026-12-03 08:44` (Current RTL) | **PASS** |
| `rtl/core/sync_2ff.v` | Yes | Yes (2-FF sync + `ASYNC_REG`, `keep="true"`) | Verified (`L18-31`) | `2026-12-03 08:43` (Current RTL) | **PASS** |
| `rtl/core/{stage_if,stage_id_ex,stage_mem_wb,instruction_decoder,alu,booth_multiplier_32b,simd_mac_unit,forwarding_unit,hazard_unit,csr,rvc_decompressor,register_file,imm_gen,branch_comparator,be_gen,st_align,load_align,pipe_reg_if_id,pipe_reg_ex_mem}.v` | Yes | Yes (đọc trực tiếp tất cả module) | Verified | `8355b21` | **PASS** |
| `rtl/bus/apb_bridge.v` & `rtl/memory/sky130_sram_2kbyte_1rw1r_32x512_8.v` | Yes | Yes (APB4 FSM & half-cycle SRAM) | Verified (`apb:L41-123`; `sram:L46-107`) | `8355b21` | **PASS** |
| `firmware/{Start.S,bublesoft.c,link.ld}` & `Makefile` | Yes | Yes (2KB link map, stack, compiler flags, 9 TBs) | Verified | `8355b21` | **PASS** |
| `report_project/sim_all_20261204.log` | Yes | Yes (9/9 TB PASS, `472` cyc, `CPI 1.372`, `24` cyc AI) | Verified (`L1-675`) | `2026-12-04 18:26` (Re-run) | **PASS** |
| `gls_regression/logs/gls_*.log` (8 files) & `tb_gls_*.v` | Yes | Yes (8/8 PASS, `SDFNET=0`, `414/23/217/135` cyc) | Verified | `2026-12-03` | **PASS** |
| `runs/phase8_pnr_signoff/` (`stat.rpt`, `or_metrics_out.json`, `summary.rpt`, `power.rpt`, `final/`) | Yes | Yes (`11,485` Yosys, `29,508` PnR, `49.05 MHz` TT, `0.032%` IR, `17.92 mW`, `38 MB` GDS) | Verified | `2026-10-14` (`8355b21`) | **PASS** |
| `backend_flow/reports/genus/report_qor.rpt` & `backend_flow/reports/innovus/*.rpt` | Yes | Yes (`12,185` Genus, `18,259` Innovus, `0` DRC/Conn/Ant, GDS LEF note) | Verified | `2026-12-03 17:14–18:13` | **PASS** |
| `signoff_sta/reports/{timing_summary,timing_summary_sram_derated,setup_late_sram_derated,all_violators,si_noise,check_timing}.rpt` | Yes | Yes (`+0.028 ns` nominal, `-0.023 ns` derated 5 FEP, `0` SI) | Verified | `2026-12-03 18:14` | **PASS** |
| `signoff_power/reports/power_ai_100MHz_vcd.rpt` | Yes | Yes (`26.16 mW` @ `1.62 V`, `20401/20401` 100% VCD) | Verified (`L16-101`) | `2026-12-03 18:19` | **PASS** |
| `report_project/OUTPUT/figures/fig{1,2,3}*.png` | Yes | Yes (đã kiểm tra ảnh trực quan bằng `read_file`) | Verified | `2026-12-04` | **PASS** |

**Citation Audit Verdict:** **PASS (`0` broken citations, `0` unverified sources).**
