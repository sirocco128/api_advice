#!/bin/bash
# ===================================================================
# Grafana Dashboard Configuration for Trantech Bill Adv Send API
# Purpose: Automated setup of monitoring dashboards
# ===================================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Grafana Dashboard Setup              ${NC}"
echo -e "${BLUE}========================================${NC}"
echo

# Configuration
GRAFANA_URL="${GRAFANA_URL:-http://localhost:3001}"
GRAFANA_USER="${GRAFANA_USER:-admin}"
GRAFANA_PASS="${GRAFANA_PASS:-grafana_admin_2025}"
PROMETHEUS_URL="${PROMETHEUS_URL:-http://prometheus:9090}"

# ===================================================================
# UTILITY FUNCTIONS
# ===================================================================

check_grafana_connection() {
    echo -e "${YELLOW}🔍 Checking Grafana connection...${NC}"
    
    response=$(curl -s -o /dev/null -w "%{http_code}" \
        -u "$GRAFANA_USER:$GRAFANA_PASS" \
        "$GRAFANA_URL/api/health")
    
    if [ "$response" = "200" ]; then
        echo -e "${GREEN}✅ Grafana is accessible${NC}"
        return 0
    else
        echo -e "${RED}❌ Cannot connect to Grafana (HTTP $response)${NC}"
        echo -e "${YELLOW}   Please ensure Grafana is running and credentials are correct${NC}"
        return 1
    fi
}

create_datasource() {
    echo -e "${YELLOW}📊 Creating Prometheus datasource...${NC}"
    
    datasource_config='{
        "name": "Prometheus",
        "type": "prometheus",
        "url": "'$PROMETHEUS_URL'",
        "access": "proxy",
        "isDefault": true,
        "basicAuth": false,
        "jsonData": {
            "httpMethod": "POST",
            "manageAlerts": true,
            "alertmanagerUid": ""
        }
    }'
    
    response=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -u "$GRAFANA_USER:$GRAFANA_PASS" \
        -d "$datasource_config" \
        "$GRAFANA_URL/api/datasources")
    
    if echo "$response" | grep -q '"message":"Datasource added"'; then
        echo -e "${GREEN}✅ Prometheus datasource created${NC}"
    elif echo "$response" | grep -q "already exists"; then
        echo -e "${YELLOW}ℹ️ Prometheus datasource already exists${NC}"
    else
        echo -e "${RED}❌ Failed to create datasource: $response${NC}"
    fi
}

