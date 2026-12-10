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
    echo [ERROR] .venv not found. Please install dependencies per README.md first.
    pause
    exit /b 1
)

echo ========================================================
echo   scBridge-FM Interactive Single-Cell Workbench
echo   Opening browser: http://127.0.0.1:%PORT%
echo ========================================================
start "" /min cmd /c "ping -n 3 127.0.0.1 >nul & start http://127.0.0.1:%PORT%"
".venv\Scripts\python.exe" -m uvicorn app.server:app --host 127.0.0.1 --port %PORT%
