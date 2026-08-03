#!/bin/bash
APP_HOME="/opt/assessment"
PID_FILE="$APP_HOME/app.pid"

if [ -f "$PID_FILE" ]; then
  PID=$(cat "$PID_FILE")
  if kill -0 "$PID" 2>/dev/null; then
    kill "$PID"
    echo "已停止进程 $PID"
  else
    echo "进程 $PID 不存在"
  fi
  rm -f "$PID_FILE"
else
  pkill -f "assessment-backend-1.0.0-SNAPSHOT.jar" && echo "已按 jar 名结束进程" || echo "未找到运行中的进程"
fi
