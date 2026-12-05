@echo off
chcp 65001 >nul
title Blog - Categories
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0categories.ps1"
echo.
pause
