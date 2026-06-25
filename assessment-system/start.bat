@echo off
REM ============================================================================
REM 考核评估系统 - Windows 一键启动脚本
REM 用法：双击本文件，或在 cmd 中执行 start.bat
REM 前置：MySQL 已启动，且已执行上级目录的 初始化脚本.sql
REM ============================================================================

REM 控制台使用 UTF-8，避免中文日志乱码
chcp 65001 >nul

REM JDK 8（须为 JDK，不能仅为 JRE，否则 mvn compile 会失败）
set JAVA_HOME=D:\Program Files\Java\jdk1.8.0_491
set PATH=%JAVA_HOME%\bin;%PATH%

cd /d "%~dp0"
if exist target\assessment-system-1.0.0-SNAPSHOT.jar (
    echo Starting assessment-system...
    java -jar target\assessment-system-1.0.0-SNAPSHOT.jar
) else (
    echo JAR not found. Building project...
    if exist "%TEMP%\apache-maven-3.9.9\bin\mvn.cmd" (
        call "%TEMP%\apache-maven-3.9.9\bin\mvn.cmd" clean package -DskipTests
    ) else (
        echo Please install Maven or run: mvn clean package -DskipTests
        pause
        exit /b 1
    )
    java -jar target\assessment-system-1.0.0-SNAPSHOT.jar
)
