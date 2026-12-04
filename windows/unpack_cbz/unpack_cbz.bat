@echo off
chcp 65001 > nul
cd /d "%~dp0"
title %~n0

powershell ^
    -NoLogo ^
    -ExecutionPolicy Bypass ^
    -File "%cd%\%~n0.ps1" ^
        -sourcePath "%USERPROFILE%\Downloads" ^
        -unpackPath "C:\Pictures\pic" ^
        -movePath "C:\Pictures\cbz"

pause
