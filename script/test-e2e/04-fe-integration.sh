#!/bin/bash

# ============================================================================
# TEST 4: INTEGRATION & ANALYTICS (FIXED)
# ============================================================================
# Tests dashboard, statistics, and advanced features
# - Dashboard stats
# - Chart data endpoints
# - Pagination & sorting
# - Search & filters
# - Team management
# - Dokumen list
# - Laporan pages
#
# FIX:
# - Corrected print_result logic
# - Fixed syntax error (missing closing brace)
# - Changed endpoint from /tim/users to /users (correct API endpoint)
# ============================================================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

FRONTEND_URL="http://localhost:3001"
API_URL="http://localhost:3000/api/v1"
ADMIN_EMAIL="admin@perari.id"
ADMIN_PASSWORD="Admin123!"
ADMIN_TOKEN=""

PASSED=0
FAILED=0

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║      📊 TEST 4: INTEGRATION & ANALYTICS 📊                    ║"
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
        # Multiple accepted values
        IFS='/' read -ra EXPECTED_CODES <<< "$expected"
        for code in "${EXPECTED_CODES[@]}"; do
            if [[ "$code" == *"xx" ]]; then
                # Range check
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

check_route() {
    local route=$1
    curl -s -o /dev/null -w "%{http_code}" "$FRONTEND_URL$route" \
        -H "Accept: text/html" \
        --max-time 10 2>/dev/null
}

# Login first
echo "================================================"
echo "SETUP: Authenticate Admin"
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

if [ "$status" == "200" ] || [ "$status" == "201" ]; then
    ADMIN_TOKEN=$(echo "$body" | jq -r '.access_token // .data.access_token // empty' 2>/dev/null)
    echo -e "${GREEN}✓ Admin authenticated${NC}"
else
    echo -e "${RED}✗ Failed to authenticate${NC}"
    exit 1
fi
echo ""

# ============================================================================
# DASHBOARD & STATISTICS
# ============================================================================

echo "================================================"
echo "4.1 DASHBOARD & STATISTICS"
echo "================================================"
echo ""

echo -e "${BLUE}4.1.1${NC} API - Get dashboard stats"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/dashboard/stats" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
body=$(get_body "$response")

if print_result "Dashboard stats API" "200" "$status"; then
    total_perkara=$(echo "$body" | jq -r '.data.total_perkara // 0' 2>/dev/null)
    echo -e "    ${CYAN}ℹ️  Total Perkara: $total_perkara${NC}"
fi
echo ""

echo -e "${BLUE}4.1.2${NC} API - Get my stats"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/dashboard/my-stats" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
print_result "My stats API" "200" "$status"
echo ""

echo -e "${BLUE}4.1.3${NC} API - Chart data: Perkara by jenis"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/dashboard/chart/perkara-by-jenis" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
print_result "Chart: Perkara by jenis" "200" "$status"
echo ""

echo -e "${BLUE}4.1.4${NC} API - Chart data: Perkara by status"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/dashboard/chart/perkara-by-status" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
print_result "Chart: Perkara by status" "200" "$status"
echo ""

# ============================================================================
# PAGINATION & SORTING
# ============================================================================

echo "================================================"
echo "4.2 PAGINATION & SORTING"
echo "================================================"
echo ""

echo -e "${BLUE}4.2.1${NC} API - Klien pagination (page 1)"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/klien?page=1&limit=5" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
body=$(get_body "$response")

if print_result "Klien pagination" "200" "$status"; then
    page=$(echo "$body" | jq -r '.meta.page // 0' 2>/dev/null)
    limit=$(echo "$body" | jq -r '.meta.limit // 0' 2>/dev/null)
    echo -e "    ${CYAN}ℹ️  Page: $page, Limit: $limit${NC}"
fi
echo ""

echo -e "${BLUE}4.2.2${NC} API - Perkara sorting (by created_at desc)"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/perkara?sortBy=created_at&sortOrder=desc" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
print_result "Perkara sorting" "200" "$status"
echo ""

echo -e "${BLUE}4.2.3${NC} API - Tugas sorting (by tenggat_waktu asc)"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/tugas?sortBy=tenggat_waktu&sortOrder=asc" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
print_result "Tugas sorting" "200" "$status"
echo ""

# ============================================================================
# SEARCH & FILTERS
# ============================================================================

echo "================================================"
echo "4.3 SEARCH & FILTERS"
echo "================================================"
echo ""

echo -e "${BLUE}4.3.1${NC} API - Klien search"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/klien?search=test" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
body=$(get_body "$response")

if print_result "Klien search" "200" "$status"; then
    total=$(echo "$body" | jq -r '.meta.total // 0' 2>/dev/null)
    echo -e "    ${CYAN}ℹ️  Results: $total${NC}"
