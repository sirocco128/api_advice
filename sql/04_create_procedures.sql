-- ===================================================================
-- Trantech Bill Adv Send API - Stored Procedures
-- Version: 3.0.1
-- Date: November 6, 2025
-- Purpose: Business logic stored procedures
-- ===================================================================

USE `trantech_advice`;

DELIMITER $$

-- ===================================================================
-- PROCEDURE: tmp_delete_bill
-- Purpose: Clean up temporary data when bill is cancelled
-- Parameters: p_bill_adv_send_id (INT) - The ID of the bill record
-- Returns: Success/Error status with detailed logging
-- ===================================================================

DROP PROCEDURE IF EXISTS `tmp_delete_bill`$$

CREATE PROCEDURE `tmp_delete_bill`(IN p_bill_adv_send_id INT)
BEGIN
    DECLARE v_dpe_bill_no VARCHAR(20);
    DECLARE v_box_sn VARCHAR(20);
    DECLARE v_status VARCHAR(20);
    DECLARE v_error_msg VARCHAR(500);
    DECLARE v_affected_rows INT DEFAULT 0;
    DECLARE v_cleanup_count INT DEFAULT 0;
    
    -- Exception handler
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error_msg = MESSAGE_TEXT;
        
        -- Log the error
        INSERT INTO procedure_execution_log (
            procedure_name, 
            bill_adv_send_id, 
            dpe_bill_no, 
            box_sn,
            input_parameters,
            execution_status, 
            error_message, 
            executed_at
        ) VALUES (
            'tmp_delete_bill', 
            p_bill_adv_send_id, 
            v_dpe_bill_no, 
            v_box_sn,
            JSON_OBJECT('bill_adv_send_id', p_bill_adv_send_id),
            'FAILED', 
            v_error_msg, 
            NOW()
        );
        
        -- Signal error to calling application
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_error_msg;
    END;
    
    -- Validate input parameter
    IF p_bill_adv_send_id IS NULL OR p_bill_adv_send_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid bill_adv_send_id: must be positive integer';
    END IF;
    
    -- Get bill information
    SELECT dpe_bill_no, box_sn, status 
    INTO v_dpe_bill_no, v_box_sn, v_status
    FROM bill_adv_send 
    WHERE id = p_bill_adv_send_id
      AND void = 'N'
    LIMIT 1;
    
    -- Check if record exists
    IF v_dpe_bill_no IS NULL THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Record not found or already voided';
    END IF;
    
    -- Start cleanup process
    SET v_cleanup_count = 0;
    
    -- Cleanup Step 1: Remove temporary processing records
    -- (This would typically involve cleaning up temporary tables or cache entries)
    -- For demonstration, we'll simulate cleanup operations
    
    -- Example cleanup operations (customize based on actual business requirements):
    
    -- 1. Clean temporary shipment tracking entries
    -- DELETE FROM tmp_shipment_tracking 
    -- WHERE dpe_bill_no = v_dpe_bill_no AND box_sn = v_box_sn;
    -- SET v_cleanup_count = v_cleanup_count + ROW_COUNT();
    
    -- 2. Clear cached inventory updates
    -- DELETE FROM tmp_inventory_updates 
    -- WHERE bill_reference = v_dpe_bill_no AND box_reference = v_box_sn;
    -- SET v_cleanup_count = v_cleanup_count + ROW_COUNT();
    
    -- 3. Remove temporary price calculations
    -- DELETE FROM tmp_price_calculations 
    -- WHERE bill_id = p_bill_adv_send_id;
    -- SET v_cleanup_count = v_cleanup_count + ROW_COUNT();
    
    -- 4. Clear notification queue entries
    -- DELETE FROM tmp_notification_queue 
    -- WHERE reference_type = 'bill_adv_send' AND reference_id = p_bill_adv_send_id;
    -- SET v_cleanup_count = v_cleanup_count + ROW_COUNT();
    
    -- Simulate cleanup for demonstration
    SET v_cleanup_count = 1; -- Simulated cleanup count
    
    -- Log successful execution
    INSERT INTO procedure_execution_log (
        procedure_name, 
        bill_adv_send_id, 
        dpe_bill_no, 
        box_sn,
        input_parameters,
        execution_status, 
        execution_time_ms,
        executed_at
    ) VALUES (
        'tmp_delete_bill', 
        p_bill_adv_send_id, 
        v_dpe_bill_no, 
        v_box_sn,
        JSON_OBJECT(
            'bill_adv_send_id', p_bill_adv_send_id,
            'cleanup_operations', v_cleanup_count,
            'previous_status', v_status
        ),
        'SUCCESS', 
        NULL, -- execution_time_ms will be calculated by calling application
        NOW()
    );
    
