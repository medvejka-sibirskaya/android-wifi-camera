@echo off
rem Enables receiver autostart on login for the current user (no admin rights).
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0autostart.ps1"
pause
