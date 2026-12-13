#!/usr/bin/env bash
# ==============================================================================
# Master Full-Flow Runner: Clean RTL -> RTL Sim -> Genus -> Innovus -> Tempus -> GLS -> Power
# Always starts from scratch (removes stale outputs/checkpoints) with hard gates.
# Usage: bash run_full_flow.sh
# ==============================================================================
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${PROJECT_ROOT}"

for tool in genus innovus tempus xrun; do
    if ! command -v "${tool}" >/dev/null 2>&1; then
        echo "[ERROR] '${tool}' not found in PATH. Run 'run_digital' first."
        exit 1
    fi
done

echo "=============================================================================="
echo " [STEP 0] Cleaning stale outputs, checkpoints, temp dirs, and reports"
echo "=============================================================================="
rm -rf "${PROJECT_ROOT}/backend_flow/outputs/genus" \
       "${PROJECT_ROOT}/backend_flow/outputs/innovus" \
       "${PROJECT_ROOT}/backend_flow/reports/genus" \
       "${PROJECT_ROOT}/backend_flow/reports/innovus" \
       "${PROJECT_ROOT}/backend_flow/genus/fv" \
       "${PROJECT_ROOT}/backend_flow/innovus/timingReports" \
       "${PROJECT_ROOT}/backend_flow/innovus/innovus_temp_"* \
       "${PROJECT_ROOT}/backend_flow/innovus/.GenusRestruct_"* \
       "${PROJECT_ROOT}/backend_flow/innovus/riscv_core_top.checkPin.rpt" \
       "${PROJECT_ROOT}/backend_flow/logs/rtl_sim" \
       "${PROJECT_ROOT}/signoff_sta/reports" \
       "${PROJECT_ROOT}/signoff_power/activity" \
       "${PROJECT_ROOT}/signoff_power/reports" \
       "${PROJECT_ROOT}/gls_regression/logs" \
       "${PROJECT_ROOT}/xcelium.d" \
       "${PROJECT_ROOT}/riscv_core_top_postroute.sdf.X" \
       "${PROJECT_ROOT}/rc_corner_nominal.missing_nets.rpt" \
       "${PROJECT_ROOT}/voltus_power_missing_netnames.rpt"

echo "=============================================================================="
echo " [STEP 1/6] Pre-Synthesis RTL Functional Regression Gate (Xcelium, 4 Suites)"
echo "=============================================================================="
mkdir -p "${PROJECT_ROOT}/backend_flow/logs/rtl_sim"
RTL_SIM_FILES=(
    "rtl/bus/apb_bridge.v"
    "rtl/core/be_gen.v"
    "rtl/core/st_align.v"
    "rtl/core/load_align.v"
    "rtl/core/imm_gen.v"
    "rtl/core/instruction_decoder.v"
    "rtl/core/branch_comparator.v"
    "rtl/core/alu.v"
    "rtl/core/booth_multiplier_32b.v"
    "rtl/core/simd_mac_unit.v"
    "rtl/core/register_file.v"
    "rtl/core/rvc_decompressor.v"
    "rtl/core/sync_2ff.v"
    "rtl/core/csr.v"
    "rtl/core/forwarding_unit.v"
    "rtl/core/hazard_unit.v"
    "rtl/core/stage_if.v"
    "rtl/core/pipe_reg_if_id.v"
    "rtl/core/stage_id_ex.v"
    "rtl/core/pipe_reg_ex_mem.v"
    "rtl/core/stage_mem_wb.v"
    "rtl/memory/sky130_sram_2kbyte_1rw1r_32x512_8.v"
    "rtl/core/core_top.v"
)
RTL_SUITES=(
    "bubble:gls_regression/tb_gls_100MHz.v:GLS 100MHz PASS"
    "ai:gls_regression/tb_gls_ai_benchmark.v:GLS-AI 100MHz PASS"
    "rv32im:gls_regression/tb_gls_isa_rv32im.v:GLS-RV32IM 100MHz PASS"
    "system:gls_regression/tb_gls_system.v:GLS-SYS 100MHz PASS"
)
for s in "${RTL_SUITES[@]}"; do
    IFS=':' read -r SNAME STB SPASS <<< "${s}"
    SLOG="${PROJECT_ROOT}/backend_flow/logs/rtl_sim/rtl_${SNAME}.log"
    xrun -64bit -timescale 1ns/1ps +incdir+rtl/defines \
         "${RTL_SIM_FILES[@]}" "${STB}" -l "${SLOG}" >/dev/null 2>&1 || true
    if ! grep -q "${SPASS}" "${SLOG}"; then
        echo "[GATE FAIL] Pre-synthesis RTL test '${SNAME}' failed! Inspect ${SLOG}"
        exit 1
    fi
    echo "    [PASS] RTL ${SNAME}"