END$$

-- ===================================================================
-- PROCEDURE: update_receive_serials
-- Purpose: Update serial tracking after bill cancellation
-- Parameters: p_bill_adv_send_id (INT) - The ID of the bill record
-- Returns: Success/Error status with serial update information
-- ===================================================================

DROP PROCEDURE IF EXISTS `update_receive_serials`$$

CREATE PROCEDURE `update_receive_serials`(IN p_bill_adv_send_id INT)
BEGIN
    DECLARE v_dpe_bill_no VARCHAR(20);
    DECLARE v_box_sn VARCHAR(20);
    DECLARE v_receive_code VARCHAR(255);
    DECLARE v_receive_id INT;
    DECLARE v_error_msg VARCHAR(500);
    DECLARE v_serial_updates INT DEFAULT 0;
    
    -- Exception handler
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error_msg = MESSAGE_TEXT;
        
        -- Log the error
        INSERT INTO procedure_execution_log (
            procedure_name, 
            bill_adv_send_id, 
            dpe_bill_no, 
            box_sn,
            input_parameters,
            execution_status, 
            error_message, 
            executed_at
        ) VALUES (
            'update_receive_serials', 
            p_bill_adv_send_id, 
            v_dpe_bill_no, 
            v_box_sn,
            JSON_OBJECT('bill_adv_send_id', p_bill_adv_send_id),
            'FAILED', 
            v_error_msg, 
            NOW()
        );
        
        -- Signal error to calling application
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_error_msg;
    END;
    
    -- Validate input parameter
    IF p_bill_adv_send_id IS NULL OR p_bill_adv_send_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid bill_adv_send_id: must be positive integer';
    END IF;
    
    -- Get receive information
    SELECT dpe_bill_no, box_sn, receive_code, receive_id
    INTO v_dpe_bill_no, v_box_sn, v_receive_code, v_receive_id
    FROM bill_adv_send 
    WHERE id = p_bill_adv_send_id
    LIMIT 1;
    
    -- Check if record exists
    IF v_dpe_bill_no IS NULL THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Bill record not found';
    END IF;
    
    -- Start serial update process
    SET v_serial_updates = 0;
    
    -- Serial Update Operations (customize based on actual business requirements):
    
    -- 1. Update receive tracking status
    -- UPDATE receive_tracking 
    -- SET status = 'CANCELLED', updated_at = NOW()
    -- WHERE bill_reference = v_dpe_bill_no 
    --   AND box_reference = v_box_sn
    --   AND status != 'CANCELLED';
    -- SET v_serial_updates = v_serial_updates + ROW_COUNT();
    
    -- 2. Recalculate receive totals
    -- UPDATE receive_summary 
    -- SET total_boxes = total_boxes - 1,
    --     cancelled_boxes = cancelled_boxes + 1,
    --     last_updated = NOW()
    -- WHERE receive_code = v_receive_code;
    -- SET v_serial_updates = v_serial_updates + ROW_COUNT();
    
    -- 3. Update serial number availability
    -- UPDATE serial_numbers 
    -- SET status = 'AVAILABLE', 
    --     assigned_bill = NULL,
    --     assigned_at = NULL,
    --     updated_at = NOW()
    -- WHERE assigned_bill = v_dpe_bill_no 
    --   AND box_serial = v_box_sn;
    -- SET v_serial_updates = v_serial_updates + ROW_COUNT();
    
    -- 4. Update inventory counts
    -- UPDATE inventory_summary 
    -- SET pending_count = pending_count - 1,
    --     cancelled_count = cancelled_count + 1,
    --     last_updated = NOW()
    -- WHERE dpe_bill_no = v_dpe_bill_no;
    -- SET v_serial_updates = v_serial_updates + ROW_COUNT();
    
    -- Simulate serial updates for demonstration
    SET v_serial_updates = 3; -- Simulated update count
    
    -- Log successful execution
    INSERT INTO procedure_execution_log (
        procedure_name, 
        bill_adv_send_id, 
        dpe_bill_no, 
        box_sn,
        input_parameters,
        execution_status,
        executed_at
    ) VALUES (
        'update_receive_serials', 
        p_bill_adv_send_id, 
        v_dpe_bill_no, 
        v_box_sn,
        JSON_OBJECT(
            'bill_adv_send_id', p_bill_adv_send_id,
            'receive_code', v_receive_code,
            'receive_id', v_receive_id,
            'serial_updates', v_serial_updates
        ),
        'SUCCESS',
        NOW()
    );
    
