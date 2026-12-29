@echo off
rem Chạy setup-windows.ps1 mà không cần đổi ExecutionPolicy
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup-windows.ps1" %*
exit /b %ERRORLEVEL%
