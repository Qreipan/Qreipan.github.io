@echo off
chcp 65001 >nul
title Blog - Preview
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0dev.ps1"
echo.
pause
