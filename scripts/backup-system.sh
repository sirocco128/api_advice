#!/bin/bash
# ===================================================================
# Automated Backup System for Trantech Bill Adv Send API
# Purpose: Database, application, and configuration backups
# ===================================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Automated Backup System              ${NC}"
echo -e "${BLUE}========================================${NC}"
echo

# Configuration
BACKUP_DIR="${BACKUP_DIR:-/var/backups/trantech-api}"
RETENTION_DAYS="${RETENTION_DAYS:-30}"
MYSQL_HOST="${MYSQL_HOST:-localhost}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_USER="${MYSQL_USER:-admin}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-AdminPass2025!}"
MYSQL_DATABASE="${MYSQL_DATABASE:-trantech_billadvsendsystem}"
DOCKER_COMPOSE_PATH="${DOCKER_COMPOSE_PATH:-/opt/trantech-api}"
S3_BUCKET="${S3_BUCKET:-}"
SLACK_WEBHOOK="${SLACK_WEBHOOK:-}"

# Timestamp for backup files
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_PREFIX="trantech_backup_${TIMESTAMP}"

# ===================================================================
# UTILITY FUNCTIONS
# ===================================================================

log_message() {
    local level="$1"
    local message="$2"
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    
    case "$level" in
        "INFO")
            echo -e "${BLUE}[$timestamp] INFO: $message${NC}"
            ;;
        "SUCCESS")
            echo -e "${GREEN}[$timestamp] SUCCESS: $message${NC}"
            ;;
        "WARNING")
            echo -e "${YELLOW}[$timestamp] WARNING: $message${NC}"
            ;;
        "ERROR")
            echo -e "${RED}[$timestamp] ERROR: $message${NC}"
            ;;
    esac
}

send_notification() {
    local status="$1"
    local message="$2"
    
    if [ ! -z "$SLACK_WEBHOOK" ]; then
        local color="good"
        [ "$status" = "ERROR" ] && color="danger"
        [ "$status" = "WARNING" ] && color="warning"
        
        curl -s -X POST "$SLACK_WEBHOOK" \
            -H 'Content-type: application/json' \
            -d "{
                \"attachments\": [{
                    \"color\": \"$color\",
                    \"title\": \"Trantech API Backup\",
                    \"text\": \"$message\",
                    \"footer\": \"Backup System\",
                    \"ts\": $(date +%s)
                }]
            }" > /dev/null
    fi
}

create_backup_directories() {
    log_message "INFO" "Creating backup directories..."
    
    mkdir -p "$BACKUP_DIR"/{database,application,configs,logs}
    
    if [ $? -eq 0 ]; then
        log_message "SUCCESS" "Backup directories created"
    else
        log_message "ERROR" "Failed to create backup directories"
        exit 1
    fi
}

check_disk_space() {
    log_message "INFO" "Checking available disk space..."
    
    local available_space=$(df "$BACKUP_DIR" | awk 'NR==2 {print $4}')
    local required_space=1048576  # 1GB in KB
    
    if [ "$available_space" -lt "$required_space" ]; then
        log_message "WARNING" "Low disk space: ${available_space}KB available, ${required_space}KB recommended"
        return 1
    else
        log_message "SUCCESS" "Sufficient disk space available: ${available_space}KB"
        return 0
    fi
}

# ===================================================================
# BACKUP FUNCTIONS
# ===================================================================

backup_database() {
    log_message "INFO" "Starting database backup..."
    
    local backup_file="$BACKUP_DIR/database/${BACKUP_PREFIX}_database.sql"
    local backup_compressed="$backup_file.gz"
    
    # Create database dump
    mysqldump \
        --host="$MYSQL_HOST" \
        --port="$MYSQL_PORT" \
        --user="$MYSQL_USER" \
        --password="$MYSQL_PASSWORD" \
        --single-transaction \
        --routines \
        --triggers \
        --events \
        --add-drop-database \
        --databases "$MYSQL_DATABASE" > "$backup_file"
    
    if [ $? -eq 0 ]; then
        # Compress the backup
        gzip "$backup_file"
        
        local file_size=$(du -h "$backup_compressed" | cut -f1)
        log_message "SUCCESS" "Database backup completed: $backup_compressed ($file_size)"
        
        # Verify backup integrity
        if gunzip -t "$backup_compressed" 2>/dev/null; then
            log_message "SUCCESS" "Database backup verified successfully"
        else
            log_message "ERROR" "Database backup verification failed"
            return 1
        fi
    else
        log_message "ERROR" "Database backup failed"
        return 1
    fi
}

