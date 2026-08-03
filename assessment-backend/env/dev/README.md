# env/dev — 本地开发

启动（在 `assessment-backend` 根目录）：

```powershell
.\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=dev"
```

或：

```powershell
.\env\dev\start.bat
```

配置：`src/main/resources/application-dev.yml`