done
rm -rf "${PROJECT_ROOT}/xcelium.d"
echo "[GATE PASS] Pre-synthesis RTL functional regression clean."

echo "=============================================================================="
echo " [STEP 2/6] Cadence Genus Logic Synthesis (from RTL)"
echo "=============================================================================="
bash "${PROJECT_ROOT}/backend_flow/genus/run_synthesis.sh"

LATEST_GENUS_LOG="$(ls -t "${PROJECT_ROOT}/backend_flow/logs/genus"/genus_run_*.log | head -n 1)"
if grep -qE "TUI-61|VLOGPT-650|TUI-17|CDFG-428|TUI-273" "${LATEST_GENUS_LOG}"; then
    echo "[GATE FAIL] Genus reported critical synthesis error in ${LATEST_GENUS_LOG}"
    exit 1
fi
if [ ! -s "${PROJECT_ROOT}/backend_flow/outputs/genus/riscv_core_top_netlist.v" ] || \
   [ ! -s "${PROJECT_ROOT}/backend_flow/outputs/genus/riscv_core_top_sdc.sdc" ]; then
    echo "[GATE FAIL] Genus outputs missing!"
    exit 1
fi
echo "[GATE PASS] Genus synthesis clean. Proceeding to Innovus P&R..."

echo "=============================================================================="
echo " [STEP 3/6] Cadence Innovus Full Physical Design (Stages 0..8 from scratch)"
echo "=============================================================================="
bash "${PROJECT_ROOT}/backend_flow/innovus/run_physical_design.sh"

LATEST_INN_LOG="$(ls -t "${PROJECT_ROOT}/backend_flow/logs/innovus"/innovus_run_*.log | head -n 1)"
if ! grep -qF "[STAGE 8 PASS]" "${LATEST_INN_LOG}"; then
    echo "[GATE FAIL] Innovus did not reach [STAGE 8 PASS]! Check ${LATEST_INN_LOG}"
    exit 1
fi
if ! grep -q "No DRC violations were found" "${PROJECT_ROOT}/backend_flow/reports/innovus/riscv_core_top_drc.rpt"; then
    echo "[GATE FAIL] Innovus DRC violations detected!"
    exit 1
fi
if ! grep -q "Found no problems or warnings" "${PROJECT_ROOT}/backend_flow/reports/innovus/riscv_core_top_conn.rpt"; then
    echo "[GATE FAIL] Innovus connectivity violations detected!"
    exit 1
fi
if ! grep -q "No Ant violations were found" "${PROJECT_ROOT}/backend_flow/reports/innovus/riscv_core_top_antenna.rpt"; then
    echo "[GATE FAIL] Innovus antenna violations detected!"
    exit 1
fi
if grep -q "VIOLATED" "${PROJECT_ROOT}/backend_flow/reports/innovus/report_timing_postroute.rpt"; then
    echo "[GATE FAIL] Innovus post-route setup timing VIOLATED! Inspect report_timing_postroute.rpt"
    exit 1