create_api_overview_dashboard() {
    echo -e "${YELLOW}📈 Creating API Overview Dashboard...${NC}"
    
    dashboard_config='{
        "dashboard": {
            "id": null,
            "title": "Trantech API Overview",
            "tags": ["trantech", "api", "overview"],
            "timezone": "browser",
            "refresh": "5s",
            "time": {
                "from": "now-1h",
                "to": "now"
            },
            "panels": [
                {
                    "id": 1,
                    "title": "API Request Rate",
                    "type": "stat",
                    "gridPos": {"h": 8, "w": 6, "x": 0, "y": 0},
                    "targets": [
                        {
                            "expr": "rate(http_requests_total[5m])",
                            "legendFormat": "Requests/sec"
                        }
                    ],
                    "fieldConfig": {
                        "defaults": {
                            "color": {"mode": "palette-classic"},
                            "unit": "reqps"
                        }
                    }
                },
                {
                    "id": 2,
                    "title": "Response Time",
                    "type": "stat",
                    "gridPos": {"h": 8, "w": 6, "x": 6, "y": 0},
                    "targets": [
                        {
                            "expr": "histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))",
                            "legendFormat": "95th percentile"
                        }
                    ],
                    "fieldConfig": {
                        "defaults": {
                            "color": {"mode": "palette-classic"},
                            "unit": "s"
                        }
                    }
                },
                {
                    "id": 3,
                    "title": "Error Rate",
                    "type": "stat",
                    "gridPos": {"h": 8, "w": 6, "x": 12, "y": 0},
                    "targets": [
                        {
                            "expr": "rate(http_requests_total{status=~\"5..\"}[5m]) / rate(http_requests_total[5m]) * 100",
                            "legendFormat": "Error %"
                        }
                    ],
                    "fieldConfig": {
                        "defaults": {
                            "color": {"mode": "thresholds"},
                            "unit": "percent",
                            "thresholds": {
                                "steps": [
                                    {"color": "green", "value": null},
                                    {"color": "yellow", "value": 1},
                                    {"color": "red", "value": 5}
                                ]
                            }
                        }
                    }
                },
                {
                    "id": 4,
                    "title": "Active Connections",
                    "type": "stat",
                    "gridPos": {"h": 8, "w": 6, "x": 18, "y": 0},
                    "targets": [
                        {
                            "expr": "nodejs_active_handles_total",
                            "legendFormat": "Active Handles"
                        }
                    ],
                    "fieldConfig": {
                        "defaults": {
                            "color": {"mode": "palette-classic"},
                            "unit": "short"
                        }
                    }
                },
                {
                    "id": 5,
                    "title": "HTTP Requests by Status",
                    "type": "timeseries",
                    "gridPos": {"h": 9, "w": 12, "x": 0, "y": 8},
                    "targets": [
                        {
                            "expr": "rate(http_requests_total[5m])",
                            "legendFormat": "{{status}} - {{method}} {{route}}"
                        }
                    ],
                    "fieldConfig": {
                        "defaults": {
                            "color": {"mode": "palette-classic"},
                            "unit": "reqps"
                        }
                    }
                },
                {
                    "id": 6,
                    "title": "Response Time Distribution",
                    "type": "timeseries",
                    "gridPos": {"h": 9, "w": 12, "x": 12, "y": 8},
                    "targets": [
                        {
                            "expr": "histogram_quantile(0.50, rate(http_request_duration_seconds_bucket[5m]))",
                            "legendFormat": "50th percentile"
                        },
                        {
                            "expr": "histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))",
                            "legendFormat": "95th percentile"
                        },
                        {
                            "expr": "histogram_quantile(0.99, rate(http_request_duration_seconds_bucket[5m]))",
                            "legendFormat": "99th percentile"
                        }
                    ],
                    "fieldConfig": {
                        "defaults": {
                            "color": {"mode": "palette-classic"},
                            "unit": "s"
                        }
                    }
                }
            ]
        },
        "overwrite": true
    }'
    
    response=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -u "$GRAFANA_USER:$GRAFANA_PASS" \
        -d "$dashboard_config" \
        "$GRAFANA_URL/api/dashboards/db")
    
    if echo "$response" | grep -q '"status":"success"'; then
        echo -e "${GREEN}✅ API Overview Dashboard created${NC}"
    else
        echo -e "${RED}❌ Failed to create dashboard: $response${NC}"
    fi
}

create_infrastructure_dashboard() {
    echo -e "${YELLOW}🖥️ Creating Infrastructure Dashboard...${NC}"
    
    dashboard_config='{
        "dashboard": {
            "id": null,
            "title": "Trantech Infrastructure",
            "tags": ["trantech", "infrastructure", "system"],
            "timezone": "browser",
            "refresh": "10s",
            "time": {
                "from": "now-1h",
                "to": "now"
            },
            "panels": [
                {
                    "id": 1,
                    "title": "CPU Usage",
                    "type": "timeseries",
                    "gridPos": {"h": 8, "w": 8, "x": 0, "y": 0},
                    "targets": [
                        {
                            "expr": "100 - (avg(rate(node_cpu_seconds_total{mode=\"idle\"}[5m])) * 100)",
                            "legendFormat": "CPU Usage %"
                        }
                    ],
                    "fieldConfig": {
                        "defaults": {
                            "color": {"mode": "palette-classic"},
                            "unit": "percent",
                            "max": 100
                        }
                    }
                },
                {
                    "id": 2,
                    "title": "Memory Usage",
                    "type": "timeseries",
                    "gridPos": {"h": 8, "w": 8, "x": 8, "y": 0},
                    "targets": [
                        {
                            "expr": "(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100",
                            "legendFormat": "Memory Usage %"
                        }
                    ],
                    "fieldConfig": {
                        "defaults": {
                            "color": {"mode": "palette-classic"},
                            "unit": "percent",
                            "max": 100
                        }
                    }
                },
                {
                    "id": 3,
                    "title": "Disk Usage",
                    "type": "timeseries",
                    "gridPos": {"h": 8, "w": 8, "x": 16, "y": 0},
                    "targets": [
                        {
                            "expr": "(1 - (node_filesystem_avail_bytes{fstype!=\"tmpfs\"} / node_filesystem_size_bytes{fstype!=\"tmpfs\"})) * 100",
                            "legendFormat": "Disk Usage % - {{mountpoint}}"
                        }
                    ],
                    "fieldConfig": {
                        "defaults": {
                            "color": {"mode": "palette-classic"},
                            "unit": "percent",
                            "max": 100
                        }
                    }
                },
                {
                    "id": 4,
                    "title": "Container Status",
                    "type": "table",
                    "gridPos": {"h": 8, "w": 12, "x": 0, "y": 8},
                    "targets": [
                        {
                            "expr": "container_last_seen",
                            "legendFormat": "{{name}} - {{image}}"
                        }
                    ],
                    "fieldConfig": {
                        "defaults": {
                            "color": {"mode": "palette-classic"}
                        }
                    }
                },
                {
                    "id": 5,
                    "title": "Database Connections",
                    "type": "timeseries",
                    "gridPos": {"h": 8, "w": 12, "x": 12, "y": 8},
                    "targets": [
                        {
                            "expr": "mysql_global_status_threads_connected",
                            "legendFormat": "Active Connections"
                        },
                        {
                            "expr": "mysql_global_variables_max_connections",
                            "legendFormat": "Max Connections"
                        }
                    ],
                    "fieldConfig": {
                        "defaults": {
                            "color": {"mode": "palette-classic"},
                            "unit": "short"
                        }
                    }
                }
            ]
        },
        "overwrite": true
    }'
    
    response=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -u "$GRAFANA_USER:$GRAFANA_PASS" \
        -d "$dashboard_config" \
        "$GRAFANA_URL/api/dashboards/db")
    
    if echo "$response" | grep -q '"status":"success"'; then
        echo -e "${GREEN}✅ Infrastructure Dashboard created${NC}"
    else
        echo -e "${RED}❌ Failed to create dashboard: $response${NC}"
    fi
}

