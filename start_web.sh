#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

export SCBRIDGE_ROOT="$SCRIPT_DIR"
export TORCH_HOME="$SCRIPT_DIR/.cache/torch"
export HF_HOME="$SCRIPT_DIR/.cache/hf"
export MPLCONFIGDIR="$SCRIPT_DIR/.cache/matplotlib"
export NUMBA_CACHE_DIR="$SCRIPT_DIR/.cache/numba"
PORT="${PORT:-8000}"

if [[ -x ".venv/bin/python" ]]; then
  PY=".venv/bin/python"
elif command -v python3 >/dev/null 2>&1; then
  PY="python3"
else
  echo "[ERROR] 未找到 Python 3 环境，请先创建 .venv 并安装依赖。"
  exit 1
fi

echo "========================================================"
echo "  scBridge-FM 单细胞基因基础模型交互工作台"
echo "  访问地址: http://127.0.0.1:${PORT}"
echo "========================================================"
(sleep 2 && if command -v open >/dev/null 2>&1; then open "http://127.0.0.1:${PORT}"; elif command -v xdg-open >/dev/null 2>&1; then xdg-open "http://127.0.0.1:${PORT}"; fi) >/dev/null 2>&1 &
exec "$PY" -m uvicorn app.server:app --host 127.0.0.1 --port "$PORT"
