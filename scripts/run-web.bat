@echo off
rem Chạy run-web.ps1 mà không cần đổi ExecutionPolicy
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-web.ps1" %*
exit /b %ERRORLEVEL%
