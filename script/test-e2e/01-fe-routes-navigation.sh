#!/bin/bash

# ============================================================================
# TEST 1: ROUTES & NAVIGATION (FIXED)
# ============================================================================
# Tests all frontend routes for accessibility
# - Public routes (landing, login, register)
# - Dashboard routes
# - CRUD pages (list, detail, edit, create)
# - 404 handling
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

FRONTEND_URL="http://localhost:3001"
PASSED=0
FAILED=0

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║          🗺️  TEST 1: ROUTES & NAVIGATION 🗺️                  ║"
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
        # Multiple accepted values (e.g., "200/201" or "2xx/3xx")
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

# ============================================================================
# Helper function to check route accessibility
# ============================================================================
check_route() {
    local route=$1
    local description=$2
    
    response=$(curl -s -o /dev/null -w "%{http_code}" "$FRONTEND_URL$route" \
        -H "Accept: text/html" \
        --max-time 10 2>/dev/null)
    
    # Accept 200, 301, 302, 307 as success
    if [ "$response" == "200" ] || [ "$response" == "301" ] || \
       [ "$response" == "302" ] || [ "$response" == "307" ]; then
        print_result "$description" "2xx/3xx" "$response"
        return 0
    else
        print_result "$description" "2xx/3xx" "$response"
        return 1
    fi
}

echo "================================================"
echo "1.1 PUBLIC ROUTES"
echo "================================================"
echo ""

check_route "/" "Landing page"
check_route "/login" "Login page"
check_route "/register" "Register page"
echo ""

echo "================================================"
echo "1.2 DASHBOARD & MAIN NAVIGATION"
echo "================================================"
echo ""

check_route "/pengaturan" "Dashboard - Pengaturan"
check_route "/laporan" "Dashboard - Laporan"
check_route "/laporan/aktivitas" "Dashboard - Laporan Aktivitas"
echo ""

echo "================================================"
echo "1.3 KLIEN ROUTES"
echo "================================================"
echo ""

check_route "/klien" "Klien - List page"
check_route "/klien/baru" "Klien - Create page"
# Dynamic routes will be tested with real IDs in CRUD tests
echo ""

echo "================================================"
echo "1.4 PERKARA ROUTES"
echo "================================================"
echo ""

check_route "/perkara" "Perkara - List page"
check_route "/perkara/baru" "Perkara - Create page"
echo ""

echo "================================================"
echo "1.5 TUGAS ROUTES"
echo "================================================"
echo ""

check_route "/tugas" "Tugas - List page"
check_route "/tugas/baru" "Tugas - Create page"
echo ""

echo "================================================"
echo "1.6 DOKUMEN ROUTES"
echo "================================================"
echo ""

check_route "/dokumen" "Dokumen - List page"
check_route "/dokumen/upload" "Dokumen - Upload page"
echo ""

echo "================================================"
echo "1.7 SIDANG ROUTES"
echo "================================================"
echo ""

check_route "/sidang" "Sidang - List page"
check_route "/sidang/baru" "Sidang - Create page"
echo ""

echo "================================================"
echo "1.8 OTHER ROUTES"
echo "================================================"
echo ""

check_route "/konflik" "Konflik - List page"
check_route "/konflik/baru" "Konflik - Create page"
check_route "/tim" "Tim - List page"
echo ""

echo "================================================"
echo "1.9 ERROR HANDLING"
echo "================================================"
echo ""

# Test 404 page
response=$(curl -s -o /dev/null -w "%{http_code}" "$FRONTEND_URL/non-existent-route-12345" \
    -H "Accept: text/html" \
    --max-time 10 2>/dev/null)

# 404 or 200 (if custom 404 page is rendered) both acceptable
if [ "$response" == "200" ] || [ "$response" == "404" ]; then
    print_result "404 page handling" "200/404" "$response"
else
    print_result "404 page handling" "200/404" "$response"
fi
echo ""

# Test 403 page
check_route "/403" "403 Forbidden page"
echo ""

echo "================================================"
echo "📊 TEST 1 SUMMARY"
echo "================================================"
TOTAL=$((PASSED + FAILED))
echo ""
echo -e "Total Routes Tested: ${CYAN}$TOTAL${NC}"
echo -e "Passed:              ${GREEN}$PASSED${NC}"
echo -e "Failed:              ${RED}$FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ All route tests passed!${NC}"
    exit 0
else
    echo -e "${RED}❌ Some route tests failed${NC}"
    exit 1
fi