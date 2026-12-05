@echo off
chcp 65001 >nul
title Blog - First Push
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0first-push.ps1"
echo.
pause