backup_application() {
    log_message "INFO" "Starting application backup..."
    
    local app_backup="$BACKUP_DIR/application/${BACKUP_PREFIX}_application.tar.gz"
    
    # Backup application directory (excluding node_modules and logs)
    tar --exclude='node_modules' \
        --exclude='logs' \
        --exclude='.git' \
        --exclude='*.log' \
        -czf "$app_backup" \
        -C "$(dirname "$DOCKER_COMPOSE_PATH")" \
        "$(basename "$DOCKER_COMPOSE_PATH")"
    
    if [ $? -eq 0 ]; then
        local file_size=$(du -h "$app_backup" | cut -f1)
        log_message "SUCCESS" "Application backup completed: $app_backup ($file_size)"
    else
        log_message "ERROR" "Application backup failed"
        return 1
    fi
}

backup_docker_volumes() {
    log_message "INFO" "Starting Docker volumes backup..."
    
    local volumes_backup="$BACKUP_DIR/application/${BACKUP_PREFIX}_volumes.tar.gz"
    
    # Get list of Docker volumes for this project
    local volumes=$(docker volume ls --filter label=com.docker.compose.project=trantech-api --format "{{.Name}}")
    
    if [ ! -z "$volumes" ]; then
        # Create temporary container to backup volumes
        for volume in $volumes; do
            log_message "INFO" "Backing up volume: $volume"
            docker run --rm \
                -v "$volume":/volume \
                -v "$BACKUP_DIR/application":/backup \
                alpine:latest \
                tar czf "/backup/${BACKUP_PREFIX}_${volume}.tar.gz" -C /volume .
        done
        
        log_message "SUCCESS" "Docker volumes backup completed"
    else
        log_message "INFO" "No Docker volumes found to backup"
    fi
}

backup_configurations() {
    log_message "INFO" "Starting configuration backup..."
    
    local config_backup="$BACKUP_DIR/configs/${BACKUP_PREFIX}_configs.tar.gz"
    
    # Backup configuration files
    tar -czf "$config_backup" \
        -C "$DOCKER_COMPOSE_PATH" \
        docker-compose.yml \
        docker-compose.override.yml \
        .env \
        config/ \
        scripts/ \
        2>/dev/null
    
    if [ $? -eq 0 ]; then
        local file_size=$(du -h "$config_backup" | cut -f1)
        log_message "SUCCESS" "Configuration backup completed: $config_backup ($file_size)"
    else
        log_message "WARNING" "Some configuration files may not exist"
    fi
}

backup_ssl_certificates() {
    log_message "INFO" "Starting SSL certificates backup..."
    
    local ssl_backup="$BACKUP_DIR/configs/${BACKUP_PREFIX}_ssl.tar.gz"
    local ssl_paths="/etc/letsencrypt /etc/ssl/certs"
    
    # Backup SSL certificates if they exist
    local found_certs=false
    for path in $ssl_paths; do
        if [ -d "$path" ]; then
            found_certs=true
            break
        fi
    done
    
    if [ "$found_certs" = true ]; then
        tar -czf "$ssl_backup" $ssl_paths 2>/dev/null
        
        if [ $? -eq 0 ]; then
            local file_size=$(du -h "$ssl_backup" | cut -f1)
            log_message "SUCCESS" "SSL certificates backup completed: $ssl_backup ($file_size)"
        else
            log_message "WARNING" "SSL certificates backup had warnings"
        fi
    else
        log_message "INFO" "No SSL certificates found to backup"
    fi
}

backup_logs() {
    log_message "INFO" "Starting logs backup..."
    
    local logs_backup="$BACKUP_DIR/logs/${BACKUP_PREFIX}_logs.tar.gz"
    local log_paths="$DOCKER_COMPOSE_PATH/logs /var/log/trantech-api"
    
    # Backup recent logs (last 7 days)
    find $log_paths -name "*.log" -mtime -7 2>/dev/null | \
        tar -czf "$logs_backup" -T - 2>/dev/null
    
    if [ -f "$logs_backup" ]; then
        local file_size=$(du -h "$logs_backup" | cut -f1)
        log_message "SUCCESS" "Logs backup completed: $logs_backup ($file_size)"
    else
        log_message "INFO" "No recent logs found to backup"
    fi
}