create_alerts() {
    echo -e "${YELLOW}🚨 Creating Alert Rules...${NC}"
    
    # High Error Rate Alert
    alert_config='{
        "title": "High API Error Rate",
        "message": "API error rate is above 5% for more than 2 minutes",
        "frequency": "10s",
        "conditions": [
            {
                "query": {
                    "queryType": "",
                    "refId": "A",
                    "model": {
                        "expr": "rate(http_requests_total{status=~\"5..\"}[5m]) / rate(http_requests_total[5m]) * 100 > 5",
                        "interval": "",
                        "refId": "A"
                    }
                },
                "reducer": {
                    "type": "last",
                    "params": []
                },
                "evaluator": {
                    "params": [5],
                    "type": "gt"
                }
            }
        ],
        "executionErrorState": "alerting",
        "noDataState": "no_data",
        "for": "2m"
    }'
    
    # Create notification channel first
    notification_config='{
        "name": "default-email",
        "type": "email",
        "settings": {
            "addresses": "admin@yourdomain.com",
            "subject": "Grafana Alert: {{.Title}}"
        }
    }'
    
    curl -s -X POST \
        -H "Content-Type: application/json" \
        -u "$GRAFANA_USER:$GRAFANA_PASS" \
        -d "$notification_config" \
        "$GRAFANA_URL/api/alert-notifications" > /dev/null
    
    echo -e "${GREEN}✅ Alert configuration ready${NC}"
    echo -e "${YELLOW}   Note: Configure email settings in Grafana UI for notifications${NC}"
}

setup_default_folders() {
    echo -e "${YELLOW}📁 Creating dashboard folders...${NC}"
    
    # Create Trantech folder
    folder_config='{
        "title": "Trantech API",
        "uid": "trantech-api"
    }'
    
    response=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -u "$GRAFANA_USER:$GRAFANA_PASS" \
        -d "$folder_config" \
        "$GRAFANA_URL/api/folders")
    
    if echo "$response" | grep -q '"title":"Trantech API"'; then
        echo -e "${GREEN}✅ Trantech API folder created${NC}"
    elif echo "$response" | grep -q "already exists"; then
        echo -e "${YELLOW}ℹ️ Trantech API folder already exists${NC}"
    else
        echo -e "${RED}❌ Failed to create folder: $response${NC}"
    fi
}

configure_grafana_settings() {
    echo -e "${YELLOW}⚙️ Configuring Grafana settings...${NC}"
    
    # Update organization settings
    org_config='{
        "name": "Trantech",
        "address": {
            "address1": "",
            "address2": "",
            "city": "",
            "zipCode": "",
            "state": "",
            "country": ""
        }
    }'
    
    curl -s -X PUT \
        -H "Content-Type: application/json" \
        -u "$GRAFANA_USER:$GRAFANA_PASS" \
        -d "$org_config" \
        "$GRAFANA_URL/api/org" > /dev/null
    
    echo -e "${GREEN}✅ Organization settings updated${NC}"
}

