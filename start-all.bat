@echo off
echo =======================================================
echo Starting PayVault Financial Ecosystem on Windows
echo =======================================================

REM 1. Check Docker PostgreSQL
echo Starting PostgreSQL Container...
docker compose up -d postgres

REM 2. Compile projects if jars don't exist
if not exist "eureka-server\target\eureka-server-1.0.0.jar" (
    echo Compiling Maven Projects...
    call mvn clean package -DskipTests
)

REM 3. Start Eureka Server (Port 9761)
echo Starting Eureka Server (Port 9761)...
start "Eureka-Server" cmd /c "java -jar eureka-server\target\eureka-server-1.0.0.jar"
timeout /t 6 /nobreak >nul

REM 4. Start Wallet Service (Port 9082)
echo Starting Wallet Service (Port 9082)...
start "Wallet-Service" cmd /c "java -jar wallet-service\target\wallet-service-1.0.0.jar"
timeout /t 3 /nobreak >nul

REM 5. Start User Service (Port 9081)
echo Starting User Service (Port 9081)...
start "User-Service" cmd /c "java -jar user-service\target\user-service-1.0.0.jar"
timeout /t 3 /nobreak >nul

REM 6. Start Transaction Service (Port 9083)
echo Starting Transaction Service (Port 9083)...
start "Transaction-Service" cmd /c "java -jar transaction-service\target\transaction-service-1.0.0.jar"
timeout /t 3 /nobreak >nul

REM 7. Start API Gateway (Port 9080)
echo Starting API Gateway (Port 9080)...
start "API-Gateway" cmd /c "java -jar api-gateway\target\api-gateway-1.0.0.jar"
timeout /t 3 /nobreak >nul

REM 8. Start Frontend (Port 9000)
echo Starting React Frontend (Port 9000)...
start "React-Frontend" cmd /c "cd frontend && npm install && npm run dev -- --host --port 9000"

echo =======================================================
echo All services launched!
echo - Frontend:    http://localhost:9000
echo - API Gateway: http://localhost:9080
echo - Eureka:      http://localhost:9761
echo =======================================================