# ===================================================================
# CLOUD BACKUP FUNCTIONS
# ===================================================================

upload_to_s3() {
    if [ -z "$S3_BUCKET" ]; then
        log_message "INFO" "S3 bucket not configured, skipping cloud backup"
        return 0
    fi
    
    log_message "INFO" "Uploading backups to S3..."
    
    # Upload all backup files to S3
    for backup_type in database application configs logs; do
        local backup_dir="$BACKUP_DIR/$backup_type"
        if [ -d "$backup_dir" ]; then
            aws s3 sync "$backup_dir" "s3://$S3_BUCKET/trantech-api/$backup_type/" \
                --exclude "*" --include "*${TIMESTAMP}*"
            
            if [ $? -eq 0 ]; then
                log_message "SUCCESS" "$backup_type backups uploaded to S3"
            else
                log_message "ERROR" "Failed to upload $backup_type backups to S3"
            fi
        fi
    done
}

# ===================================================================
# CLEANUP FUNCTIONS
# ===================================================================

cleanup_old_backups() {
    log_message "INFO" "Cleaning up old backups (older than $RETENTION_DAYS days)..."
    
    # Clean local backups
    for backup_type in database application configs logs; do
        local backup_dir="$BACKUP_DIR/$backup_type"
        if [ -d "$backup_dir" ]; then
            find "$backup_dir" -name "trantech_backup_*" -mtime +$RETENTION_DAYS -delete
            log_message "INFO" "Cleaned old $backup_type backups"
        fi
    done
    
    # Clean S3 backups if configured
    if [ ! -z "$S3_BUCKET" ]; then
        local cutoff_date=$(date -d "$RETENTION_DAYS days ago" +%Y%m%d)
        aws s3 ls "s3://$S3_BUCKET/trantech-api/" --recursive | \
            awk '$1 < "'$cutoff_date'" {print $4}' | \
            xargs -I {} aws s3 rm "s3://$S3_BUCKET/{}"
        
        log_message "INFO" "Cleaned old S3 backups"
    fi
}

generate_backup_report() {
    log_message "INFO" "Generating backup report..."
    
    local report_file="$BACKUP_DIR/${BACKUP_PREFIX}_report.txt"
    
    cat > "$report_file" << EOF
Trantech API Backup Report
==========================
Date: $(date)
Backup ID: $BACKUP_PREFIX

Backup Status:
$(find "$BACKUP_DIR" -name "*${TIMESTAMP}*" -type f -exec basename {} \; | sort)

Backup Sizes:
$(find "$BACKUP_DIR" -name "*${TIMESTAMP}*" -type f -exec du -h {} \; | sort -k2)

Total Backup Size: $(du -sh "$BACKUP_DIR" | cut -f1)

System Information:
- Disk Usage: $(df -h "$BACKUP_DIR" | awk 'NR==2 {print $5 " used, " $4 " available"}')
- Memory Usage: $(free -h | awk 'NR==2{printf "%.1f%% used", $3/$2*100}')
- System Load: $(uptime | awk '{print $(NF-2), $(NF-1), $NF}')

Next Backup: $(date -d "+1 day")
EOF

    log_message "SUCCESS" "Backup report generated: $report_file"
}

# ===================================================================
# RESTORE FUNCTIONS
# ===================================================================

list_available_backups() {
    echo -e "${YELLOW}📋 Available Backups:${NC}"
    echo
    
    for backup_type in database application configs logs; do
        echo -e "${BLUE}$backup_type backups:${NC}"
        ls -lah "$BACKUP_DIR/$backup_type/" 2>/dev/null | grep "trantech_backup_" || echo "  No backups found"
        echo
    done
}

