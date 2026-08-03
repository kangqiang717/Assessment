#!/bin/bash
# 兼容旧路径：转发到 env/prod/scripts/stop.sh
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
exec bash "$SCRIPT_DIR/../env/prod/scripts/stop.sh"
