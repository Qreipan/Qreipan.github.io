@echo off
chcp 65001 >nul
title Blog - Publish
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0publish.ps1" -Interactive
echo.
pause