fi
if grep -q "VIOLATED" "${PROJECT_ROOT}/backend_flow/reports/innovus/report_timing_postroute_hold.rpt"; then
    echo "[GATE FAIL] Innovus post-route hold timing VIOLATED! Inspect report_timing_postroute_hold.rpt"
    exit 1
fi
echo "[GATE PASS] Innovus P&R physical & timing checks clean. Proceeding to Tempus STA..."

echo "=============================================================================="
echo " [STEP 4/6] Cadence Tempus Signoff STA (OCV + CPPR + SI)"
echo "=============================================================================="
bash "${PROJECT_ROOT}/signoff_sta/run_sta.sh"

TEMPUS_SUM="${PROJECT_ROOT}/signoff_sta/reports/timing_summary.rpt"
if [ ! -s "${TEMPUS_SUM}" ]; then
    echo "[GATE FAIL] Tempus timing_summary.rpt missing!"
    exit 1
fi
if awk '
    /# SETUP/ { sec="setup"; next }
    /# HOLD/  { sec="hold";  next }
    /# DRV/   { sec="drv";   next }
    (sec=="setup" || sec=="hold") && /View : ALL/ {
        if ($4 ~ /^-/ || $6 != 0) { bad=1 }
    }
    END { exit bad }
' "${TEMPUS_SUM}"; then
    echo "[GATE PASS] Tempus Signoff STA (Nominal OCV + CPPR + SI) Setup & Hold MET (FEP=0)."
else
    echo "[GATE FAIL] Tempus Signoff STA has Setup or Hold violations! Inspect ${TEMPUS_SUM}"
    exit 1
fi

echo "=============================================================================="
echo " [STEP 5/6] Xcelium Full-Coverage 100 MHz GLS Regression (8 Runs)"
echo "=============================================================================="
bash "${PROJECT_ROOT}/gls_regression/run_gls_regression.sh"

echo "=============================================================================="
echo " [STEP 6/6] Vector-Based Dynamic Power Signoff (Xcelium VCD + Innovus)"
echo "=============================================================================="
bash "${PROJECT_ROOT}/signoff_power/run_power_signoff.sh"

LATEST_PWR_LOG="$(ls -t "${PROJECT_ROOT}/signoff_power/logs"/innovus_power_*.log | head -n 1)"
if ! grep -qE "Total annotation coverage.*= 100%|Total Nets :.*= 100%" "${LATEST_PWR_LOG}"; then
    echo "[GATE FAIL] Power VCD annotation coverage < 100%! Check ${LATEST_PWR_LOG}"
    exit 1
fi
echo "[GATE PASS] Vector-based power signoff annotated at 100%."

echo "=============================================================================="
echo " FULL ASIC FLOW COMPLETE!"
echo "   Genus QOR : ${PROJECT_ROOT}/backend_flow/reports/genus/report_qor.rpt"
echo "   Innovus   : ${PROJECT_ROOT}/backend_flow/reports/innovus/report_qor_postroute.rpt"
echo "   Tempus    : ${PROJECT_ROOT}/signoff_sta/reports/timing_summary.rpt"
echo "   Power     : ${PROJECT_ROOT}/signoff_power/reports/power_ai_100MHz_vcd.rpt"
echo "=============================================================================="

if [ "${OPEN_LAYOUT_GUI:-1}" = "1" ]; then
    if [ -n "${DISPLAY:-}" ]; then
        echo "[GUI] Launching Innovus Layout Viewer for postRoute checkpoint..."
        echo "      (Close Innovus GUI when done, or run with OPEN_LAYOUT_GUI=0 to skip.)"
        bash "${PROJECT_ROOT}/view_layout.sh"
    else
        echo "[GUI] DISPLAY is not set — skipping auto GUI launch."
        echo "      Open a VNC/X11 terminal and run: bash ${PROJECT_ROOT}/view_layout.sh"
    fi
fi
