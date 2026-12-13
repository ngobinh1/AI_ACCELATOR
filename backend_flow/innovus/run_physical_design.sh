#!/usr/bin/env bash
# ==============================================================================
# Shell Execution Script for Cadence Innovus Physical Design
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FLOW_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
LOGS_DIR="${FLOW_DIR}/logs/innovus"

mkdir -p "${LOGS_DIR}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
LOG_FILE="${LOGS_DIR}/innovus_run_${TIMESTAMP}.log"

echo "=============================================================================="
echo " Starting Cadence Innovus Physical Design for riscv_core_top..."
echo " Work Directory: ${SCRIPT_DIR}"
echo " Log File:       ${LOG_FILE}"
echo "=============================================================================="

# Launch Innovus in batch mode with Stylus Common UI
cd "${SCRIPT_DIR}"
innovus -stylus -files "${SCRIPT_DIR}/run_innovus.tcl" -log "${LOG_FILE}"

echo "=============================================================================="
echo " Innovus Execution Finished. Review logs at: ${LOG_FILE}"
echo "=============================================================================="
