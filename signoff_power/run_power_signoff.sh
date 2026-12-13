#!/usr/bin/env bash
# ==============================================================================
# Runner Script for Mục 3: Vector-Based Power Signoff (Xcelium VCD + Innovus)
# Usage: bash signoff_power/run_power_signoff.sh
# ==============================================================================
set -euo pipefail

PWR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${PWR_DIR}/.." && pwd)"
ACT_DIR="${PWR_DIR}/activity"
LOGS_DIR="${PWR_DIR}/logs"
REPORTS_DIR="${PWR_DIR}/reports"

mkdir -p "${ACT_DIR}" "${LOGS_DIR}" "${REPORTS_DIR}"
TIMESTAMP="$(date +"%Y%m%d_%H%M%S")"

for tool in xrun innovus; do
    if ! command -v "${tool}" >/dev/null 2>&1; then
        echo "[ERROR] '${tool}' not found in PATH. Run 'run_digital' first."
        exit 1
    fi
done

cd "${PROJECT_ROOT}"

echo "=============================================================================="
echo " [MỤC 3 - STEP 1] Generating 100 MHz -maxdelays VCD (AI smdot.i8)..."
echo "=============================================================================="
xrun -64bit -timescale 1ns/1ps +access+r +define+USE_SDF -maxdelays \
     -nowarn SDFNEP -nowarn SDFNSB -nowarn SDFINF \
     -v lib/sky130_scl_9T_sim.v \
     rtl/memory/sky130_sram_2kbyte_1rw1r_32x512_8.v \
     backend_flow/outputs/innovus/riscv_core_top_postroute.v \
     "${PWR_DIR}/tb_gls_power_ai.v" \
     -l "${LOGS_DIR}/xrun_vcd_${TIMESTAMP}.log"

echo "=============================================================================="
echo " [MỤC 3 - STEP 2] Running Vector-Based Power Analysis in Innovus..."
echo "=============================================================================="
innovus -stylus -files "${PWR_DIR}/run_power_analysis.tcl" \
        -log "${LOGS_DIR}/innovus_power_${TIMESTAMP}.log"

echo "=============================================================================="
echo " Vector-Based Power Signoff Complete. Summary:"
if [ -f "${REPORTS_DIR}/power_ai_100MHz_vcd.rpt" ]; then
    tail -n 30 "${REPORTS_DIR}/power_ai_100MHz_vcd.rpt"
fi
echo "=============================================================================="
