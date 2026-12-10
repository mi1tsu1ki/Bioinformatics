@echo off
setlocal
cd /d "%~dp0"

set "SCBRIDGE_ROOT=%cd%"
set "TORCH_HOME=%cd%\.cache\torch"
set "HF_HOME=%cd%\.cache\hf"
set "MPLCONFIGDIR=%cd%\.cache\matplotlib"
set "NUMBA_CACHE_DIR=%cd%\.cache\numba"
if "%PORT%"=="" set "PORT=8000"

if not exist ".venv\Scripts\python.exe" (
    echo [ERROR] 未找到 .venv 虚拟环境，请先按 README 完成依赖安装。
    pause
    exit /b 1
)

echo ========================================================
echo   scBridge-FM 单细胞基因基础模型交互工作台
echo   访问地址: http://127.0.0.1:%PORT%
echo ========================================================
".venv\Scripts\python.exe" -m uvicorn app.server:app --host 127.0.0.1 --port %PORT%
