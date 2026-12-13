#!/usr/bin/env bash
# ==============================================================================
# Runner Script for Mục 1: Independent Signoff STA (Cadence Tempus SSV231)
# Usage: bash signoff_sta/run_sta.sh
# ==============================================================================
set -euo pipefail

STA_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${STA_DIR}/.." && pwd)"
LOGS_DIR="${STA_DIR}/logs"
REPORTS_DIR="${STA_DIR}/reports"

mkdir -p "${LOGS_DIR}" "${REPORTS_DIR}"
TIMESTAMP="$(date +"%Y%m%d_%H%M%S")"
LOG_FILE="${LOGS_DIR}/tempus_sta_${TIMESTAMP}.log"

if ! command -v tempus >/dev/null 2>&1; then
    echo "[ERROR] 'tempus' not found in PATH. Run 'run_digital' first."
    exit 1
fi

echo "=============================================================================="
echo " [MỤC 1] Cadence Tempus Signoff STA (100 MHz, MMMC + Post-Route SPEF)"
echo " Work Dir : ${STA_DIR}"
echo " Log File : ${LOG_FILE}"
echo "=============================================================================="

cd "${PROJECT_ROOT}"
tempus -stylus -files "${STA_DIR}/run_tempus_sta.tcl" -log "${LOG_FILE}"

echo "=============================================================================="
echo " Tempus STA Finished. Key Timing Summary (OCV + CPPR + SI):"
if [ -f "${REPORTS_DIR}/timing_summary.rpt" ]; then
    cat "${REPORTS_DIR}/timing_summary.rpt"
elif [ -f "${REPORTS_DIR}/analysis_summary.rpt" ]; then
    cat "${REPORTS_DIR}/analysis_summary.rpt"
fi
if [ -f "${REPORTS_DIR}/timing_summary_sram_derated.rpt" ]; then
    echo "------------------------------------------------------------------------------"
    echo " SRAM Corner Sensitivity (+10% Late / -10% Early derate on u_sram_2kb):"
    cat "${REPORTS_DIR}/timing_summary_sram_derated.rpt"
fi
echo " Violators check:"
if [ -f "${REPORTS_DIR}/all_violators.rpt" ]; then
    head -n 30 "${REPORTS_DIR}/all_violators.rpt"
fi
echo "=============================================================================="
