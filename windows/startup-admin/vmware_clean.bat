@echo off

echo Clean VMDK

cd /d "%~dp0"

echo PWD=%cd%

set "TOOL_BIN=C:\Program Files (x86)\VMware\VMware Workstation\vmware-vdiskmanager.exe"

for %%I in (.) do set "VM_NAME=%%~nxI"

echo VM_NAME=%VM_NAME%

echo Defragment the virtual disk
"%TOOL_BIN%" -d "%VM_NAME%.vmdk"

echo Compact (shrink) the virtual disk
"%TOOL_BIN%" -k "%VM_NAME%.vmdk"

pause