restore_database() {
    local backup_file="$1"
    
    if [ ! -f "$backup_file" ]; then
        log_message "ERROR" "Backup file not found: $backup_file"
        return 1
    fi
    
    log_message "INFO" "Restoring database from: $backup_file"
    
    # Uncompress if needed
    local sql_file="$backup_file"
    if [[ "$backup_file" == *.gz ]]; then
        sql_file="${backup_file%.gz}"
        gunzip -c "$backup_file" > "$sql_file"
    fi
    
    # Restore database
    mysql \
        --host="$MYSQL_HOST" \
        --port="$MYSQL_PORT" \
        --user="$MYSQL_USER" \
        --password="$MYSQL_PASSWORD" \
        < "$sql_file"
    
    if [ $? -eq 0 ]; then
        log_message "SUCCESS" "Database restored successfully"
        # Clean up temporary file
        [ "$sql_file" != "$backup_file" ] && rm -f "$sql_file"
    else
        log_message "ERROR" "Database restore failed"
        return 1
    fi
}

# ===================================================================
# CRON SETUP FUNCTIONS
# ===================================================================

setup_cron_job() {
    log_message "INFO" "Setting up automated backup cron job..."
    
    local script_path="$(realpath "$0")"
    local cron_schedule="${CRON_SCHEDULE:-0 2 * * *}"  # Default: 2 AM daily
    
    # Add cron job
    (crontab -l 2>/dev/null; echo "$cron_schedule $script_path backup > /var/log/trantech-backup.log 2>&1") | crontab -
    
    if [ $? -eq 0 ]; then
        log_message "SUCCESS" "Cron job installed: $cron_schedule"
        log_message "INFO" "Logs will be written to /var/log/trantech-backup.log"
    else
        log_message "ERROR" "Failed to install cron job"
        return 1
    fi
}

# ===================================================================
# MAIN FUNCTIONS
# ===================================================================

run_full_backup() {
    log_message "INFO" "Starting full backup process..."
    local start_time=$(date +%s)
    
    create_backup_directories
    
    if ! check_disk_space; then
        log_message "WARNING" "Continuing with low disk space"
    fi
    
    # Run all backup operations
    backup_database
    backup_application
    backup_docker_volumes
    backup_configurations
    backup_ssl_certificates
    backup_logs
    
    # Cloud backup
    upload_to_s3
    
    # Cleanup
    cleanup_old_backups
    
    # Generate report
    generate_backup_report
    
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    
    log_message "SUCCESS" "Full backup completed in ${duration} seconds"
    send_notification "SUCCESS" "Full backup completed successfully in ${duration} seconds"
}

case "${1:-backup}" in
    "backup")
        run_full_backup
        ;;
    "restore-db")
        restore_database "$2"
        ;;
    "list")
        list_available_backups
        ;;
    "cleanup")
        cleanup_old_backups
        ;;
    "setup-cron")
        setup_cron_job
        ;;
    "test")
        log_message "INFO" "Testing backup system..."
        create_backup_directories
        check_disk_space
        log_message "SUCCESS" "Backup system test completed"
        ;;
    *)
        echo -e "${BLUE}Automated Backup System${NC}"
        echo
        echo "Usage: $0 [command] [options]"
        echo
        echo "Commands:"
        echo "  backup      - Run full backup (default)"
        echo "  restore-db  - Restore database from backup file"
        echo "  list        - List available backups"
        echo "  cleanup     - Clean up old backups"
        echo "  setup-cron  - Install automated cron job"
        echo "  test        - Test backup system configuration"
        echo
        echo "Environment Variables:"
        echo "  BACKUP_DIR       - Backup directory (default: /var/backups/trantech-api)"
        echo "  RETENTION_DAYS   - Days to keep backups (default: 30)"
        echo "  MYSQL_HOST       - MySQL host (default: localhost)"
        echo "  MYSQL_USER       - MySQL username (default: admin)"
        echo "  MYSQL_PASSWORD   - MySQL password"
        echo "  S3_BUCKET        - S3 bucket for cloud backup"
        echo "  SLACK_WEBHOOK    - Slack webhook for notifications"
        echo "  CRON_SCHEDULE    - Cron schedule (default: 0 2 * * *)"
        echo
        echo "Examples:"
        echo "  $0 backup"
        echo "  $0 restore-db /var/backups/trantech-api/database/backup.sql.gz"
        echo "  RETENTION_DAYS=60 $0 cleanup"
        echo "  $0 setup-cron"
        ;;
esac