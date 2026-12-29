@echo off
rem Chạy run-all.ps1 mà không cần đổi ExecutionPolicy
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-all.ps1" %*
exit /b %ERRORLEVEL%
