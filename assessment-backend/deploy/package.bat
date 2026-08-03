@echo off
chcp 65001 >nul
REM 打包生产部署包到 env\prod\（JAR + 配置 + 脚本）
REM 前端请单独在 assessment-frontend 目录执行 npm run build
setlocal

cd /d "%~dp0.."

echo [1/2] Maven 打包后端...
call .\mvnw.cmd clean package -DskipTests
if errorlevel 1 exit /b 1

echo [2/2] 组装 env\prod 部署目录...
set OUT=env\prod
if not exist "%OUT%\config" mkdir "%OUT%\config"
if not exist "%OUT%\scripts" mkdir "%OUT%\scripts"
if not exist "%OUT%\jar" mkdir "%OUT%\jar"

copy /y target\assessment-backend-1.0.0-SNAPSHOT.jar "%OUT%\jar\"
if exist "%OUT%\config\application-prod.yml" (
    echo 保留已有 %OUT%\config\application-prod.yml
) else if exist "deploy\application-prod.yml.example" (
    echo [警告] 未找到 env\prod\config\application-prod.yml，已从模板复制
    copy /y deploy\application-prod.yml.example "%OUT%\config\application-prod.yml"
) else (
    echo [错误] 缺少 env\prod\config\application-prod.yml
    exit /b 1
)

copy /y env\prod\scripts\start.sh "%OUT%\scripts\" 2>nul
copy /y env\prod\scripts\stop.sh "%OUT%\scripts\" 2>nul
copy /y env\prod\scripts\assessment.service "%OUT%\scripts\" 2>nul
copy /y deploy\nginx-assessment.conf "%OUT%\scripts\" 2>nul

echo.
echo 完成。生产包目录: %cd%\%OUT%
echo   jar\assessment-backend-1.0.0-SNAPSHOT.jar
echo   config\application-prod.yml
echo   scripts\
echo 前端请在 ..\assessment-frontend 执行 npm run build。
echo 详见 deploy\DEPLOY-KYLIN.md
pause
