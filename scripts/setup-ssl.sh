#!/bin/bash
# ===================================================================
# SSL Certificate Setup and Monitoring
# Purpose: Check SSL certificate status and troubleshoot issues
# ===================================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  SSL Certificate Management Tool      ${NC}"
echo -e "${BLUE}========================================${NC}"
echo

# Load environment variables
if [ -f ".env" ]; then
    source .env
else
    echo -e "${RED}❌ .env file not found${NC}"
    exit 1
fi

# ===================================================================
# FUNCTIONS
# ===================================================================

check_ssl_status() {
    echo -e "${YELLOW}🔐 Checking SSL certificate status...${NC}"
    echo
    
    DOMAINS=(
        "${DOMAIN_PRODUCTION}"
        "${DOMAIN_STAGING}"
        "${DOMAIN_KONGA}"
        "${DOMAIN_MONITORING}"
    )
    
    for domain in "${DOMAINS[@]}"; do
        if [ ! -z "$domain" ]; then
            echo -e "${BLUE}Checking SSL for $domain...${NC}"
            
            # Check if SSL certificate exists
            SSL_INFO=$(echo | openssl s_client -servername $domain -connect $domain:443 2>/dev/null | openssl x509 -noout -dates 2>/dev/null || echo "NO_CERT")
            
            if [[ "$SSL_INFO" != "NO_CERT" ]]; then
                # Extract expiry date
                EXPIRY=$(echo "$SSL_INFO" | grep "notAfter" | cut -d= -f2)
                EXPIRY_EPOCH=$(date -d "$EXPIRY" +%s 2>/dev/null || echo "0")
                CURRENT_EPOCH=$(date +%s)
                DAYS_LEFT=$(( (EXPIRY_EPOCH - CURRENT_EPOCH) / 86400 ))
                
                if [ $DAYS_LEFT -gt 30 ]; then
                    echo -e "${GREEN}✅ Valid SSL certificate (expires in $DAYS_LEFT days)${NC}"
                elif [ $DAYS_LEFT -gt 7 ]; then
                    echo -e "${YELLOW}⚠️ SSL certificate expires in $DAYS_LEFT days${NC}"
                else
                    echo -e "${RED}❌ SSL certificate expires in $DAYS_LEFT days${NC}"
                fi
                
                # Show certificate details
                ISSUER=$(echo | openssl s_client -servername $domain -connect $domain:443 2>/dev/null | openssl x509 -noout -issuer 2>/dev/null | cut -d= -f3)
                echo -e "${BLUE}   Issuer: $ISSUER${NC}"
                echo -e "${BLUE}   Expires: $EXPIRY${NC}"
            else
                echo -e "${RED}❌ No SSL certificate found${NC}"
            fi
            echo
        fi
    done
}

check_traefik_certificates() {
    echo -e "${YELLOW}🔍 Checking Traefik certificate status...${NC}"
    echo
    
    # Check if Traefik is running
    if docker-compose ps traefik | grep -q "Up"; then
        echo -e "${GREEN}✅ Traefik is running${NC}"
        
        # Check Traefik logs for certificate issues
        echo -e "${BLUE}Recent Traefik logs:${NC}"
        docker-compose logs traefik --tail=20 | grep -i "certificate\|acme\|ssl\|error" || echo "No certificate-related logs found"
        
        # Check ACME file
        if [ -f "./docker/traefik/acme.json" ]; then
            ACME_SIZE=$(stat -f%z "./docker/traefik/acme.json" 2>/dev/null || stat -c%s "./docker/traefik/acme.json" 2>/dev/null || echo "0")
            if [ $ACME_SIZE -gt 100 ]; then
                echo -e "${GREEN}✅ ACME certificate file exists (${ACME_SIZE} bytes)${NC}"
            else
                echo -e "${YELLOW}⚠️ ACME certificate file is empty or small${NC}"
            fi
        else
            echo -e "${RED}❌ ACME certificate file not found${NC}"
        fi
    else
        echo -e "${RED}❌ Traefik is not running${NC}"
        echo -e "${BLUE}Start Traefik with: docker-compose up -d traefik${NC}"
    fi
}

force_certificate_renewal() {
    echo -e "${YELLOW}🔄 Forcing SSL certificate renewal...${NC}"
    echo
    
    # Stop Traefik
    echo -e "${BLUE}Stopping Traefik...${NC}"
    docker-compose stop traefik
    
    # Backup existing certificates
    if [ -f "./docker/traefik/acme.json" ]; then
        cp "./docker/traefik/acme.json" "./docker/traefik/acme.json.backup.$(date +%Y%m%d_%H%M%S)"
        echo -e "${GREEN}✅ Backed up existing certificates${NC}"
    fi
    
    # Clear ACME file
    echo "{}" > "./docker/traefik/acme.json"
    chmod 600 "./docker/traefik/acme.json"
    
    # Restart Traefik
    echo -e "${BLUE}Starting Traefik...${NC}"
    docker-compose up -d traefik
    
    echo -e "${GREEN}✅ Certificate renewal initiated${NC}"
    echo -e "${YELLOW}⏳ Wait 5-10 minutes for new certificates to be issued${NC}"
}

