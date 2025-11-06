-- ===================================================================
-- Trantech Bill Adv Send API - Default Data Insertion
-- Version: 3.0.1
-- Date: November 6, 2025
-- Purpose: Insert default system data and sample users
-- ===================================================================

-- ===================================================================
-- API INTERNAL DATABASE - DEFAULT DATA
-- ===================================================================

USE `api_bill_adv_send_prod`;

-- Insert default admin user
-- Password: Admin@2025 (bcrypt hashed)
INSERT INTO `users_roles` (
  `username`, 
  `password`, 
  `email`, 
  `role`, 
  `active`
) VALUES 
(
  'admin', 
  '$2a$10$rOy8S8XJNkM8.QNsVmRKEuY2kRdGAhZUJnYy.kGmP8EzXp6BgRnKu', 
  'admin@trantech.co.th', 
  'admin', 
  1
),
(
  'operator1', 
  '$2a$10$YhR9M7qL5kS4.PNtVnRJDuZ3lQeEBiZVKoYz.lHnQ9FaZq7CgSnMv', 
  'operator1@trantech.co.th', 
  'operator', 
  1
),
(
  'viewer1', 
  '$2a$10$XiQ8N6pK4jR3.ONsUnQICuW2kPdDBhYUJmXy.kGmO8DyYp5BfQnLt', 
  'viewer1@trantech.co.th', 
  'viewer', 
  1
)
ON DUPLICATE KEY UPDATE
  `email` = VALUES(`email`),
  `role` = VALUES(`role`),
  `active` = VALUES(`active`),
  `updated_at` = CURRENT_TIMESTAMP;

-- Insert system health check initial record
INSERT INTO `system_health_check_log` (
  `api_status`,
  `database_status`, 
  `stored_procedures_status`,
  `response_time_ms`,
  `details`
) VALUES (
  'healthy',
  'healthy',
  'healthy',
  150,
  JSON_OBJECT(
    'initialization', true,
    'database_version', @@version,
    'timezone', @@time_zone,
    'charset', 'utf8mb4'
  )
);

-- ===================================================================
-- BUSINESS DATABASE - SAMPLE DATA
-- ===================================================================

USE `trantech_advice`;

-- Insert sample bill_adv_send records for testing
INSERT INTO `bill_adv_send` (
  `dpe_bill_no`,
  `box_sn`,
  `status`,
  `receive_code`,
  `res`,
  `insert_date`,
  `void`,
  `remark`,
  `boxprice`,
  `boxfee`,
  `group_dtl_id`,
  `unique_dpe_box`,
  `receive_adv`,
  `group_type`
) VALUES 
-- Sample bill ADV20251106001
(
  'ADV20251106001',
  'BX001001',
  'PENDING',
  NULL,
  NULL,
  NOW(),
  'N',
  'Initial sample record for testing',
  150.00,
  25.00,
  '001',
  'ADV20251106001_BX001001',
  'N',
  'STANDARD'
),
(
  'ADV20251106001',
  'BX001002', 
  'RECEIVED',
  'RC20251106001',
  'Successfully received',
  NOW(),
  'N',
  'Sample received record',
  175.00,
  25.00,
  '001',
  'ADV20251106001_BX001002',
  'Y',
  'STANDARD'
),
(
  'ADV20251106001',
  'BX001003',
  'COMPLETED', 
  'RC20251106002',
  'Processing completed successfully',
  NOW(),
  'N',
  'Sample completed record',
  200.00,
  30.00,
  '001',
  'ADV20251106001_BX001003',
  'Y',
  'PREMIUM'
),

-- Sample bill ADV20251106002
(
  'ADV20251106002',
  'BX002001',
  'PENDING',
  NULL,
  NULL,
  NOW(),
  'N',
  'Second sample bill - pending',
  125.00,
  20.00,
  '002',
  'ADV20251106002_BX002001',
  'N',
  'ECONOMY'
),
(
  'ADV20251106002',
  'BX002002',
  'RECEIVED',
  'RC20251106003',
  'Received and processing',
  NOW(),
  'N',
  'Second sample bill - received',
  150.00,
  25.00,
  '002', 
  'ADV20251106002_BX002002',
  'Y',
  'STANDARD'
),

