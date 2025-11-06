-- ===================================================================
-- Trantech Bill Adv Send API - Table Creation Script
-- Version: 3.0.1
-- Date: November 6, 2025
-- Purpose: Create all required tables with proper structure
-- ===================================================================

-- Use API Internal Database for authentication and logging
USE `api_bill_adv_send_prod`;

-- ===================================================================
-- API INTERNAL TABLES
-- ===================================================================

-- Users and Roles Table
CREATE TABLE IF NOT EXISTS `users_roles` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `username` VARCHAR(50) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL COMMENT 'bcrypt hashed password',
  `email` VARCHAR(100) DEFAULT NULL,
  `role` ENUM('admin','operator','viewer') DEFAULT 'viewer',
  `active` TINYINT(1) DEFAULT 1,
  `last_login` TIMESTAMP NULL DEFAULT NULL,
  `failed_login_attempts` INT DEFAULT 0,
  `locked_until` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  INDEX `idx_username` (`username`),
  INDEX `idx_role` (`role`),
  INDEX `idx_active` (`active`),
  INDEX `idx_last_login` (`last_login`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci 
  COMMENT='User authentication and authorization';

-- API Request Log Table
CREATE TABLE IF NOT EXISTS `api_request_log` (
  `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
  `request_id` VARCHAR(36) NOT NULL COMMENT 'UUID for tracking',
  `user_id` INT DEFAULT NULL,
  `username` VARCHAR(50) DEFAULT NULL,
  `method` VARCHAR(10) NOT NULL,
  `endpoint` VARCHAR(255) NOT NULL,
  `query_params` TEXT DEFAULT NULL,
  `request_body` TEXT DEFAULT NULL,
  `response_status` INT DEFAULT NULL,
  `response_time_ms` INT DEFAULT NULL,
  `ip_address` VARCHAR(45) DEFAULT NULL,
  `user_agent` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  
  INDEX `idx_request_id` (`request_id`),
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_endpoint` (`endpoint`),
  INDEX `idx_status` (`response_status`),
  INDEX `idx_created_at` (`created_at`),
  INDEX `idx_performance` (`endpoint`, `response_time_ms`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci 
  COMMENT='API request logging for monitoring and debugging';

-- Error Log Table
CREATE TABLE IF NOT EXISTS `error_log` (
  `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
  `error_id` VARCHAR(36) NOT NULL COMMENT 'UUID for error tracking',
  `request_id` VARCHAR(36) DEFAULT NULL,
  `error_type` VARCHAR(100) NOT NULL,
  `error_message` TEXT NOT NULL,
  `stack_trace` LONGTEXT DEFAULT NULL,
  `endpoint` VARCHAR(255) DEFAULT NULL,
  `user_id` INT DEFAULT NULL,
  `severity` ENUM('low','medium','high','critical') DEFAULT 'medium',
  `resolved` TINYINT(1) DEFAULT 0,
  `resolved_at` TIMESTAMP NULL DEFAULT NULL,
  `resolved_by` VARCHAR(50) DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  
  INDEX `idx_error_id` (`error_id`),
  INDEX `idx_request_id` (`request_id`),
  INDEX `idx_error_type` (`error_type`),
  INDEX `idx_severity` (`severity`),
  INDEX `idx_resolved` (`resolved`),
  INDEX `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci 
  COMMENT='Application error logging';

-- System Health Check Log
CREATE TABLE IF NOT EXISTS `system_health_check_log` (
  `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
  `check_timestamp` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `api_status` ENUM('healthy','unhealthy','degraded') NOT NULL,
  `database_status` ENUM('healthy','unhealthy','slow') NOT NULL,
  `stored_procedures_status` ENUM('healthy','unhealthy','missing') NOT NULL,
  `response_time_ms` INT DEFAULT NULL,
  `memory_usage_mb` INT DEFAULT NULL,
  `cpu_usage_percent` DECIMAL(5,2) DEFAULT NULL,
  `active_connections` INT DEFAULT NULL,
  `details` JSON DEFAULT NULL,
  
  INDEX `idx_check_timestamp` (`check_timestamp`),
  INDEX `idx_api_status` (`api_status`),
  INDEX `idx_database_status` (`database_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci 
  COMMENT='System health monitoring';

-- ===================================================================
-- BUSINESS DATABASE TABLES
-- ===================================================================

-- Switch to Business Database
USE `trantech_advice`;

-- Main Business Table: bill_adv_send
CREATE TABLE IF NOT EXISTS `bill_adv_send` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `dpe_bill_no` VARCHAR(20) NOT NULL COMMENT 'Bill number from DPE system',
  `box_sn` VARCHAR(20) NOT NULL COMMENT 'Box serial number',
  `status` VARCHAR(20) DEFAULT NULL COMMENT 'PENDING, RECEIVED, COMPLETED',
  `receive_code` VARCHAR(255) DEFAULT NULL COMMENT 'Receipt confirmation code',
  `res` TEXT DEFAULT NULL COMMENT 'Response message from processing',
  `insert_date` DATETIME NOT NULL COMMENT 'Record creation timestamp',
  `timestamp` TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT 'Last modification timestamp',
  `void` ENUM('Y','N') DEFAULT 'N' COMMENT 'Soft delete flag',
  `remark` VARCHAR(255) DEFAULT NULL COMMENT 'General remarks',
  `boxprice` DECIMAL(10,2) DEFAULT NULL COMMENT 'Box price in THB',
  `boxfee` DECIMAL(10,2) DEFAULT NULL COMMENT 'Box processing fee in THB',
  `group_dtl_id` VARCHAR(3) DEFAULT NULL COMMENT 'Group detail identifier',
  `remark_tmg` VARCHAR(255) DEFAULT NULL COMMENT 'TMG system remarks',
  `unique_dpe_box` VARCHAR(70) DEFAULT NULL COMMENT 'Unique DPE box identifier',
  `tmg_void` ENUM('Y','N') DEFAULT 'N' COMMENT 'TMG system void flag',
  `check_count_dpe` VARCHAR(10) DEFAULT NULL COMMENT 'DPE check counter',
  `receive_adv` ENUM('Y','N') DEFAULT 'N' COMMENT 'Advance receive flag',
  `datetime_receive_adv` DATETIME DEFAULT NULL COMMENT 'Advance receive timestamp',
  `group_type` VARCHAR(255) DEFAULT NULL COMMENT 'Group classification',
  `type_of_yellow` VARCHAR(255) DEFAULT NULL COMMENT 'Yellow classification type',
  `receive_id` INT DEFAULT NULL COMMENT 'Related receive record ID',
  
  -- Composite Primary Key for business logic
  PRIMARY KEY (`id`, `dpe_bill_no`, `box_sn`),
  
  -- Unique constraint for business rules
  UNIQUE KEY `uk_dpe_bill_box` (`dpe_bill_no`, `box_sn`),
  
  -- Performance indexes for common queries
  KEY `idx_receive_code` (`receive_code`),
  KEY `idx_unique_dpe_box` (`unique_dpe_box`),
  KEY `idx_void` (`void`),
  KEY `idx_insert_date` (`insert_date`),
  KEY `idx_dpe_bill_no` (`dpe_bill_no`),
  KEY `idx_box_sn` (`box_sn`),
  KEY `idx_status` (`status`),
  
  -- Composite indexes for complex queries
  KEY `idx_cancel_lookup` (`receive_code`, `box_sn`, `void`),
  KEY `idx_cancel_lookup_billno` (`dpe_bill_no`, `box_sn`, `void`),
  KEY `idx_update_billno` (`dpe_bill_no`, `void`),
  KEY `idx_get_billno_date` (`dpe_bill_no`, `insert_date` DESC),
  KEY `idx_status_void` (`status`, `void`),
  KEY `idx_date_range` (`insert_date`, `void`)
  
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci 
  COMMENT='Main bill and box receipt tracking table';

-- Bill Cancellation Audit Table
CREATE TABLE IF NOT EXISTS `bill_cancellation_audit` (
  `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
  `bill_adv_send_id` INT NOT NULL,
  `dpe_bill_no` VARCHAR(20) NOT NULL,
  `box_sn` VARCHAR(20) NOT NULL,
  `receive_code` VARCHAR(255) DEFAULT NULL,
  `previous_status` VARCHAR(20) DEFAULT NULL,
  `cancel_reason` TEXT NOT NULL,
  `cancelled_by` VARCHAR(50) NOT NULL,
  `cancelled_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `ip_address` VARCHAR(45) DEFAULT NULL,
  `user_agent` TEXT DEFAULT NULL,
  `stored_procedure_status` JSON DEFAULT NULL COMMENT 'Status of called stored procedures',
  `rollback_performed` BOOLEAN DEFAULT FALSE,
  `rollback_reason` TEXT DEFAULT NULL,
  
  INDEX `idx_bill_id` (`bill_adv_send_id`),
  INDEX `idx_dpe_bill_no` (`dpe_bill_no`),
  INDEX `idx_box_sn` (`box_sn`),
  INDEX `idx_cancelled_by` (`cancelled_by`),
  INDEX `idx_cancelled_at` (`cancelled_at`),
  INDEX `idx_rollback` (`rollback_performed`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci 
  COMMENT='Audit trail for bill cancellations';

-- Procedure Execution Log Table
CREATE TABLE IF NOT EXISTS `procedure_execution_log` (
  `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
  `procedure_name` VARCHAR(100) NOT NULL,
  `bill_adv_send_id` INT DEFAULT NULL,
  `dpe_bill_no` VARCHAR(20) DEFAULT NULL,
  `box_sn` VARCHAR(20) DEFAULT NULL,
  `input_parameters` JSON DEFAULT NULL,
  `execution_status` ENUM('SUCCESS','FAILED','TIMEOUT') NOT NULL,
  `execution_time_ms` INT DEFAULT NULL,
  `error_message` TEXT DEFAULT NULL,
  `executed_by` VARCHAR(50) DEFAULT NULL,
  `executed_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  
  INDEX `idx_procedure_name` (`procedure_name`),
  INDEX `idx_bill_id` (`bill_adv_send_id`),
  INDEX `idx_execution_status` (`execution_status`),
  INDEX `idx_executed_at` (`executed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci 
  COMMENT='Log for stored procedure executions';

-- Data Change History Table
CREATE TABLE IF NOT EXISTS `data_change_history` (
  `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
  `table_name` VARCHAR(100) NOT NULL,
  `record_id` INT NOT NULL,
  `action_type` ENUM('INSERT','UPDATE','DELETE') NOT NULL,
  `old_values` JSON DEFAULT NULL,
  `new_values` JSON DEFAULT NULL,
  `changed_fields` JSON DEFAULT NULL,
  `changed_by` VARCHAR(50) NOT NULL,
  `changed_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `ip_address` VARCHAR(45) DEFAULT NULL,
  
  INDEX `idx_table_record` (`table_name`, `record_id`),
  INDEX `idx_action_type` (`action_type`),
  INDEX `idx_changed_by` (`changed_by`),
  INDEX `idx_changed_at` (`changed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci 
  COMMENT='Historical tracking of data changes';

-- System Performance Metrics Table
CREATE TABLE IF NOT EXISTS `system_performance_metrics` (
  `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
  `metric_timestamp` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `endpoint` VARCHAR(255) DEFAULT NULL,
  `request_count` INT DEFAULT 0,
  `avg_response_time_ms` DECIMAL(10,2) DEFAULT NULL,
  `max_response_time_ms` INT DEFAULT NULL,
  `min_response_time_ms` INT DEFAULT NULL,
  `error_count` INT DEFAULT 0,
  `success_rate_percent` DECIMAL(5,2) DEFAULT NULL,
  
  INDEX `idx_metric_timestamp` (`metric_timestamp`),
  INDEX `idx_endpoint` (`endpoint`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci 
  COMMENT='Performance metrics for monitoring';

-- Show created tables
SELECT 'API Internal Tables:' AS Section;
SELECT TABLE_NAME, ENGINE, TABLE_COLLATION 
FROM information_schema.TABLES 
WHERE TABLE_SCHEMA = 'api_bill_adv_send_prod'
ORDER BY TABLE_NAME;

SELECT 'Business Tables:' AS Section;
SELECT TABLE_NAME, ENGINE, TABLE_COLLATION 
FROM information_schema.TABLES 
WHERE TABLE_SCHEMA = 'trantech_advice'
ORDER BY TABLE_NAME;

SELECT 'Table creation completed successfully' AS Status;