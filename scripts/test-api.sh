#!/bin/bash
# ===================================================================
# API Testing Suite for Trantech Bill Adv Send API
# Purpose: Comprehensive testing of all API endpoints
# ===================================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  API Testing Suite                    ${NC}"
echo -e "${BLUE}========================================${NC}"
echo

# Configuration
API_BASE_URL="${1:-http://localhost:8000}"
ADMIN_USERNAME="admin"
ADMIN_PASSWORD="Admin@2025"
ACCESS_TOKEN=""
TEST_RESULTS=()

# ===================================================================
# UTILITY FUNCTIONS
# ===================================================================

log_test() {
    local test_name="$1"
    local status="$2"
    local message="$3"
    
    if [ "$status" = "PASS" ]; then
        echo -e "${GREEN}✅ $test_name${NC}"
        TEST_RESULTS+=("✅ $test_name")
    else
        echo -e "${RED}❌ $test_name - $message${NC}"
        TEST_RESULTS+=("❌ $test_name - $message")
    fi
}

make_api_call() {
    local method="$1"
    local endpoint="$2"
    local data="$3"
    local auth_header="$4"
    
    local curl_cmd="curl -s -w \"HTTP_CODE:%{http_code}\" -X $method"
    
    if [ ! -z "$auth_header" ]; then
        curl_cmd="$curl_cmd -H \"Authorization: Bearer $ACCESS_TOKEN\""
    fi
    
    if [ ! -z "$data" ]; then
        curl_cmd="$curl_cmd -H \"Content-Type: application/json\" -d '$data'"
    fi
    
    curl_cmd="$curl_cmd \"$API_BASE_URL$endpoint\""
    
    eval $curl_cmd
}

# ===================================================================
# TEST FUNCTIONS
# ===================================================================

test_health_endpoint() {
    echo -e "${YELLOW}🏥 Testing Health Endpoint...${NC}"
    
    response=$(curl -s -w "HTTP_CODE:%{http_code}" "$API_BASE_URL/health")
    http_code=$(echo "$response" | grep -o "HTTP_CODE:[0-9]*" | cut -d: -f2)
    body=$(echo "$response" | sed 's/HTTP_CODE:[0-9]*$//')
    
    if [ "$http_code" = "200" ]; then
        log_test "Health Endpoint" "PASS"
        echo -e "${BLUE}   Response: $body${NC}"
    else
        log_test "Health Endpoint" "FAIL" "HTTP $http_code"
    fi
    echo
}

test_authentication() {
    echo -e "${YELLOW}🔐 Testing Authentication...${NC}"
    
    # Test login with correct credentials
    login_data="{\"username\":\"$ADMIN_USERNAME\",\"password\":\"$ADMIN_PASSWORD\"}"
    response=$(curl -s -w "HTTP_CODE:%{http_code}" -X POST \
        -H "Content-Type: application/json" \
        -d "$login_data" \
        "$API_BASE_URL/api/auth/login")
    
    http_code=$(echo "$response" | grep -o "HTTP_CODE:[0-9]*" | cut -d: -f2)
    body=$(echo "$response" | sed 's/HTTP_CODE:[0-9]*$//')
    
    if [ "$http_code" = "200" ]; then
        ACCESS_TOKEN=$(echo "$body" | jq -r '.accessToken' 2>/dev/null || echo "")
        if [ ! -z "$ACCESS_TOKEN" ] && [ "$ACCESS_TOKEN" != "null" ]; then
            log_test "Authentication Login" "PASS"
            echo -e "${BLUE}   Access token obtained${NC}"
        else
            log_test "Authentication Login" "FAIL" "No access token in response"
        fi
    else
        log_test "Authentication Login" "FAIL" "HTTP $http_code"
    fi
    
    # Test login with wrong credentials
    wrong_data="{\"username\":\"wrong\",\"password\":\"wrong\"}"
    response=$(curl -s -w "HTTP_CODE:%{http_code}" -X POST \
        -H "Content-Type: application/json" \
        -d "$wrong_data" \
        "$API_BASE_URL/api/auth/login")
    
    http_code=$(echo "$response" | grep -o "HTTP_CODE:[0-9]*" | cut -d: -f2)
    
    if [ "$http_code" = "401" ]; then
        log_test "Authentication Invalid Credentials" "PASS"
    else
        log_test "Authentication Invalid Credentials" "FAIL" "Expected 401, got $http_code"
    fi
    echo
}

