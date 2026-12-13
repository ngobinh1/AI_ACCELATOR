#!/usr/bin/env bash
# ==============================================================================
# Shell Execution Script for Cadence Genus Synthesis
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FLOW_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
LOGS_DIR="${FLOW_DIR}/logs/genus"

mkdir -p "${LOGS_DIR}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
LOG_FILE="${LOGS_DIR}/genus_run_${TIMESTAMP}.log"

echo "=============================================================================="
echo " Starting Cadence Genus Synthesis for riscv_core_top..."
echo " Work Directory: ${SCRIPT_DIR}"
echo " Log File:       ${LOG_FILE}"
echo "=============================================================================="

# Launch Genus in batch mode with Stylus Common UI
cd "${SCRIPT_DIR}"
genus -files "${SCRIPT_DIR}/run_genus.tcl" -log "${LOG_FILE}"

echo "=============================================================================="
echo " Genus Execution Finished. Review logs at: ${LOG_FILE}"
echo "=============================================================================="
