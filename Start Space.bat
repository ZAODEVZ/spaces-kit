@echo off
rem Spaces Kit: re-apply the routing, then open the always-on-top Space panel
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1" >nul
start "" powershell -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0panel.ps1"