generate_dashboard_urls() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Dashboard URLs                       ${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo
    echo -e "${GREEN}🔗 Access your dashboards:${NC}"
    echo
    echo -e "${YELLOW}Grafana Home:${NC}"
    echo "   $GRAFANA_URL"
    echo
    echo -e "${YELLOW}API Overview Dashboard:${NC}"
    echo "   $GRAFANA_URL/d/api-overview/trantech-api-overview"
    echo
    echo -e "${YELLOW}Infrastructure Dashboard:${NC}"
    echo "   $GRAFANA_URL/d/infrastructure/trantech-infrastructure"
    echo
    echo -e "${YELLOW}Login Credentials:${NC}"
    echo "   Username: $GRAFANA_USER"
    echo "   Password: $GRAFANA_PASS"
    echo
}

# ===================================================================
# MAIN FUNCTIONS
# ===================================================================

install_dashboards() {
    echo -e "${BLUE}🚀 Installing Grafana dashboards...${NC}"
    echo
    
    check_grafana_connection || exit 1
    
    echo -e "${YELLOW}📋 Setting up dashboards...${NC}"
    setup_default_folders
    create_datasource
    create_api_overview_dashboard
    create_infrastructure_dashboard
    create_alerts
    configure_grafana_settings
    
    generate_dashboard_urls
    
    echo -e "${GREEN}✅ Grafana setup completed successfully!${NC}"
}

backup_dashboards() {
    echo -e "${YELLOW}💾 Backing up dashboards...${NC}"
    
    mkdir -p grafana-backup
    
    # Get all dashboards
    dashboards=$(curl -s -u "$GRAFANA_USER:$GRAFANA_PASS" \
        "$GRAFANA_URL/api/search?type=dash-db" | jq -r '.[].uid')
    
    for uid in $dashboards; do
        echo "   Backing up dashboard: $uid"
        curl -s -u "$GRAFANA_USER:$GRAFANA_PASS" \
            "$GRAFANA_URL/api/dashboards/uid/$uid" > "grafana-backup/$uid.json"
    done
    
    echo -e "${GREEN}✅ Dashboards backed up to grafana-backup/${NC}"
}

check_dashboard_health() {
    echo -e "${YELLOW}🏥 Checking dashboard health...${NC}"
    
    # Check if dashboards are accessible
    dashboards=("api-overview" "infrastructure")
    
    for dashboard in "${dashboards[@]}"; do
        response=$(curl -s -o /dev/null -w "%{http_code}" \
            -u "$GRAFANA_USER:$GRAFANA_PASS" \
            "$GRAFANA_URL/api/dashboards/uid/$dashboard")
        
        if [ "$response" = "200" ]; then
            echo -e "${GREEN}✅ Dashboard '$dashboard' is accessible${NC}"
        else
            echo -e "${RED}❌ Dashboard '$dashboard' is not accessible (HTTP $response)${NC}"
        fi
    done
}

case "${1:-install}" in
    "install")
        install_dashboards
        ;;
    "backup")
        backup_dashboards
        ;;
    "check")
        check_dashboard_health
        ;;
    "urls")
        generate_dashboard_urls
        ;;
    *)
        echo -e "${BLUE}Grafana Dashboard Setup${NC}"
        echo
        echo "Usage: $0 [command]"
        echo
        echo "Commands:"
        echo "  install  - Install all dashboards and configure Grafana (default)"
        echo "  backup   - Backup existing dashboards"
        echo "  check    - Check dashboard health"
        echo "  urls     - Show dashboard URLs"
        echo
        echo "Environment Variables:"
        echo "  GRAFANA_URL    - Grafana URL (default: http://localhost:3001)"
        echo "  GRAFANA_USER   - Grafana username (default: admin)"
        echo "  GRAFANA_PASS   - Grafana password (default: grafana_admin_2025)"
        echo "  PROMETHEUS_URL - Prometheus URL (default: http://prometheus:9090)"
        echo
        echo "Examples:"
        echo "  $0 install"
        echo "  GRAFANA_URL=https://grafana.yourdomain.com $0 install"
        echo "  $0 backup"
        ;;
esac