-- Sample for cancellation testing
(
  'ADV20251106999',
  'BX999001',
  'PENDING',
  'RC20251106999',
  'Test record for cancellation',
  NOW(),
  'N',
  'This record will be used for cancel testing',
  100.00,
  15.00,
  '999',
  'ADV20251106999_BX999001',
  'N',
  'TEST'
)

ON DUPLICATE KEY UPDATE
  `status` = VALUES(`status`),
  `receive_code` = VALUES(`receive_code`),
  `res` = VALUES(`res`),
  `timestamp` = CURRENT_TIMESTAMP,
  `remark` = VALUES(`remark`);

-- Insert initial performance metrics
INSERT INTO `system_performance_metrics` (
  `endpoint`,
  `request_count`,
  `avg_response_time_ms`,
  `max_response_time_ms`,
  `min_response_time_ms`,
  `error_count`,
  `success_rate_percent`
) VALUES
('/api/bill-adv-send', 0, 0.00, 0, 0, 0, 100.00),
('/api/auth/login', 0, 0.00, 0, 0, 0, 100.00),
('/health', 0, 0.00, 0, 0, 0, 100.00)
ON DUPLICATE KEY UPDATE
  `request_count` = VALUES(`request_count`);

-- ===================================================================
-- VERIFY DEFAULT DATA
-- ===================================================================

-- Check API users
SELECT 'API Users Created:' AS section;
SELECT 
  id,
  username,
  email,
  role,
  active,
  created_at
FROM api_bill_adv_send_prod.users_roles
ORDER BY role, username;

-- Check sample bill records
SELECT 'Sample Bill Records Created:' AS section;
SELECT 
  id,
  dpe_bill_no,
  box_sn,
  status,
  receive_code,
  void,
  boxprice,
  group_type,
  insert_date
FROM bill_adv_send
ORDER BY dpe_bill_no, box_sn;

-- Check bill summary statistics
SELECT 'Bill Summary Statistics:' AS section;
SELECT 
  dpe_bill_no,
  COUNT(*) as total_boxes,
  COUNT(CASE WHEN void = 'N' THEN 1 END) as active_boxes,
  COUNT(CASE WHEN status = 'PENDING' AND void = 'N' THEN 1 END) as pending_boxes,
  COUNT(CASE WHEN status = 'RECEIVED' AND void = 'N' THEN 1 END) as received_boxes,
  COUNT(CASE WHEN status = 'COMPLETED' AND void = 'N' THEN 1 END) as completed_boxes,
  SUM(COALESCE(boxprice, 0)) as total_price,
  AVG(COALESCE(boxprice, 0)) as avg_price
FROM bill_adv_send
GROUP BY dpe_bill_no
ORDER BY dpe_bill_no;

-- Check system health status
SELECT 'Initial System Health:' AS section;
SELECT 
  api_status,
  database_status,
  stored_procedures_status,
  response_time_ms,
  check_timestamp
FROM api_bill_adv_send_prod.system_health_check_log
ORDER BY check_timestamp DESC
LIMIT 1;

-- Verify stored procedures are working
SELECT 'Testing Stored Procedures:' AS section;

-- Test get_bill_summary_stats procedure
CALL get_bill_summary_stats('ADV20251106001');

-- ===================================================================
-- ADDITIONAL CONFIGURATION DATA
-- ===================================================================

-- Insert application configuration (if needed)
-- This could be extended based on application requirements

/*
-- Example: Application settings table (uncomment if needed)
CREATE TABLE IF NOT EXISTS `application_settings` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `setting_key` VARCHAR(100) NOT NULL UNIQUE,
  `setting_value` TEXT NOT NULL,
  `setting_type` ENUM('string','number','boolean','json') DEFAULT 'string',
  `description` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `application_settings` (setting_key, setting_value, setting_type, description) VALUES
('max_records_per_page', '100', 'number', 'Maximum records returned per API page'),
('default_page_size', '20', 'number', 'Default page size for paginated responses'),
('api_rate_limit_per_minute', '100', 'number', 'API rate limit per minute per user'),
('enable_audit_logging', 'true', 'boolean', 'Enable detailed audit logging'),
('notification_settings', '{"line_enabled":false,"slack_enabled":false}', 'json', 'Notification service configuration'),
('maintenance_mode', 'false', 'boolean', 'System maintenance mode flag'),
('supported_api_versions', '["3.0","3.1"]', 'json', 'List of supported API versions');
*/

SELECT 'Default data insertion completed successfully' AS Status;