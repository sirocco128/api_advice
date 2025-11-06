-- ===================================================================
-- Trantech Bill Adv Send API - Index Optimization Script
-- Version: 3.0.1
-- Date: November 6, 2025
-- Purpose: Create optimized indexes for performance
-- ===================================================================

USE `trantech_advice`;

-- ===================================================================
-- PERFORMANCE ANALYSIS AND INDEX OPTIMIZATION
-- ===================================================================

-- Drop existing indexes if they exist (for rebuilding with better design)
-- Note: MySQL will automatically drop and recreate if index definition changes

-- ===================================================================
-- MAIN TABLE INDEXES (bill_adv_send)
-- ===================================================================

-- Primary lookup indexes (already created in table definition, but ensuring optimal)
ALTER TABLE `bill_adv_send` 
ADD INDEX IF NOT EXISTS `idx_primary_lookup` (`id`, `void`),
ADD INDEX IF NOT EXISTS `idx_bill_lookup` (`dpe_bill_no`, `void`, `insert_date` DESC),
ADD INDEX IF NOT EXISTS `idx_box_lookup` (`box_sn`, `void`, `insert_date` DESC);

-- Composite indexes for API requirements
ALTER TABLE `bill_adv_send` 
ADD INDEX IF NOT EXISTS `idx_api_req2_update` (`dpe_bill_no`, `void`, `timestamp`),
ADD INDEX IF NOT EXISTS `idx_api_req3_cancel_rc` (`receive_code`, `box_sn`, `void`, `insert_date`),
ADD INDEX IF NOT EXISTS `idx_api_req3_cancel_bill` (`dpe_bill_no`, `box_sn`, `void`, `insert_date`),
ADD INDEX IF NOT EXISTS `idx_api_req4_billno` (`dpe_bill_no`, `status`, `void`);

-- Status and filtering indexes
ALTER TABLE `bill_adv_send` 
ADD INDEX IF NOT EXISTS `idx_status_filter` (`status`, `void`, `insert_date` DESC),
ADD INDEX IF NOT EXISTS `idx_date_filter` (`insert_date`, `void`, `status`),
ADD INDEX IF NOT EXISTS `idx_receive_filter` (`receive_adv`, `void`, `datetime_receive_adv`);

-- Business logic indexes
ALTER TABLE `bill_adv_send` 
ADD INDEX IF NOT EXISTS `idx_group_analysis` (`group_type`, `group_dtl_id`, `void`),
ADD INDEX IF NOT EXISTS `idx_price_analysis` (`boxprice`, `boxfee`, `void`),
ADD INDEX IF NOT EXISTS `idx_tmg_operations` (`tmg_void`, `remark_tmg`, `void`);

-- Covering indexes for common SELECT queries
ALTER TABLE `bill_adv_send` 
ADD INDEX IF NOT EXISTS `idx_cover_api_list` (`void`, `insert_date` DESC, `id`, `dpe_bill_no`, `box_sn`, `status`),
ADD INDEX IF NOT EXISTS `idx_cover_bill_summary` (`dpe_bill_no`, `void`, `status`, `box_sn`, `insert_date`);

-- ===================================================================
-- AUDIT TABLE INDEXES (bill_cancellation_audit)
-- ===================================================================

ALTER TABLE `bill_cancellation_audit` 
ADD INDEX IF NOT EXISTS `idx_audit_search` (`dpe_bill_no`, `box_sn`, `cancelled_at` DESC),
ADD INDEX IF NOT EXISTS `idx_audit_user` (`cancelled_by`, `cancelled_at` DESC),
ADD INDEX IF NOT EXISTS `idx_audit_date_range` (`cancelled_at`, `bill_adv_send_id`),
ADD INDEX IF NOT EXISTS `idx_audit_rollback` (`rollback_performed`, `cancelled_at` DESC);

-- ===================================================================
-- LOGGING TABLE INDEXES (API Internal Database)
-- ===================================================================

USE `api_bill_adv_send_prod`;

-- API Request Log Indexes
ALTER TABLE `api_request_log` 
ADD INDEX IF NOT EXISTS `idx_log_performance` (`endpoint`, `response_time_ms`, `created_at` DESC),
ADD INDEX IF NOT EXISTS `idx_log_errors` (`response_status`, `created_at` DESC),
ADD INDEX IF NOT EXISTS `idx_log_user_activity` (`user_id`, `created_at` DESC),
ADD INDEX IF NOT EXISTS `idx_log_cleanup` (`created_at`, `id`);

-- Error Log Indexes
ALTER TABLE `error_log` 
ADD INDEX IF NOT EXISTS `idx_error_analysis` (`error_type`, `severity`, `created_at` DESC),
ADD INDEX IF NOT EXISTS `idx_error_unresolved` (`resolved`, `severity`, `created_at` DESC),
ADD INDEX IF NOT EXISTS `idx_error_endpoint` (`endpoint`, `error_type`, `created_at` DESC);

-- User Authentication Indexes
ALTER TABLE `users_roles` 
ADD INDEX IF NOT EXISTS `idx_user_security` (`username`, `active`, `locked_until`),
ADD INDEX IF NOT EXISTS `idx_user_activity` (`last_login`, `role`, `active`);

-- ===================================================================
-- SPECIALIZED INDEXES FOR MONITORING
-- ===================================================================

USE `trantech_advice`;

