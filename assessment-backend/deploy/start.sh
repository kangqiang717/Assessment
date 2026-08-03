#!/bin/bash
# 兼容旧路径：转发到 env/prod/scripts/start.sh
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
exec bash "$SCRIPT_DIR/../env/prod/scripts/start.sh"
