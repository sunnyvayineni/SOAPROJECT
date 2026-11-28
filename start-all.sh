#!/usr/bin/env bash
set -e

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
cd "$DIR"

echo "=== Starting PayVault Financial Ecosystem (9000-Series Ports) ==="

# 1. Start PostgreSQL
echo "Starting PostgreSQL container on port 5433..."
docker compose up -d postgres

# 2. Wait for PostgreSQL
echo "Waiting for PostgreSQL to be healthy..."
until docker exec payvault-postgres pg_isready -U postgres > /dev/null 2>&1; do
  sleep 1
done
echo "PostgreSQL is ready!"

# 3. Detect Java 17
if [ -z "$JAVA_HOME" ]; then
  if [ -d "/opt/homebrew/Cellar/openjdk@17/17.0.20/libexec/openjdk.jdk/Contents/Home" ]; then
    export JAVA_HOME="/opt/homebrew/Cellar/openjdk@17/17.0.20/libexec/openjdk.jdk/Contents/Home"
  elif command -v /usr/libexec/java_home > /dev/null 2>&1; then
    export JAVA_HOME=$(/usr/libexec/java_home -v 17 2>/dev/null || /usr/libexec/java_home)
  fi
fi
echo "Using JAVA_HOME: $JAVA_HOME"

# 4. Build backend jars if needed
if [ ! -f "eureka-server/target/eureka-server-1.0.0.jar" ] || [ ! -f "api-gateway/target/api-gateway-1.0.0.jar" ]; then
  echo "Compiling microservices with Maven..."
  mvn clean package -DskipTests
fi

JVM_OPTS="-Xms128m -Xmx256m -XX:+TieredCompilation"

# 5. Start Eureka Server
echo "Starting Eureka Server (Port 9761)..."
java $JVM_OPTS -jar eureka-server/target/eureka-server-1.0.0.jar > logs-eureka.log 2>&1 &
EUREKA_PID=$!
echo $EUREKA_PID > .eureka.pid
sleep 4

# 6. Start Wallet Service
echo "Starting Wallet Service (Port 9082)..."
java $JVM_OPTS -jar wallet-service/target/wallet-service-1.0.0.jar > logs-wallet.log 2>&1 &
WALLET_PID=$!
echo $WALLET_PID > .wallet.pid
sleep 2

# 7. Start User Service
echo "Starting User Service (Port 9081)..."
java $JVM_OPTS -jar user-service/target/user-service-1.0.0.jar > logs-user.log 2>&1 &
USER_PID=$!
echo $USER_PID > .user.pid
sleep 2

# 8. Start Transaction Service
echo "Starting Transaction Service (Port 9083)..."
java $JVM_OPTS -jar transaction-service/target/transaction-service-1.0.0.jar > logs-transaction.log 2>&1 &
TX_PID=$!
echo $TX_PID > .transaction.pid
sleep 2

# 9. Start API Gateway
echo "Starting API Gateway (Port 9080)..."
java $JVM_OPTS -jar api-gateway/target/api-gateway-1.0.0.jar > logs-gateway.log 2>&1 &
GATEWAY_PID=$!
echo $GATEWAY_PID > .gateway.pid
sleep 2

# 10. Start Frontend
echo "Starting React Frontend (Port 9000)..."
cd frontend
npm run dev -- --host --port 9000 > ../logs-frontend.log 2>&1 &
FRONTEND_PID=$!
echo $FRONTEND_PID > ../.frontend.pid
cd ..

echo "======================================================="
echo "PayVault Financial is fully online (9000-Series Ports)!"
echo "- Frontend:            http://localhost:9000"
echo "- API Gateway:         http://localhost:9080"
echo "- Eureka Server:       http://localhost:9761"
echo "- User Service:        http://localhost:9081 (Swagger: :9081/swagger-ui/index.html)"
echo "- Wallet Service:      http://localhost:9082 (Swagger: :9082/swagger-ui/index.html)"
echo "- Transaction Service: http://localhost:9083 (Swagger: :9083/swagger-ui/index.html)"
echo "- PostgreSQL:          localhost:5433"
echo "======================================================="
