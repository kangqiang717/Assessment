# env/prod — 生产部署包

| 路径 | 说明 |
|------|------|
| `config/application-prod.yml` | 生产外置配置（部署到服务器 `/opt/assessment/config/`） |
| `jar/` | `deploy/package.bat` 输出的可执行 jar |
| `scripts/` | start.sh / stop.sh / assessment.service |

打包：

```powershell
.\deploy\package.bat
```

服务器启动：

```bash
java -jar assessment-backend-1.0.0-SNAPSHOT.jar \
  --spring.profiles.active=prod \
  --spring.config.additional-location=file:/opt/assessment/config/
```
