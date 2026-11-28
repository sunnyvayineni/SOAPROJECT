# PayVault Financial: Fault-Tolerant Digital Wallet & Real-Time Financial Ledger System

## Business Context (PS020)
PayVault Financial is a fault-tolerant digital wallet and real-time financial ledger system ecosystem. It guarantees:
- **Absolute Transaction Security**: JWT authentication (HMAC SHA-256) & BCrypt password protection.
- **Strict Balance Consistency**: Pessimistic write locking on database balances to prevent overdrafts, race conditions, and double-spending.
- **Instant Account Debits/Credits**: Real-time peer-to-peer (P2P) fund transfers orchestrated across microservices.
- **Fault-Tolerant Financial Ledger**: Chained **SHA-256 cryptographic checksum hashes** recording every debit and credit immutably.
- **Microservices Architecture (9000-Series Ports)**: Eureka Service Discovery (:9761), Spring Cloud Gateway (:9080) with load balancing (`lb://...`), User Service (:9081), Wallet Service (:9082), and Transaction Service (:9083).
- **PostgreSQL Database**: Dedicated databases per domain (`payvault_user_db`, `payvault_wallet_db`, `payvault_transaction_db`).
- **React Frontend**: Modern responsive UI with mobile drawer menu, zero gradients, flat crisp borders, live JWT token inspector, and real-time bank rails simulation on port :9000.

---

## Architecture Diagram

```
                 [ React Client (Vite : 9000) ]
                               │
                               ▼
            [ API Gateway (Spring Cloud Gateway : 9080) ]
                               │
           ┌───────────────────┼───────────────────┐
           ▼                   ▼                   ▼
    [ User Service ]    [ Wallet Service ]   [ Transaction Service ]
      (Port 9081)         (Port 9082)          (Port 9083)
           │                   │                   │
           └───────────────────┼───────────────────┘
                               ▼
                  [ Eureka Server (Port 9761) ]
```

---

## Microservices Breakdown (9000-Series Ports)

| Service | Port | Database | Primary Responsibilities | Swagger UI |
|---|---|---|---|---|
| **Eureka Server** | `9761` | None | Service discovery & registry | None |
| **API Gateway** | `9080` | None | Dynamic routing, load balancing (`lb://`), CORS | Root `:9080/` |
| **User Service** | `9081` | `payvault_user_db` | User registration, JWT auth, 2FA, Biometrics, Bank Linking | `:9081/swagger-ui/index.html` |
| **Wallet Service** | `9082` | `payvault_wallet_db` | Balances, pessimistic locking, bank deposit/payout, SHA-256 ledger | `:9082/swagger-ui/index.html` |
| **Transaction Service** | `9083` | `payvault_transaction_db` | P2P transfer orchestration, idempotency key enforcement | `:9083/swagger-ui/index.html` |
| **Frontend** | `9000` | None (Calls Gateway) | React (Vite), Mobile Responsive UI | [http://localhost:9000](http://localhost:9000) |

---

## Getting Started

### 1. Prerequisites
- Java 17+
- Maven 3.8+
- Node.js 18+ & npm
- Docker (for PostgreSQL container)

### 2. Start PostgreSQL
```bash
docker compose up -d postgres
```
The database listens on port `5433` with 3 microservice databases: `payvault_user_db`, `payvault_wallet_db`, and `payvault_transaction_db`.

### 3. Build and Launch All Services
```bash
./start-all.sh
```

To stop all background processes:
```bash
./stop-all.sh
```

---

## Live Endpoints

- **React Web Application**: [http://localhost:9000/](http://localhost:9000/)
- **Eureka Dashboard**: [http://localhost:9761/](http://localhost:9761/)
- **API Gateway**: [http://localhost:9080/](http://localhost:9080/)
  - User API: `http://localhost:9080/api/users/**`
  - Wallet API: `http://localhost:9080/api/wallets/**`
  - Ledger API: `http://localhost:9080/api/ledger/**`
  - Transaction API: `http://localhost:9080/api/transactions/**`
