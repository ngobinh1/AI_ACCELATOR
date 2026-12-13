# CALCULATION LEDGER — Sổ Tính Toán Kiểm Chứng (`CALCULATION_LEDGER.md`)

Mọi giá trị suy dẫn bằng công thức đều ghi rõ công thức, đầu vào, đơn vị và nguồn gốc.

---

### C01 — CPI & IPC của Bubble Sort (Chạy lại RTL `2026-12-04`)
```yaml
metric: CPI & IPC (Bubble Sort với u_sync_rst_n)
formula: "CPI = Total_Cycles / Total_Instructions ; IPC = Total_Instructions / Total_Cycles"
inputs:
  Total_Cycles: 472 (report_project/sim_all_20261204.log:135)
  Total_Instructions: 344 (report_project/sim_all_20261204.log:136)
units: "cycles/instr, instr/cycle"
result:
  CPI: "472 / 344 = 1.37209 -> 1.372 (khớp log:140)"
  IPC: "344 / 472 = 0.72881 -> 0.729 (khớp log:141)"
source: "report_project/sim_all_20261204.log:135-141"
```

### C02 — Speedup AI Benchmark (`smdot.i8` 16-element INT8 dot-product)
```yaml
metric: Speedup AI Kernel (RTL 2026-12-04)
formula: "Speedup = Baseline_Scalar_Cycles / SIMD_Cycles"
inputs:
  Baseline_Scalar_Cycles: 320 (ước lượng baseline trong tb_ai_benchmark / log:521)
  SIMD_Cycles: 24 (report_project/sim_all_20261204.log:520)
units: "x (lần)"
result: "320 / 24 = 13.3333x -> 13.33x (khớp log:522)"
source: "report_project/sim_all_20261204.log:520-522"
```

### C03 — Tổng số test case RTL có hướng dẫn đã chạy trong `make sim-all` (`2026-12-04`)
```yaml
metric: Tổng số test assertions trong 7 directed TBs + 2 benchmark TBs
formula: "Total_Directed = TB2 + TB3 + TB4 + TB5 + TB7 + TB8 + TB9"
inputs:
  tb_phase2_math_ai: 113
  tb_phase3_hazards: 16
  tb_rvc_decompressor: 31
  tb_rvc_pipeline: 6
  tb_phase5_datapath_p0: 10
  tb_phase6_control_traps: 9
  tb_isa_compliance: 31
units: "assertions / test cases"
result: "113 + 16 + 31 + 6 + 10 + 9 + 31 = 216 directed test cases PASS + 2 end-to-end benchmarks (tb_bubble_sort, tb_ai_benchmark) PASS"
source: "report_project/sim_all_20261204.log"
```

### C04 — Tần số cực đại Luồng A (OpenLane2, `nom_tt_025C_1v80`)
```yaml
metric: Fmax (OpenLane2 TT 25C 1.80V)
formula: "T_min = T_target - Setup_WNS ; Fmax = 1000 / T_min"
inputs:
  T_target: 12.0 ns (riscv_core_top.sdc:3)
  Setup_WNS: -8.3878 ns (runs/phase8_pnr_signoff/53-openroad-stapostpnr/summary.rpt)
units: "ns, MHz"
result:
  T_min: "12.0 - (-8.3878) = 20.3878 ns (~20.39 ns)"
  Fmax: "1000 / 20.3878 = 49.0489 MHz (~49.05 MHz; PROJECT_PHASES_SUMMARY.md ghi 49.04 MHz)"
source: "runs/phase8_pnr_signoff/53-openroad-stapostpnr/summary.rpt, riscv_core_top.sdc:3"
```

### C05 — Phần trăm sụt áp IR Drop Luồng A (OpenLane2)
```yaml
metric: Worst IR Drop % VDD (OpenLane2 TT)
formula: "IR_Drop_Pct = (Worst_Drop_V / Nominal_VDD_V) * 100"
inputs:
  Worst_Drop_V: 0.000577347 V (54-openroad-irdropreport/or_metrics_out.json)
  Nominal_VDD_V: 1.80 V
units: "%"
result: "(0.000577347 / 1.80) * 100 = 0.03207% -> ~0.03% VDD (0.577 mV)"
source: "runs/phase8_pnr_signoff/54-openroad-irdropreport/or_metrics_out.json"
```

### C06 — Diện tích Die & Macro Luồng B (Cadence Innovus 100 MHz)
```yaml
metric: Die Area (mm^2) & Macro Area Ratio (Luồng B)
formula: "Die_Area_um2 = W * H ; Die_Area_mm2 = Die_Area_um2 / 1e6 ; Core_Area_um2 = (W - 2*M) * (H - 2*M)"
inputs:
  Die_W: 1100 um (backend_flow/common/project_config.tcl:92)
  Die_H: 850 um (backend_flow/common/project_config.tcl:92)
  Margin: 50 um mỗi cạnh (project_config.tcl:93)
  Total_Cell_Area: 564102.161 um^2 (backend_flow/reports/innovus/report_area_postroute.rpt:3)
units: "um^2, mm^2"
result:
  Die_Area: "1100 * 850 = 935,000 um^2 = 0.935 mm^2"
  Core_Area: "1000 * 750 = 750,000 um^2 = 0.750 mm^2"
source: "backend_flow/common/project_config.tcl:92-93, report_area_postroute.rpt:3"
```

### C07 — Tần số cực đại danh định Luồng B (Cadence Tempus STA Nominal)
```yaml
metric: Fmax danh định Luồng B (Nominal View Setup SS 1.62V 125C + SRAM TT)
formula: "T_min = T_target - Setup_WNS ; Fmax = 1000 / T_min"
inputs:
  T_target: 10.0 ns (backend_flow/constraints/functional.sdc:7)
  Setup_WNS_nominal: +0.028 ns (signoff_sta/reports/timing_summary.rpt:10)
  Setup_WNS_derated: -0.023 ns (signoff_sta/reports/timing_summary_sram_derated.rpt:10)
units: "ns, MHz"
result:
  Nominal_Fmax: "1000 / (10.0 - 0.028) = 1000 / 9.972 = 100.28 MHz (đạt 100 MHz)"
  Derated_SRAM_Fmax: "1000 / (10.0 - (-0.023)) = 1000 / 10.023 = 99.77 MHz (dưới derate +10% SRAM)"
source: "signoff_sta/reports/timing_summary.rpt:10, timing_summary_sram_derated.rpt:10"
```

### C08 — Độ phủ công suất Luồng B (`power_ai_100MHz_vcd.rpt`)
```yaml
metric: Breakdown công suất tại 100 MHz (1.62 V, VCD AI benchmark)
formula: "Check sum of components"
inputs:
  Internal: 15.57179498 mW (59.5346%)
  Switching: 10.53687708 mW (40.2849%)
  Leakage: 0.04720355 mW (0.1805%)
  Total: 26.15587561 mW
units: "mW, %"
result: "15.5718 + 10.5369 + 0.0472 = 26.1559 mW (100.0000%), khớp Total Power 26.16 mW"
source: "signoff_power/reports/power_ai_100MHz_vcd.rpt:51-54"
```
