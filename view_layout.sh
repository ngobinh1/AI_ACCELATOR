#!/usr/bin/env bash
# ==============================================================================
# Open Final Post-Route Physical Layout in Cadence Innovus GUI (Stylus CUI)
# Usage: bash view_layout.sh
# ==============================================================================
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
POSTROUTE_DB="${PROJECT_ROOT}/backend_flow/outputs/innovus/checkpoints/postRoute"
VIEW_TCL="${PROJECT_ROOT}/backend_flow/innovus/view_layout.tcl"
LOGS_DIR="${PROJECT_ROOT}/backend_flow/logs/innovus"

if ! command -v innovus >/dev/null 2>&1; then
    echo "[ERROR] 'innovus' not found in PATH. Run 'run_digital' first."
    exit 1
fi

if [ ! -e "${POSTROUTE_DB}" ]; then
    echo "[ERROR] Post-route checkpoint not found: ${POSTROUTE_DB}"
    echo "        Run 'bash run_full_flow.sh' first."
    exit 1
fi

if [ -z "${DISPLAY:-}" ]; then
    echo "[GUI] DISPLAY is not set — cannot open Innovus GUI in a headless shell."
    echo "      Open a VNC/X11 terminal (with DISPLAY set) and run:"
    echo "      bash ${PROJECT_ROOT}/view_layout.sh"
    exit 0
fi

mkdir -p "${LOGS_DIR}"
cd "${PROJECT_ROOT}/backend_flow/innovus"

echo "[GUI] Opening Innovus Stylus GUI for ${POSTROUTE_DB}..."
innovus -stylus -files "${VIEW_TCL}" -log "${LOGS_DIR}/view_layout.log"
