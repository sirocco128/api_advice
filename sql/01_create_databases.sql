-- ===================================================================
-- Trantech Bill Adv Send API - Database Initialization Script
-- Version: 3.0.1
-- Date: November 6, 2025
-- Purpose: Create databases for API system
-- ===================================================================

-- Create API Internal Database
CREATE DATABASE IF NOT EXISTS `api_bill_adv_send_prod` 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_unicode_ci;

-- Create Business Database (if not exists)
CREATE DATABASE IF NOT EXISTS `trantech_advice` 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_unicode_ci;

-- Grant permissions for API user
CREATE USER IF NOT EXISTS 'trantech_api'@'%' IDENTIFIED BY 'Trantech@API2025';
GRANT ALL PRIVILEGES ON `api_bill_adv_send_prod`.* TO 'trantech_api'@'%';
GRANT ALL PRIVILEGES ON `trantech_advice`.* TO 'trantech_api'@'%';
FLUSH PRIVILEGES;

-- Show created databases
SHOW DATABASES LIKE '%trantech%';
SHOW DATABASES LIKE '%bill_adv%';

SELECT 'Database initialization completed successfully' AS Status;