fi
echo ""

echo -e "${BLUE}4.3.2${NC} API - Perkara filter by jenis"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/perkara?jenis_perkara=perdata" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
print_result "Perkara filter by jenis" "200" "$status"
echo ""

echo -e "${BLUE}4.3.3${NC} API - Perkara filter by status"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/perkara?status=aktif" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
print_result "Perkara filter by status" "200" "$status"
echo ""

echo -e "${BLUE}4.3.4${NC} API - Tugas filter by prioritas"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/tugas?prioritas=tinggi" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
print_result "Tugas filter by prioritas" "200" "$status"
echo ""

echo -e "${BLUE}4.3.5${NC} API - Dokumen filter by kategori"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/dokumen?kategori=gugatan" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
print_result "Dokumen filter by kategori" "200" "$status"
echo ""

# ============================================================================
# TEAM MANAGEMENT (FIXED ENDPOINT)
# ============================================================================

echo "================================================"
echo "4.4 TEAM MANAGEMENT"
echo "================================================"
echo ""

# FIXED: Changed from /tim/users to /users (correct endpoint)
echo -e "${BLUE}4.4.1${NC} API - Get all users (team list)"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/users?limit=100" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
body=$(get_body "$response")

if print_result "Get team users" "200" "$status"; then
    total=$(echo "$body" | jq -r '.meta.total // .data.length // 0' 2>/dev/null)
    echo -e "    ${CYAN}ℹ️  Total Users: $total${NC}"
fi
echo ""

echo -e "${BLUE}4.4.2${NC} Frontend - Tim list page"
route_status=$(check_route "/tim")
print_result "Tim list page" "200" "$route_status"
echo ""

# ============================================================================
# DOKUMEN MANAGEMENT
# ============================================================================

echo "================================================"
echo "4.5 DOKUMEN MANAGEMENT"
echo "================================================"
echo ""

echo -e "${BLUE}4.5.1${NC} API - Get dokumen list"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/dokumen?page=1&limit=10" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
body=$(get_body "$response")

if print_result "Get dokumen list" "200" "$status"; then
    total=$(echo "$body" | jq -r '.meta.total // 0' 2>/dev/null)
    echo -e "    ${CYAN}ℹ️  Total Dokumen: $total${NC}"
fi
echo ""

echo -e "${BLUE}4.5.2${NC} Frontend - Dokumen list page"
route_status=$(check_route "/dokumen")
print_result "Dokumen list page" "200" "$route_status"
echo ""

# ============================================================================
# SIDANG MANAGEMENT
# ============================================================================

echo "================================================"
echo "4.6 SIDANG MANAGEMENT"
echo "================================================"
echo ""

echo -e "${BLUE}4.6.1${NC} API - Get sidang list (sorted by date)"
response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/sidang?sortBy=tanggal_sidang&sortOrder=asc" \
    -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)

status=$(get_status "$response")
body=$(get_body "$response")

if print_result "Get sidang list" "200" "$status"; then
    total=$(echo "$body" | jq -r '.meta.total // 0' 2>/dev/null)
    echo -e "    ${CYAN}ℹ️  Total Sidang: $total${NC}"
fi
echo ""

echo -e "${BLUE}4.6.2${NC} Frontend - Sidang list page"
route_status=$(check_route "/sidang")
print_result "Sidang list page" "200" "$route_status"
echo ""

# ============================================================================
# LAPORAN & ANALYTICS (FIXED - Added closing section)
# ============================================================================

echo "================================================"
echo "4.7 LAPORAN & ANALYTICS"
echo "================================================"
echo ""

echo -e "${BLUE}4.7.1${NC} Frontend - Laporan main page"
route_status=$(check_route "/laporan")
print_result "Laporan main page" "200" "$route_status"
echo ""

echo -e "${BLUE}4.7.2${NC} Frontend - Laporan aktivitas page"
route_status=$(check_route "/laporan/aktivitas")
print_result "Laporan aktivitas page" "200" "$route_status"
echo ""

# ============================================================================
# FINAL SUMMARY
# ============================================================================

echo "================================================"
echo "📊 TEST 4 SUMMARY"
echo "================================================"
TOTAL=$((PASSED + FAILED))
echo ""
echo -e "Total Integration Tests: ${CYAN}$TOTAL${NC}"
echo -e "Passed:                  ${GREEN}$PASSED${NC}"
echo -e "Failed:                  ${RED}$FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ All integration tests passed!${NC}"
    exit 0
else
    echo -e "${RED}❌ Some integration tests failed${NC}"
    exit 1
fi