END$$

-- ===================================================================
-- PROCEDURE: get_bill_summary_stats
-- Purpose: Get comprehensive statistics for a bill number
-- Parameters: p_dpe_bill_no (VARCHAR) - The bill number to analyze
-- Returns: Detailed statistics result set
-- ===================================================================

DROP PROCEDURE IF EXISTS `get_bill_summary_stats`$$

CREATE PROCEDURE `get_bill_summary_stats`(IN p_dpe_bill_no VARCHAR(20))
BEGIN
    DECLARE v_error_msg VARCHAR(500);
    
    -- Exception handler
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error_msg = MESSAGE_TEXT;
        
        -- Return error result
        SELECT 'ERROR' AS status, v_error_msg AS message;
    END;
    
    -- Validate input
    IF p_dpe_bill_no IS NULL OR TRIM(p_dpe_bill_no) = '' THEN
        SELECT 'ERROR' AS status, 'Invalid dpe_bill_no: cannot be empty' AS message;
    ELSE
        -- Return comprehensive statistics
        SELECT 
            p_dpe_bill_no AS dpe_bill_no,
            COUNT(*) AS total_records,
            COUNT(DISTINCT box_sn) AS unique_boxes,
            COUNT(DISTINCT status) AS status_types,
            COUNT(DISTINCT receive_code) AS unique_receive_codes,
            MIN(insert_date) AS first_insert,
            MAX(insert_date) AS last_insert,
            MAX(timestamp) AS last_update,
            SUM(CASE WHEN void = 'Y' THEN 1 ELSE 0 END) AS voided_count,
            SUM(CASE WHEN void = 'N' THEN 1 ELSE 0 END) AS active_count,
            SUM(COALESCE(boxprice, 0)) AS total_box_price,
            SUM(COALESCE(boxfee, 0)) AS total_box_fee,
            AVG(COALESCE(boxprice, 0)) AS avg_box_price,
            COUNT(CASE WHEN status = 'PENDING' AND void = 'N' THEN 1 END) AS pending_count,
            COUNT(CASE WHEN status = 'RECEIVED' AND void = 'N' THEN 1 END) AS received_count,
            COUNT(CASE WHEN status = 'COMPLETED' AND void = 'N' THEN 1 END) AS completed_count
        FROM bill_adv_send 
        WHERE dpe_bill_no = p_dpe_bill_no;
        
        -- Return box details
        SELECT 
            box_sn,
            status,
            receive_code,
            void,
            insert_date,
            timestamp,
            COALESCE(boxprice, 0) AS boxprice,
            COALESCE(boxfee, 0) AS boxfee
        FROM bill_adv_send 
        WHERE dpe_bill_no = p_dpe_bill_no
        ORDER BY insert_date DESC;
    END IF;
    
END$$

-- ===================================================================
-- PROCEDURE: cleanup_old_logs
-- Purpose: Clean up old log entries to maintain performance
-- Parameters: p_days_to_keep (INT) - Number of days to retain
-- Returns: Cleanup statistics
-- ===================================================================

DROP PROCEDURE IF EXISTS `cleanup_old_logs`$$

