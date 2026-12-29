@echo off
rem Chạy collect_evidence.ps1 mà không cần đổi ExecutionPolicy
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0collect_evidence.ps1" %*
exit /b %ERRORLEVEL%
