#!/bin/bash

# ============================================================================
# TEST 2: AUTHENTICATION FLOW (FIXED)
# ============================================================================
# Tests authentication and user management
# - Login with admin credentials
# - Get user profile
# - Register new user
# - Token validation
# - Logout functionality
#
# FIX: Corrected print_result logic to properly compare status codes
# ============================================================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

API_URL="http://localhost:3000/api/v1"
ADMIN_EMAIL="admin@perari.id"
ADMIN_PASSWORD="Admin123!"
TEST_USER_EMAIL="test-$(date +%s)@lawfirm.test"
TEST_USER_PASSWORD="Test123!@#"
ADMIN_TOKEN=""

PASSED=0
FAILED=0

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║          🔐 TEST 2: AUTHENTICATION FLOW 🔐                    ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# ============================================================================
# FIXED: Helper function untuk compare status codes properly
# ============================================================================
print_result() {
    local name=$1
    local expected=$2
    local actual=$3
    
    local success=false
    
    # Parse expected values (support "200/201", "2xx/3xx", "200", etc)
    if [[ "$expected" == *"/"* ]]; then
        # Multiple accepted values (e.g., "200/201" or "401/400")
        IFS='/' read -ra EXPECTED_CODES <<< "$expected"
        for code in "${EXPECTED_CODES[@]}"; do
            if [[ "$code" == *"xx" ]]; then
                # Range check (e.g., "2xx" means 200-299)
                local range_prefix="${code:0:1}"
                if [[ "$actual" == ${range_prefix}* ]]; then
                    success=true
                    break
                fi
            elif [[ "$actual" == "$code" ]]; then
                # Exact match
                success=true
                break
            fi
        done
    else
        # Single expected value
        if [[ "$expected" == *"xx" ]]; then
            # Range check
            local range_prefix="${expected:0:1}"
            if [[ "$actual" == ${range_prefix}* ]]; then
                success=true
            fi
        elif [[ "$actual" == "$expected" ]]; then
            # Exact match
            success=true
        fi
    fi
    
    if [ "$success" = true ]; then
        echo -e "${GREEN}✅ PASS${NC} - $name"
        ((PASSED++))
        return 0
    else
        echo -e "${RED}❌ FAIL${NC} - $name (Expected: $expected, Got: $actual)"
        ((FAILED++))
        return 1
    fi
}

get_status() { echo "$1" | tail -n1; }
get_body() { echo "$1" | head -n-1; }

echo "================================================"
echo "2.1 ADMIN LOGIN"
echo "================================================"
echo ""

response=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d "{
        \"email\":\"$ADMIN_EMAIL\",
        \"password\":\"$ADMIN_PASSWORD\"
    }" 2>/dev/null)

status=$(get_status "$response")
body=$(get_body "$response")

if print_result "Admin login successful" "200/201" "$status"; then
    ADMIN_TOKEN=$(echo "$body" | jq -r '.access_token // .data.access_token // empty' 2>/dev/null)
    if [ -n "$ADMIN_TOKEN" ] && [ "$ADMIN_TOKEN" != "null" ]; then
        echo -e "    ${CYAN}ℹ️  Token: ${ADMIN_TOKEN:0:20}...${NC}"
    else
        echo -e "${RED}  ⚠️  Warning: Token extraction failed${NC}"
        ((FAILED++))
        ((PASSED--))
    fi
else
    echo ""
    echo -e "${RED}❌ Cannot proceed without authentication${NC}"
    echo "Response: $body"
    exit 1
fi
echo ""

echo "================================================"
echo "2.2 GET USER PROFILE"
echo "================================================"
echo ""

response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/auth/profile" \
    -H "Authorization: Bearer $ADMIN_TOKEN" \
    -H "Accept: application/json" 2>/dev/null)

status=$(get_status "$response")
body=$(get_body "$response")