test_bill_adv_send_endpoints() {
    echo -e "${YELLOW}📋 Testing Bill Adv Send Endpoints...${NC}"
    
    if [ -z "$ACCESS_TOKEN" ]; then
        log_test "Bill Adv Send Tests" "SKIP" "No access token available"
        return
    fi
    
    # Test GET all records
    response=$(curl -s -w "HTTP_CODE:%{http_code}" \
        -H "Authorization: Bearer $ACCESS_TOKEN" \
        "$API_BASE_URL/api/bill-adv-send")
    
    http_code=$(echo "$response" | grep -o "HTTP_CODE:[0-9]*" | cut -d: -f2)
    
    if [ "$http_code" = "200" ]; then
        log_test "GET All Records" "PASS"
    else
        log_test "GET All Records" "FAIL" "HTTP $http_code"
    fi
    
    # Test POST new record
    test_record="{
        \"dpe_bill_no\": \"TEST$(date +%s)\",
        \"box_sn\": \"TESTBOX$(date +%s)\",
        \"status\": \"PENDING\",
        \"remark\": \"API Test Record\"
    }"
    
    response=$(curl -s -w "HTTP_CODE:%{http_code}" -X POST \
        -H "Authorization: Bearer $ACCESS_TOKEN" \
        -H "Content-Type: application/json" \
        -d "$test_record" \
        "$API_BASE_URL/api/bill-adv-send")
    
    http_code=$(echo "$response" | grep -o "HTTP_CODE:[0-9]*" | cut -d: -f2)
    body=$(echo "$response" | sed 's/HTTP_CODE:[0-9]*$//')
    
    if [ "$http_code" = "201" ]; then
        log_test "POST New Record" "PASS"
        CREATED_ID=$(echo "$body" | jq -r '.id' 2>/dev/null || echo "")
        echo -e "${BLUE}   Created record ID: $CREATED_ID${NC}"
    else
        log_test "POST New Record" "FAIL" "HTTP $http_code"
    fi
    
    # Test unauthorized access
    response=$(curl -s -w "HTTP_CODE:%{http_code}" \
        "$API_BASE_URL/api/bill-adv-send")
    
    http_code=$(echo "$response" | grep -o "HTTP_CODE:[0-9]*" | cut -d: -f2)
    
    if [ "$http_code" = "401" ]; then
        log_test "Unauthorized Access Protection" "PASS"
    else
        log_test "Unauthorized Access Protection" "FAIL" "Expected 401, got $http_code"
    fi
    echo
}

test_specific_requirements() {
    echo -e "${YELLOW}⚙️ Testing Specific Requirements...${NC}"
    
    if [ -z "$ACCESS_TOKEN" ]; then
        log_test "Requirements Tests" "SKIP" "No access token available"
        return
    fi
    
    # Test Requirement 2: Update by bill number
    update_data="{
        \"dpe_bill_no\": \"ADV20251106001\",
        \"status\": \"UPDATED_BY_TEST\",
        \"res\": \"Test update\"
    }"
    
    response=$(curl -s -w "HTTP_CODE:%{http_code}" -X PATCH \
        -H "Authorization: Bearer $ACCESS_TOKEN" \
        -H "Content-Type: application/json" \
        -d "$update_data" \
        "$API_BASE_URL/api/bill-adv-send/update-by-billno")
    
    http_code=$(echo "$response" | grep -o "HTTP_CODE:[0-9]*" | cut -d: -f2)
    
    if [ "$http_code" = "200" ]; then
        log_test "Requirement 2: Update by Bill Number" "PASS"
    else
        log_test "Requirement 2: Update by Bill Number" "FAIL" "HTTP $http_code"
    fi
    
    # Test Requirement 4: Get by bill number
    response=$(curl -s -w "HTTP_CODE:%{http_code}" \
        -H "Authorization: Bearer $ACCESS_TOKEN" \
        "$API_BASE_URL/api/bill-adv-send/by-billno/ADV20251106001")
    
    http_code=$(echo "$response" | grep -o "HTTP_CODE:[0-9]*" | cut -d: -f2)
    
    if [ "$http_code" = "200" ]; then
        log_test "Requirement 4: Get by Bill Number" "PASS"
    else
        log_test "Requirement 4: Get by Bill Number" "FAIL" "HTTP $http_code"
    fi
    echo
}

test_rate_limiting() {
    echo -e "${YELLOW}🚦 Testing Rate Limiting...${NC}"
    
    # Send multiple requests quickly to test rate limiting
    rate_limit_hit=false
    for i in {1..15}; do
        response=$(curl -s -w "HTTP_CODE:%{http_code}" "$API_BASE_URL/health")
        http_code=$(echo "$response" | grep -o "HTTP_CODE:[0-9]*" | cut -d: -f2)
        
        if [ "$http_code" = "429" ]; then
            rate_limit_hit=true
            break
        fi
        sleep 0.1
    done
    
    if [ "$rate_limit_hit" = true ]; then
        log_test "Rate Limiting" "PASS"
    else
        log_test "Rate Limiting" "INFO" "Rate limit not triggered (may be normal)"
    fi
    echo
}

