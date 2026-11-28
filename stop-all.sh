#!/usr/bin/env bash

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
cd "$DIR"

echo "=== Stopping PayVault Financial Ecosystem ==="

kill_pid_file() {
  FILE=$1
  NAME=$2
  if [ -f "$FILE" ]; then
    PID=$(cat "$FILE")
    if ps -p "$PID" > /dev/null 2>&1; then
      echo "Stopping $NAME (PID: $PID)..."
      kill "$PID" 2>/dev/null || true
    fi
    rm -f "$FILE"
  fi
}

kill_pid_file .frontend.pid "Frontend Dev Server"
kill_pid_file .gateway.pid "API Gateway"
kill_pid_file .transaction.pid "Transaction Service"
kill_pid_file .user.pid "User Service"
kill_pid_file .wallet.pid "Wallet Service"
kill_pid_file .eureka.pid "Eureka Server"

# Also clean up any orphan processes by port if needed
lsof -ti :9000 | xargs kill -9 2>/dev/null || true
lsof -ti :9080 | xargs kill -9 2>/dev/null || true
lsof -ti :9081 | xargs kill -9 2>/dev/null || true
lsof -ti :9082 | xargs kill -9 2>/dev/null || true
lsof -ti :9083 | xargs kill -9 2>/dev/null || true
lsof -ti :9761 | xargs kill -9 2>/dev/null || true
lsof -ti :5173 | xargs kill -9 2>/dev/null || true
lsof -ti :8080 | xargs kill -9 2>/dev/null || true
lsof -ti :8081 | xargs kill -9 2>/dev/null || true
lsof -ti :8082 | xargs kill -9 2>/dev/null || true
lsof -ti :8083 | xargs kill -9 2>/dev/null || true
lsof -ti :8761 | xargs kill -9 2>/dev/null || true

echo "All services stopped."
