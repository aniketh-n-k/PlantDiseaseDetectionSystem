@echo off
title AI Plant Disease Prediction Service
echo ===================================================================
echo Starting AI Plant Disease Detection Microservice on Port 5000...
echo ===================================================================
cd /d "%~dp0"

python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python is not installed or not in system PATH!
    pause
    exit /b 1
)

echo [*] Checking dependencies...
python -c "import flask, PIL, numpy" >nul 2>&1
if %errorlevel% neq 0 (
    echo [*] Installing missing Python requirements...
    python -m pip install -r ai_module\requirements.txt
)

echo [*] Starting Flask REST API at http://127.0.0.1:5000 ...
python ai_module\app.py
pause