-- Procedure Execution Log Indexes
ALTER TABLE `procedure_execution_log` 
ADD INDEX IF NOT EXISTS `idx_proc_performance` (`procedure_name`, `execution_time_ms`, `executed_at` DESC),
ADD INDEX IF NOT EXISTS `idx_proc_failures` (`execution_status`, `procedure_name`, `executed_at` DESC);

-- Data Change History Indexes
ALTER TABLE `data_change_history` 
ADD INDEX IF NOT EXISTS `idx_history_record` (`table_name`, `record_id`, `changed_at` DESC),
ADD INDEX IF NOT EXISTS `idx_history_user` (`changed_by`, `action_type`, `changed_at` DESC);

-- Performance Metrics Indexes
ALTER TABLE `system_performance_metrics` 
ADD INDEX IF NOT EXISTS `idx_metrics_endpoint` (`endpoint`, `metric_timestamp` DESC),
ADD INDEX IF NOT EXISTS `idx_metrics_performance` (`avg_response_time_ms`, `metric_timestamp` DESC);

-- ===================================================================
-- FULL-TEXT SEARCH INDEXES (for advanced searching)
-- ===================================================================

USE `trantech_advice`;

-- Add full-text indexes for remark fields
ALTER TABLE `bill_adv_send` 
ADD FULLTEXT INDEX `ft_remark` (`remark`),
ADD FULLTEXT INDEX `ft_remark_tmg` (`remark_tmg`),
ADD FULLTEXT INDEX `ft_res` (`res`);

-- Add full-text index for audit reasons
ALTER TABLE `bill_cancellation_audit` 
ADD FULLTEXT INDEX `ft_cancel_reason` (`cancel_reason`);

-- ===================================================================
-- INDEX ANALYSIS AND STATISTICS
-- ===================================================================

-- Update table statistics for optimizer
ANALYZE TABLE `bill_adv_send`;
ANALYZE TABLE `bill_cancellation_audit`;
ANALYZE TABLE `procedure_execution_log`;

USE `api_bill_adv_send_prod`;
ANALYZE TABLE `users_roles`;
ANALYZE TABLE `api_request_log`;
ANALYZE TABLE `error_log`;

-- ===================================================================
-- INDEX USAGE MONITORING QUERIES
-- ===================================================================

-- Query to check index usage (run periodically to optimize)
SELECT 
  TABLE_SCHEMA,
  TABLE_NAME,
  INDEX_NAME,
  SEQ_IN_INDEX,
  COLUMN_NAME,
  COLLATION,
  CARDINALITY,
  NULLABLE
FROM information_schema.STATISTICS 
WHERE TABLE_SCHEMA IN ('trantech_advice', 'api_bill_adv_send_prod')
ORDER BY TABLE_SCHEMA, TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

-- Check index cardinality
SELECT 
  TABLE_SCHEMA,
  TABLE_NAME,
  INDEX_NAME,
  COUNT(*) AS index_columns,
  MAX(CARDINALITY) AS max_cardinality
FROM information_schema.STATISTICS 
WHERE TABLE_SCHEMA IN ('trantech_advice', 'api_bill_adv_send_prod')
  AND INDEX_NAME != 'PRIMARY'
GROUP BY TABLE_SCHEMA, TABLE_NAME, INDEX_NAME
ORDER BY max_cardinality DESC;

SELECT 'Index creation and optimization completed successfully' AS Status;

-- ===================================================================
-- PERFORMANCE TUNING RECOMMENDATIONS
-- ===================================================================

-- These queries can be used to monitor and tune performance:

/*
-- 1. Find unused indexes (run after production use):
SELECT 
  s.TABLE_SCHEMA,
  s.TABLE_NAME,
  s.INDEX_NAME,
  s.CARDINALITY
FROM information_schema.STATISTICS s
LEFT JOIN performance_schema.table_io_waits_summary_by_index_usage p 
  ON s.TABLE_SCHEMA = p.OBJECT_SCHEMA 
  AND s.TABLE_NAME = p.OBJECT_NAME 
  AND s.INDEX_NAME = p.INDEX_NAME
WHERE s.TABLE_SCHEMA IN ('trantech_advice', 'api_bill_adv_send_prod')
  AND p.INDEX_NAME IS NULL
  AND s.INDEX_NAME != 'PRIMARY';

-- 2. Find slow queries using indexes:
SELECT 
  OBJECT_SCHEMA,
  OBJECT_NAME,
  INDEX_NAME,
  COUNT_READ,
  SUM_TIMER_READ,
  AVG_TIMER_READ
FROM performance_schema.table_io_waits_summary_by_index_usage 
WHERE OBJECT_SCHEMA IN ('trantech_advice', 'api_bill_adv_send_prod')
ORDER BY AVG_TIMER_READ DESC;

-- 3. Monitor index effectiveness:
SELECT 
  TABLE_SCHEMA,
  TABLE_NAME,
  ROUND(((DATA_LENGTH + INDEX_LENGTH) / 1024 / 1024), 2) AS 'Total_MB',
  ROUND((INDEX_LENGTH / 1024 / 1024), 2) AS 'Index_MB',
  ROUND((INDEX_LENGTH / (DATA_LENGTH + INDEX_LENGTH)) * 100, 2) AS 'Index_Percentage'
FROM information_schema.TABLES 
WHERE TABLE_SCHEMA IN ('trantech_advice', 'api_bill_adv_send_prod')
  AND ENGINE = 'InnoDB'
ORDER BY (DATA_LENGTH + INDEX_LENGTH) DESC;
*/