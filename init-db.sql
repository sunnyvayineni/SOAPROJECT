-- Initialize multiple databases for PayVault Microservices
CREATE DATABASE payvault_user_db;
CREATE DATABASE payvault_wallet_db;
CREATE DATABASE payvault_transaction_db;

GRANT ALL PRIVILEGES ON DATABASE payvault_user_db TO postgres;
GRANT ALL PRIVILEGES ON DATABASE payvault_wallet_db TO postgres;
GRANT ALL PRIVILEGES ON DATABASE payvault_transaction_db TO postgres;
