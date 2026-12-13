#!/usr/bin/env bash
# ==============================================================================
# Runner Script for Mục 2: Full-Coverage 100 MHz GLS Regression (Xcelium)
# Runs all 4 GLS suites x 2 SDF corners (-maxdelays, -mindelays) = 8 runs.
# Usage: bash gls_regression/run_gls_regression.sh
# ==============================================================================
set -euo pipefail

GLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${GLS_DIR}/.." && pwd)"
LOGS_DIR="${GLS_DIR}/logs"

mkdir -p "${LOGS_DIR}"

if ! command -v xrun >/dev/null 2>&1; then
    echo "[ERROR] 'xrun' not found in PATH. Run 'run_digital' first."
    exit 1
fi

STD_CELL_SIM="${PROJECT_ROOT}/lib/sky130_scl_9T_sim.v"
SRAM_MODEL="${PROJECT_ROOT}/rtl/memory/sky130_sram_2kbyte_1rw1r_32x512_8.v"
POSTROUTE_V="${PROJECT_ROOT}/backend_flow/outputs/innovus/riscv_core_top_postroute.v"

TESTS=(
    "bubble:${GLS_DIR}/tb_gls_100MHz.v:GLS 100MHz PASS"
    "ai:${GLS_DIR}/tb_gls_ai_benchmark.v:GLS-AI 100MHz PASS"
    "rv32im:${GLS_DIR}/tb_gls_isa_rv32im.v:GLS-RV32IM 100MHz PASS"
    "system:${GLS_DIR}/tb_gls_system.v:GLS-SYS 100MHz PASS"
)

CORNERS=("max:-maxdelays" "min:-mindelays")

cd "${PROJECT_ROOT}"

TOTAL=0
PASSED=0
FAILED=0

echo "=============================================================================="
echo " [MỤC 2] Xcelium Full-Coverage 100 MHz GLS Regression (8 Runs)"
echo "=============================================================================="

for t in "${TESTS[@]}"; do
    IFS=':' read -r NAME TB_PATH PASS_STR <<< "${t}"
    for c in "${CORNERS[@]}"; do
        IFS=':' read -r CNAME CFLAG <<< "${c}"
        TOTAL=$((TOTAL + 1))
        LOG="${LOGS_DIR}/gls_${NAME}_${CNAME}.log"
        echo ">>> Running [${NAME} | ${CNAME} (${CFLAG})] -> ${LOG}"

        xrun -64bit -timescale 1ns/1ps +define+USE_SDF "${CFLAG}" \
             -nowarn SDFNEP -nowarn SDFNSB -nowarn SDFINF \
             -v "${STD_CELL_SIM}" \
             "${SRAM_MODEL}" \
             "${POSTROUTE_V}" \
             "${TB_PATH}" \
             -l "${LOG}" >/dev/null 2>&1 || true

        SDFNET_CNT=$(grep -c "\*W,SDFNET" "${LOG}" 2>/dev/null || true)
        if grep -q "${PASS_STR}" "${LOG}" && [ "${SDFNET_CNT}" -eq 0 ]; then
            echo "    [PASS] ${NAME}_${CNAME} (SDFNET=0)"
            PASSED=$((PASSED + 1))
        else
            echo "    [FAIL] ${NAME}_${CNAME} (SDFNET=${SDFNET_CNT}) - inspect ${LOG}"
            FAILED=$((FAILED + 1))
        fi
    done
done

echo "=============================================================================="
echo " GLS REGRESSION SUMMARY: ${PASSED}/${TOTAL} PASSED, ${FAILED} FAILED"
echo "=============================================================================="
if [ "${FAILED}" -ne 0 ]; then
    exit 1
fi
