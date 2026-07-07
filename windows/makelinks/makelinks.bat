@echo off
chcp 65001 > nul
cd /d "%~dp0"
title makelinks

set "TARGET_ROOT=C:\test"
rem The targets must have quotes
for %%i in (
    "D:\te st"
    "E:\test"
    "F:\test"
) do (
    echo "Link '%%i' to '%TARGET_ROOT%'"
    powershell -NoLogo -ExecutionPolicy Bypass -File "%cd%\%~n0.ps1" -sourceRoot %%i -targetRoot "%TARGET_ROOT%"
)

pause
