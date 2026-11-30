@echo off
rem Spaces Kit: first-time setup (pick your mic and headphones, route everything through Voicemeeter)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1" %*
pause
