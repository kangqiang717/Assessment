#!/bin/bash
# 生产启动（profile=prod，外置 config/）
APP_HOME="/opt/assessment"
JAR_NAME="assessment-backend-1.0.0-SNAPSHOT.jar"
JAVA_OPTS="-Xms512m -Xmx1024m -Dfile.encoding=UTF-8"

export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-1.8.0-openjdk}"
export PATH="$JAVA_HOME/bin:$PATH"

cd "$APP_HOME" || exit 1

if [ ! -f "$APP_HOME/$JAR_NAME" ]; then
  echo "错误: 未找到 $APP_HOME/$JAR_NAME"
  exit 1
fi

mkdir -p "$APP_HOME/logs" "$APP_HOME/config"

nohup java $JAVA_OPTS -jar "$APP_HOME/$JAR_NAME" \
  --spring.profiles.active=prod \
  --spring.config.additional-location=file:$APP_HOME/config/ \
  > "$APP_HOME/logs/console.log" 2>&1 &

echo $! > "$APP_HOME/app.pid"
echo "已启动，PID=$(cat $APP_HOME/app.pid)"
echo "日志: $APP_HOME/logs/console.log 与 config/application-prod.yml 中的 app.log"
