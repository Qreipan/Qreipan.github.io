@echo off
chcp 65001 >nul
title Blog - New Post
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0new-post.ps1"
echo.
pause
