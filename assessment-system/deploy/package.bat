@echo off
chcp 65001 >nul
REM Windows 上一键打包后端部署包（JAR + 配置 + SQL + 脚本）
REM 前端请单独在 assessment-frontend 目录执行 npm run build
setlocal

set JAVA_HOME=D:\Program Files\Java\jdk1.8.0_491
set PATH=%JAVA_HOME%\bin;%PATH%

cd /d "%~dp0.."

echo [1/2] Maven 打包后端...
if exist "%TEMP%\apache-maven-3.9.9\bin\mvn.cmd" (
    call "%TEMP%\apache-maven-3.9.9\bin\mvn.cmd" clean package -DskipTests
) else (
    mvn clean package -DskipTests
)
if errorlevel 1 exit /b 1

echo [2/2] 组装部署目录...
set OUT=deploy\release
if exist "%OUT%" rmdir /s /q "%OUT%"
mkdir "%OUT%"
mkdir "%OUT%\config"
mkdir "%OUT%\sql"
mkdir "%OUT%\scripts"

copy /y target\assessment-system-1.0.0-SNAPSHOT.jar "%OUT%\"
if exist "application-prod.yml" (
    copy /y application-prod.yml "%OUT%\config\"
) else if exist "deploy\application-prod.yml.example" (
    echo [警告] 未找到 application-prod.yml，已复制模板 deploy\application-prod.yml.example
    echo        请将其复制为 application-prod.yml 并填写数据库密码后再部署！
    copy /y deploy\application-prod.yml.example "%OUT%\config\application-prod.yml"
) else (
    echo [错误] 缺少 application-prod.yml 与 deploy\application-prod.yml.example
    exit /b 1
)
copy /y deploy\start.sh "%OUT%\scripts\"
copy /y deploy\stop.sh "%OUT%\scripts\"
copy /y deploy\assessment.service "%OUT%\scripts\"
copy /y deploy\nginx-assessment.conf "%OUT%\scripts\" 2>nul
copy /y "..\初始化脚本.sql" "%OUT%\sql\"
copy /y "..\通知测试数据.sql" "%OUT%\sql\" 2>nul

echo.
echo 完成。后端部署包: %cd%\%OUT%
echo 前端请在 ..\assessment-frontend 执行 npm run build，将 dist 部署到 Nginx。
echo 详见 deploy\DEPLOY-KYLIN.md
pause
