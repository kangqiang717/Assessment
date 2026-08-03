@echo off
REM ============================================================================
REM 本地开发启动（Spring profile=dev）
REM 用法：双击本文件，或在 PowerShell 中执行：
REM   .\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=dev"
REM ============================================================================
chcp 65001 >nul
cd /d "%~dp0..\.."

echo [dev] Starting assessment-backend with profile=dev ...
call .\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=dev"
pause