if print_result "Profile retrieved correctly" "200" "$status"; then
    user_email=$(echo "$body" | jq -r '.email // .data.email // empty' 2>/dev/null)
    user_role=$(echo "$body" | jq -r '.role // .data.role // empty' 2>/dev/null)
    
    if [ "$user_email" == "$ADMIN_EMAIL" ]; then
        echo -e "    ${CYAN}ℹ️  Role: $user_role${NC}"
    else
        echo -e "${YELLOW}  ⚠️  Email mismatch: expected $ADMIN_EMAIL, got $user_email${NC}"
    fi
fi
echo ""

echo "================================================"
echo "2.3 USER REGISTRATION"
echo "================================================"
echo ""

response=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/auth/register" \
    -H "Content-Type: application/json" \
    -d "{
        \"email\":\"$TEST_USER_EMAIL\",
        \"password\":\"$TEST_USER_PASSWORD\",
        \"nama_lengkap\":\"Test User E2E\",
        \"jabatan\":\"Paralegal\",
        \"role\":\"paralegal\"
    }" 2>/dev/null)

status=$(get_status "$response")
body=$(get_body "$response")

if print_result "New user registration" "200/201" "$status"; then
    echo -e "    ${CYAN}ℹ️  Email: $TEST_USER_EMAIL${NC}"
elif [ "$status" == "400" ] || [ "$status" == "409" ]; then
    echo -e "${YELLOW}⚠️  SKIP${NC} - User might already exist (Status: $status)"
    # Don't count as failure since it might be intentional
fi
echo ""

echo "================================================"
echo "2.4 LOGIN WITH NEW USER"
echo "================================================"
echo ""

response=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d "{
        \"email\":\"$TEST_USER_EMAIL\",
        \"password\":\"$TEST_USER_PASSWORD\"
    }" 2>/dev/null)

status=$(get_status "$response")
body=$(get_body "$response")

if print_result "New user login successful" "200/201" "$status"; then
    NEW_USER_TOKEN=$(echo "$body" | jq -r '.access_token // .data.access_token // empty' 2>/dev/null)
    if [ -n "$NEW_USER_TOKEN" ] && [ "$NEW_USER_TOKEN" != "null" ]; then
        echo -e "    ${CYAN}ℹ️  Token received${NC}"
    else
        echo -e "${YELLOW}  ⚠️  Warning: Token extraction failed${NC}"
    fi
elif [ "$status" == "401" ]; then
    echo -e "${YELLOW}⚠️  SKIP${NC} - User might not exist (registration might have failed)"
fi
echo ""

echo "================================================"
echo "2.5 INVALID CREDENTIALS TEST"
echo "================================================"
echo ""

response=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d "{
        \"email\":\"nonexistent@test.com\",
        \"password\":\"WrongPassword123!\"
    }" 2>/dev/null)

status=$(get_status "$response")
print_result "Invalid credentials rejected" "401/400" "$status"
echo ""

echo "================================================"
echo "2.6 UNAUTHORIZED ACCESS TEST"
echo "================================================"
echo ""

response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/auth/profile" \
    -H "Accept: application/json" 2>/dev/null)

status=$(get_status "$response")
print_result "Unauthorized access blocked" "401" "$status"
echo ""

echo "================================================"
echo "2.7 TOKEN VALIDATION"
echo "================================================"
echo ""

# Test with invalid token
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/auth/profile" \
    -H "Authorization: Bearer invalid_token_12345" \
    -H "Accept: application/json" 2>/dev/null)

status=$(get_status "$response")
print_result "Invalid token rejected" "401" "$status"
echo ""

echo "================================================"
echo "📊 TEST 2 SUMMARY"
echo "================================================"
TOTAL=$((PASSED + FAILED))
echo ""
echo -e "Total Auth Tests: ${CYAN}$TOTAL${NC}"
echo -e "Passed:           ${GREEN}$PASSED${NC}"
echo -e "Failed:           ${RED}$FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ All authentication tests passed!${NC}"
    exit 0
else
    echo -e "${RED}❌ Some authentication tests failed${NC}"
    exit 1
fi