test_security_headers() {
    echo -e "${YELLOW}🛡️ Testing Security Headers...${NC}"
    
    headers=$(curl -s -I "$API_BASE_URL/health")
    
    # Check for security headers
    if echo "$headers" | grep -qi "x-powered-by.*express"; then
        log_test "X-Powered-By Header Removed" "FAIL" "Express header exposed"
    else
        log_test "X-Powered-By Header Removed" "PASS"
    fi
    
    if echo "$headers" | grep -qi "x-content-type-options"; then
        log_test "X-Content-Type-Options Header" "PASS"
    else
        log_test "X-Content-Type-Options Header" "FAIL" "Header missing"
    fi
    
    if echo "$headers" | grep -qi "x-frame-options"; then
        log_test "X-Frame-Options Header" "PASS"
    else
        log_test "X-Frame-Options Header" "FAIL" "Header missing"
    fi
    echo
}

test_performance() {
    echo -e "${YELLOW}⚡ Testing Performance...${NC}"
    
    # Test response time
    start_time=$(date +%s%N)
    response=$(curl -s "$API_BASE_URL/health")
    end_time=$(date +%s%N)
    
    response_time=$(( (end_time - start_time) / 1000000 )) # Convert to milliseconds
    
    if [ $response_time -lt 1000 ]; then
        log_test "Response Time (<1s)" "PASS"
        echo -e "${BLUE}   Response time: ${response_time}ms${NC}"
    elif [ $response_time -lt 2000 ]; then
        log_test "Response Time (<2s)" "WARNING" "${response_time}ms"
    else
        log_test "Response Time" "FAIL" "${response_time}ms (too slow)"
    fi
    echo
}

generate_test_report() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  TEST RESULTS SUMMARY                 ${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo
    
    total_tests=${#TEST_RESULTS[@]}
    passed_tests=$(printf '%s\n' "${TEST_RESULTS[@]}" | grep -c "✅" || echo "0")
    failed_tests=$(printf '%s\n' "${TEST_RESULTS[@]}" | grep -c "❌" || echo "0")
    
    echo -e "${BLUE}Total Tests: $total_tests${NC}"
    echo -e "${GREEN}Passed: $passed_tests${NC}"
    echo -e "${RED}Failed: $failed_tests${NC}"
    echo
    
    echo -e "${YELLOW}Detailed Results:${NC}"
    for result in "${TEST_RESULTS[@]}"; do
        echo "  $result"
    done
    echo
    
    # Generate report file
    cat > test-report.txt << EOF
API Testing Report
Generated: $(date)
API Base URL: $API_BASE_URL

Summary:
- Total Tests: $total_tests
- Passed: $passed_tests  
- Failed: $failed_tests

Detailed Results:
$(printf '%s\n' "${TEST_RESULTS[@]}")
EOF

    echo -e "${GREEN}✅ Test report saved to test-report.txt${NC}"
    
    if [ $failed_tests -eq 0 ]; then
        echo -e "${GREEN}🎉 All tests passed! API is ready for production.${NC}"
    else
        echo -e "${RED}⚠️ Some tests failed. Please review and fix issues.${NC}"
    fi
}

# ===================================================================
# MAIN FUNCTION
# ===================================================================

run_all_tests() {
    echo -e "${BLUE}🚀 Running comprehensive API tests...${NC}"
    echo -e "${BLUE}API Base URL: $API_BASE_URL${NC}"
    echo
    
    test_health_endpoint
    test_authentication
    test_bill_adv_send_endpoints
    test_specific_requirements
    test_rate_limiting
    test_security_headers
    test_performance
    
    generate_test_report
}

case "${1:-all}" in
    "all")
        run_all_tests
        ;;
    "health")
        test_health_endpoint
        ;;
    "auth")
        test_authentication
        ;;
    "api")
        test_bill_adv_send_endpoints
        ;;
    "security")
        test_security_headers
        ;;
    "performance")
        test_performance
        ;;
    *)
        echo -e "${BLUE}API Testing Suite${NC}"
        echo
        echo "Usage: $0 [test_type] [api_base_url]"
        echo
        echo "Test Types:"
        echo "  all         - Run all tests (default)"
        echo "  health      - Test health endpoint"
        echo "  auth        - Test authentication"
        echo "  api         - Test API endpoints"
        echo "  security    - Test security headers"
        echo "  performance - Test response times"
        echo
        echo "Examples:"
        echo "  $0 all                           # Test localhost"
        echo "  $0 all https://api.yourdomain.com  # Test production"
        echo "  $0 auth http://localhost:8000       # Test auth only"
        ;;
esac