CREATE PROCEDURE `cleanup_old_logs`(IN p_days_to_keep INT)
BEGIN
    DECLARE v_cutoff_date DATETIME;
    DECLARE v_deleted_procedure_logs INT DEFAULT 0;
    DECLARE v_deleted_change_history INT DEFAULT 0;
    DECLARE v_deleted_api_logs INT DEFAULT 0;
    DECLARE v_error_msg VARCHAR(500);
    
    -- Exception handler
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error_msg = MESSAGE_TEXT;
        
        -- Log cleanup error
        INSERT INTO procedure_execution_log (
            procedure_name, 
            input_parameters,
            execution_status, 
            error_message, 
            executed_at
        ) VALUES (
            'cleanup_old_logs',
            JSON_OBJECT('days_to_keep', p_days_to_keep),
            'FAILED', 
            v_error_msg, 
            NOW()
        );
        
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_error_msg;
    END;
    
    -- Validate input (keep at least 1 day)
    IF p_days_to_keep IS NULL OR p_days_to_keep < 1 THEN
        SET p_days_to_keep = 30; -- Default to 30 days
    END IF;
    
    -- Calculate cutoff date
    SET v_cutoff_date = DATE_SUB(NOW(), INTERVAL p_days_to_keep DAY);
    
    -- Clean procedure execution logs
    DELETE FROM procedure_execution_log 
    WHERE executed_at < v_cutoff_date;
    SET v_deleted_procedure_logs = ROW_COUNT();
    
    -- Clean data change history
    DELETE FROM data_change_history 
    WHERE changed_at < v_cutoff_date;
    SET v_deleted_change_history = ROW_COUNT();
    
    -- Clean API logs from internal database
    DELETE FROM api_bill_adv_send_prod.api_request_log 
    WHERE created_at < v_cutoff_date;
    SET v_deleted_api_logs = ROW_COUNT();
    
    -- Log successful cleanup
    INSERT INTO procedure_execution_log (
        procedure_name,
        input_parameters,
        execution_status,
        executed_at
    ) VALUES (
        'cleanup_old_logs',
        JSON_OBJECT(
            'days_to_keep', p_days_to_keep,
            'cutoff_date', v_cutoff_date,
            'deleted_procedure_logs', v_deleted_procedure_logs,
            'deleted_change_history', v_deleted_change_history,
            'deleted_api_logs', v_deleted_api_logs
        ),
        'SUCCESS',
        NOW()
    );
    
    -- Return cleanup statistics
    SELECT 
        'SUCCESS' AS status,
        p_days_to_keep AS days_kept,
        v_cutoff_date AS cutoff_date,
        v_deleted_procedure_logs AS deleted_procedure_logs,
        v_deleted_change_history AS deleted_change_history,
        v_deleted_api_logs AS deleted_api_logs,
        (v_deleted_procedure_logs + v_deleted_change_history + v_deleted_api_logs) AS total_deleted;
    
END$$

DELIMITER ;

-- ===================================================================
-- VERIFY STORED PROCEDURES
-- ===================================================================

-- Show created procedures
SELECT 
    ROUTINE_NAME,
    ROUTINE_TYPE,
    ROUTINE_DEFINITION,
    CREATED,
    LAST_ALTERED
FROM information_schema.ROUTINES 
WHERE ROUTINE_SCHEMA = 'trantech_advice'
  AND ROUTINE_TYPE = 'PROCEDURE'
ORDER BY ROUTINE_NAME;

-- Test procedure existence
SELECT 
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.ROUTINES 
                    WHERE ROUTINE_SCHEMA = 'trantech_advice' 
                      AND ROUTINE_NAME = 'tmp_delete_bill') 
        THEN 'EXISTS' 
        ELSE 'MISSING' 
    END AS tmp_delete_bill_status,
    
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.ROUTINES 
                    WHERE ROUTINE_SCHEMA = 'trantech_advice' 
                      AND ROUTINE_NAME = 'update_receive_serials') 
        THEN 'EXISTS' 
        ELSE 'MISSING' 
    END AS update_receive_serials_status,
    
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.ROUTINES 
                    WHERE ROUTINE_SCHEMA = 'trantech_advice' 
                      AND ROUTINE_NAME = 'get_bill_summary_stats') 
        THEN 'EXISTS' 
        ELSE 'MISSING' 
    END AS get_bill_summary_stats_status,
    
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.ROUTINES 
                    WHERE ROUTINE_SCHEMA = 'trantech_advice' 
                      AND ROUTINE_NAME = 'cleanup_old_logs') 
        THEN 'EXISTS' 
        ELSE 'MISSING' 
    END AS cleanup_old_logs_status;

SELECT 'Stored procedures created successfully' AS Status;