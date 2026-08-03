@echo off
REM 兼容入口：转发到 env\dev\start.bat
cd /d "%~dp0"
call env\dev\start.bat
