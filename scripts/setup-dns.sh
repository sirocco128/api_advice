#!/bin/bash
# ===================================================================
# DNS Setup Guide and Checker
# Purpose: Help configure DNS and verify setup
# ===================================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  DNS Setup and Verification Tool      ${NC}"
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

show_dns_instructions() {
    echo -e "${YELLOW}📋 DNS Configuration Instructions${NC}"
    echo
    echo -e "${BLUE}1. Login to your domain registrar (GoDaddy, Namecheap, Cloudflare, etc.)${NC}"
    echo -e "${BLUE}2. Go to DNS Management section${NC}"
    echo -e "${BLUE}3. Add/Update the following DNS records:${NC}"
    echo
    
    echo -e "${GREEN}Required DNS Records:${NC}"
    echo "┌─────────────────────────────────────────────────────────────┐"
    echo "│ Type │ Name                    │ Value         │ TTL  │"
    echo "├─────────────────────────────────────────────────────────────┤"
    echo "│ A    │ ${DOMAIN_PRODUCTION:-api.yourname.com}     │ YOUR_SERVER_IP │ 300  │"
    echo "│ A    │ ${DOMAIN_STAGING:-staging.yourname.com}    │ YOUR_SERVER_IP │ 300  │"
    echo "│ A    │ ${DOMAIN_KONGA:-konga.yourname.com}        │ YOUR_SERVER_IP │ 300  │"
    echo "│ A    │ ${DOMAIN_MONITORING:-monitoring.yourname.com} │ YOUR_SERVER_IP │ 300  │"
    echo "└─────────────────────────────────────────────────────────────┘"
    echo
    
    # Get server IP automatically
    SERVER_IP=$(curl -s https://ipinfo.io/ip 2>/dev/null || echo "Unable to detect")
    echo -e "${YELLOW}💡 Your current server IP: ${GREEN}${SERVER_IP}${NC}"
    echo
    
    echo -e "${BLUE}4. Wait 5-15 minutes for DNS propagation${NC}"
    echo -e "${BLUE}5. Use this script to verify: ./scripts/setup-dns.sh check${NC}"
    echo
}

check_dns() {
    echo -e "${YELLOW}🔍 Checking DNS resolution...${NC}"
    echo
    
    # Domains to check
    DOMAINS=(
        "${DOMAIN_PRODUCTION}"
        "${DOMAIN_STAGING}"
        "${DOMAIN_KONGA}" 
        "${DOMAIN_MONITORING}"
    )
    
    ALL_GOOD=true
    
    for domain in "${DOMAINS[@]}"; do
        if [ ! -z "$domain" ]; then
            echo -e "${BLUE}Checking $domain...${NC}"
            
            # Check DNS resolution
            IP=$(dig +short $domain @8.8.8.8 2>/dev/null | tail -n1)
            
            if [ ! -z "$IP" ] && [[ $IP =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
                echo -e "${GREEN}✅ $domain -> $IP${NC}"
                
                # Test HTTP connection
                if curl -s --connect-timeout 5 http://$domain > /dev/null 2>&1; then
                    echo -e "${GREEN}✅ HTTP connection successful${NC}"
                else
                    echo -e "${YELLOW}⚠️ DNS OK but HTTP not responding (may be normal if SSL redirect)${NC}"
                fi
            else
                echo -e "${RED}❌ $domain - No DNS record found${NC}"
                ALL_GOOD=false
            fi
            echo
        fi
    done
    
    if $ALL_GOOD; then
        echo -e "${GREEN}🎉 All DNS records are configured correctly!${NC}"
        echo -e "${BLUE}Next: Wait for SSL certificates or check with ./scripts/setup-ssl.sh${NC}"
    else
        echo -e "${RED}❌ Some DNS records are missing or not propagated yet${NC}"
        echo -e "${YELLOW}💡 DNS propagation can take up to 24 hours${NC}"
    fi
}

test_domains() {
    echo -e "${YELLOW}🌐 Testing domain accessibility...${NC}"
    echo
    
    DOMAINS=(
        "${DOMAIN_PRODUCTION}"
        "${DOMAIN_STAGING}"
        "${DOMAIN_KONGA}"
        "${DOMAIN_MONITORING}"
    )
    
    for domain in "${DOMAINS[@]}"; do
        if [ ! -z "$domain" ]; then
            echo -e "${BLUE}Testing https://$domain${NC}"
            
            # Test HTTPS
            if curl -s --connect-timeout 10 https://$domain/health > /dev/null 2>&1; then
                echo -e "${GREEN}✅ HTTPS working${NC}"
            elif curl -s --connect-timeout 10 http://$domain/health > /dev/null 2>&1; then
                echo -e "${YELLOW}⚠️ HTTP working, HTTPS pending${NC}"
            else
                echo -e "${RED}❌ Not accessible${NC}"
            fi
            echo
        fi
    done
}

generate_dns_records() {
    echo -e "${YELLOW}📝 Generating DNS records file...${NC}"
    
    SERVER_IP=$(curl -s https://ipinfo.io/ip 2>/dev/null || echo "YOUR_SERVER_IP")
    
    cat > dns-records.txt << EOF
# DNS Records for Trantech Bill Adv Send API
# Copy these records to your DNS provider

# Main API Domain
Type: A
Name: ${DOMAIN_PRODUCTION:-api.yourdomain.com}
Value: ${SERVER_IP}
TTL: 300

# Staging Domain  
Type: A
Name: ${DOMAIN_STAGING:-staging.yourdomain.com}
Value: ${SERVER_IP}
TTL: 300

# Kong Admin UI
Type: A
Name: ${DOMAIN_KONGA:-konga.yourdomain.com}
Value: ${SERVER_IP}
TTL: 300

# Monitoring Dashboard
Type: A
Name: ${DOMAIN_MONITORING:-monitoring.yourdomain.com}
Value: ${SERVER_IP}
TTL: 300

# Optional: Wildcard for subdomains
Type: A
Name: *.yourdomain.com
Value: ${SERVER_IP}
TTL: 300

# Generated on: $(date)
# Server IP: ${SERVER_IP}
EOF

    echo -e "${GREEN}✅ DNS records saved to dns-records.txt${NC}"
    echo -e "${BLUE}💡 Share this file with your DNS administrator${NC}"
}

# ===================================================================
# CLOUDFLARE API HELPER (Optional)
# ===================================================================
setup_cloudflare() {
    echo -e "${YELLOW}☁️ Cloudflare DNS Setup Helper${NC}"
    echo
    
    read -p "Enter your Cloudflare API Token: " CF_TOKEN
    read -p "Enter your Zone ID: " ZONE_ID
    read -p "Enter your domain (e.g., yourdomain.com): " BASE_DOMAIN
    
    SERVER_IP=$(curl -s https://ipinfo.io/ip)
    
    # Function to create DNS record
    create_dns_record() {
        local name=$1
        local ip=$2
        
        curl -X POST "https://api.cloudflare.com/client/v4/zones/${ZONE_ID}/dns_records" \
             -H "Authorization: Bearer ${CF_TOKEN}" \
             -H "Content-Type: application/json" \
             --data "{\"type\":\"A\",\"name\":\"${name}\",\"content\":\"${ip}\",\"ttl\":300}" \
             -s | jq '.'
    }
    
    echo -e "${BLUE}Creating DNS records...${NC}"
    
    # Create records
    create_dns_record "api.${BASE_DOMAIN}" "${SERVER_IP}"
    create_dns_record "staging.${BASE_DOMAIN}" "${SERVER_IP}"
    create_dns_record "konga.${BASE_DOMAIN}" "${SERVER_IP}"
    create_dns_record "monitoring.${BASE_DOMAIN}" "${SERVER_IP}"
    
    echo -e "${GREEN}✅ Cloudflare DNS records created${NC}"
}

# ===================================================================
# MAIN FUNCTION
# ===================================================================
case "${1:-help}" in
    "guide"|"instructions")
        show_dns_instructions
        ;;
    "check"|"verify")
        check_dns
        ;;
    "test")
        test_domains
        ;;
    "generate")
        generate_dns_records
        ;;
    "cloudflare")
        setup_cloudflare
        ;;
    *)
        echo -e "${BLUE}DNS Setup Tool for Trantech API${NC}"
        echo
        echo "Usage: $0 [command]"
        echo
        echo "Commands:"
        echo "  guide       - Show DNS setup instructions"
        echo "  check       - Verify DNS configuration"
        echo "  test        - Test domain accessibility"
        echo "  generate    - Generate DNS records file"
        echo "  cloudflare  - Setup via Cloudflare API"
        echo
        echo "Examples:"
        echo "  $0 guide           # Show setup instructions"
        echo "  $0 check           # Check if DNS is working"
        echo "  $0 generate        # Create DNS records file"
        ;;
esac