test_ssl_connectivity() {
    echo -e "${YELLOW}🌐 Testing SSL connectivity...${NC}"
    echo
    
    DOMAINS=(
        "${DOMAIN_PRODUCTION}"
        "${DOMAIN_STAGING}"
        "${DOMAIN_KONGA}"
        "${DOMAIN_MONITORING}"
    )
    
    for domain in "${DOMAINS[@]}"; do
        if [ ! -z "$domain" ]; then
            echo -e "${BLUE}Testing HTTPS connection to $domain...${NC}"
            
            # Test HTTPS connection
            HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout 10 https://$domain/ 2>/dev/null || echo "000")
            
            case $HTTP_CODE in
                200|301|302|404)
                    echo -e "${GREEN}✅ HTTPS working (HTTP $HTTP_CODE)${NC}"
                    ;;
                000)
                    echo -e "${RED}❌ Connection failed${NC}"
                    ;;
                *)
                    echo -e "${YELLOW}⚠️ Unexpected response (HTTP $HTTP_CODE)${NC}"
                    ;;
            esac
            
            # Test specific endpoints if it's the main API domain
            if [ "$domain" = "$DOMAIN_PRODUCTION" ]; then
                echo -e "${BLUE}   Testing API health endpoint...${NC}"
                HEALTH_CODE=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout 10 https://$domain/health 2>/dev/null || echo "000")
                if [ "$HEALTH_CODE" = "200" ]; then
                    echo -e "${GREEN}   ✅ API health check passed${NC}"
                else
                    echo -e "${RED}   ❌ API health check failed (HTTP $HEALTH_CODE)${NC}"
                fi
            fi
            echo
        fi
    done
}

monitor_certificate_issuance() {
    echo -e "${YELLOW}📊 Monitoring certificate issuance...${NC}"
    echo -e "${BLUE}Press Ctrl+C to stop monitoring${NC}"
    echo
    
    while true; do
        clear
        echo -e "${BLUE}SSL Certificate Monitoring - $(date)${NC}"
        echo "=================================="
        
        # Check Traefik logs for recent activity
        echo -e "${YELLOW}Recent Traefik Certificate Activity:${NC}"
        docker-compose logs traefik --tail=10 | grep -i "certificate\|acme" | tail -5 || echo "No recent certificate activity"
        echo
        
        # Check certificate status
        check_ssl_status
        
        echo -e "${BLUE}Refreshing in 30 seconds...${NC}"
        sleep 30
    done
}

setup_ssl_monitoring() {
    echo -e "${YELLOW}⚙️ Setting up SSL monitoring cron job...${NC}"
    
    # Create SSL check script
    cat > ssl-check.sh << 'EOF'
#!/bin/bash
# SSL Certificate monitoring script
DOMAINS=("$DOMAIN_PRODUCTION" "$DOMAIN_STAGING" "$DOMAIN_KONGA" "$DOMAIN_MONITORING")

for domain in "${DOMAINS[@]}"; do
    if [ ! -z "$domain" ]; then
        EXPIRY=$(echo | openssl s_client -servername $domain -connect $domain:443 2>/dev/null | openssl x509 -noout -dates 2>/dev/null | grep "notAfter" | cut -d= -f2)
        EXPIRY_EPOCH=$(date -d "$EXPIRY" +%s 2>/dev/null || echo "0")
        CURRENT_EPOCH=$(date +%s)
        DAYS_LEFT=$(( (EXPIRY_EPOCH - CURRENT_EPOCH) / 86400 ))
        
        if [ $DAYS_LEFT -lt 30 ]; then
            echo "WARNING: SSL certificate for $domain expires in $DAYS_LEFT days"
            # Send notification (implement your preferred method)
            # curl -X POST "$SLACK_WEBHOOK_URL" -d "{\"text\":\"SSL certificate for $domain expires in $DAYS_LEFT days\"}"
        fi
    fi
done
EOF

    chmod +x ssl-check.sh
    
    echo -e "${GREEN}✅ SSL monitoring script created${NC}"
    echo -e "${BLUE}Add to cron with: crontab -e${NC}"
    echo -e "${BLUE}Add line: 0 6 * * * /path/to/ssl-check.sh${NC}"
}

# ===================================================================
# MAIN FUNCTION
# ===================================================================
case "${1:-status}" in
    "status"|"check")
        check_ssl_status
        check_traefik_certificates
        ;;
    "test")
        test_ssl_connectivity
        ;;
    "renew"|"force")
        force_certificate_renewal
        ;;
    "monitor")
        monitor_certificate_issuance
        ;;
    "setup-monitoring")
        setup_ssl_monitoring
        ;;
    "logs")
        echo -e "${BLUE}Traefik SSL logs:${NC}"
        docker-compose logs traefik | grep -i "certificate\|acme\|ssl"
        ;;
    *)
        echo -e "${BLUE}SSL Certificate Management Tool${NC}"
        echo
        echo "Usage: $0 [command]"
        echo
        echo "Commands:"
        echo "  status      - Check SSL certificate status (default)"
        echo "  test        - Test SSL connectivity"
        echo "  renew       - Force certificate renewal"
        echo "  monitor     - Monitor certificate issuance"
        echo "  logs        - Show SSL-related logs"
        echo "  setup-monitoring - Setup automated SSL monitoring"
        echo
        echo "Examples:"
        echo "  $0 status          # Check certificate status"
        echo "  $0 test            # Test HTTPS connectivity"
        echo "  $0 renew           # Force new certificates"
        echo "  $0 monitor         # Watch certificate issuance"
        ;;
esac