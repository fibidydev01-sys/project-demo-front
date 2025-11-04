#!/bin/bash

# ============================================================================
# TEST 3: CRUD OPERATIONS (FIXED)
# ============================================================================
# Tests full CRUD cycle for all entities
# - Klien (Create → Read → Update → Delete)
# - Perkara (Create → Read → Update → Delete)
# - Tugas (Create → Read → Update → Delete)
# - Sidang (Create → Read → Update → Delete)
# - Konflik (Create → Read → Delete)
#
# FIX: 
# - Corrected print_result logic
# - Fixed konflik check validation (proper date format + required fields)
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

# Test Data IDs
KLIEN_ID=""
PERKARA_ID=""
TUGAS_ID=""
SIDANG_ID=""
KONFLIK_ID=""

PASSED=0
FAILED=0

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║          📝 TEST 3: CRUD OPERATIONS 📝                        ║"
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

extract_id() {
    local json=$1
    echo "$json" | jq -r '.data.id // .id // empty' 2>/dev/null
}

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
# KLIEN CRUD
# ============================================================================

echo "================================================"
echo "3.1 KLIEN CRUD OPERATIONS"
echo "================================================"
echo ""

# Create Klien
echo -e "${BLUE}3.1.1${NC} CREATE - Create new klien"
response=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/klien" \
    -H "Authorization: Bearer $ADMIN_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
        \"nama\":\"PT E2E Test Corp\",
        \"jenis_klien\":\"perusahaan\",
        \"email\":\"test-$(date +%s)@e2e.test\",
        \"telepon\":\"081234567890\",
        \"alamat\":\"Jl. Test No. 123\",
        \"kota\":\"Jakarta\"
    }" 2>/dev/null)

status=$(get_status "$response")
body=$(get_body "$response")

if print_result "Create klien" "201" "$status"; then
    KLIEN_ID=$(extract_id "$body")
    echo -e "    ${CYAN}ℹ️  Klien ID: $KLIEN_ID${NC}"
fi
echo ""

# Read Klien
if [ -n "$KLIEN_ID" ]; then
    echo -e "${BLUE}3.1.2${NC} READ - Get klien detail"
    response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/klien/$KLIEN_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Get klien detail" "200" "$status"
    
    # Test frontend route
    echo -e "${BLUE}3.1.3${NC} READ - Frontend klien detail page"
    route_status=$(check_route "/klien/$KLIEN_ID")
    print_result "Klien detail page" "200" "$route_status"
    echo ""
    
    # Update Klien
    echo -e "${BLUE}3.1.4${NC} UPDATE - Update klien"
    response=$(curl -s -w "\n%{http_code}" -X PATCH "$API_URL/klien/$KLIEN_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{\"telepon\":\"081234567899\"}" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Update klien" "200" "$status"
    
    # Test frontend edit page
    echo -e "${BLUE}3.1.5${NC} UPDATE - Frontend klien edit page"
    route_status=$(check_route "/klien/$KLIEN_ID/edit")
    print_result "Klien edit page" "200" "$route_status"
    echo ""
fi

# ============================================================================
# PERKARA CRUD
# ============================================================================

echo "================================================"
echo "3.2 PERKARA CRUD OPERATIONS"
echo "================================================"
echo ""

# Create Perkara
if [ -n "$KLIEN_ID" ]; then
    echo -e "${BLUE}3.2.1${NC} CREATE - Create new perkara"
    response=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/perkara" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{
            \"nomor_perkara\":\"E2E-$(date +%s)\",
            \"judul\":\"Test Perkara E2E\",
            \"klien_id\":\"$KLIEN_ID\",
            \"jenis_perkara\":\"perdata\",
            \"status\":\"aktif\",
            \"prioritas\":\"tinggi\",
            \"nama_pengadilan\":\"PN Jakarta Pusat\"
        }" 2>/dev/null)
    
    status=$(get_status "$response")
    body=$(get_body "$response")
    
    if print_result "Create perkara" "201" "$status"; then
        PERKARA_ID=$(extract_id "$body")
        echo -e "    ${CYAN}ℹ️  Perkara ID: $PERKARA_ID${NC}"
    fi
    echo ""
fi

# Read Perkara
if [ -n "$PERKARA_ID" ]; then
    echo -e "${BLUE}3.2.2${NC} READ - Get perkara detail"
    response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/perkara/$PERKARA_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Get perkara detail" "200" "$status"
    
    # Test frontend route
    echo -e "${BLUE}3.2.3${NC} READ - Frontend perkara detail page"
    route_status=$(check_route "/perkara/$PERKARA_ID")
    print_result "Perkara detail page" "200" "$route_status"
    echo ""
    
    # Update Perkara
    echo -e "${BLUE}3.2.4${NC} UPDATE - Update perkara"
    response=$(curl -s -w "\n%{http_code}" -X PATCH "$API_URL/perkara/$PERKARA_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{\"prioritas\":\"mendesak\"}" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Update perkara" "200" "$status"
    
    # Test frontend edit page
    echo -e "${BLUE}3.2.5${NC} UPDATE - Frontend perkara edit page"
    route_status=$(check_route "/perkara/$PERKARA_ID/edit")
    print_result "Perkara edit page" "200" "$route_status"
    echo ""
fi

# ============================================================================
# TUGAS CRUD
# ============================================================================

echo "================================================"
echo "3.3 TUGAS CRUD OPERATIONS"
echo "================================================"
echo ""

# Create Tugas
if [ -n "$PERKARA_ID" ]; then
    echo -e "${BLUE}3.3.1${NC} CREATE - Create new tugas"
    tomorrow=$(date -d "+1 day" +%Y-%m-%d 2>/dev/null || date -v+1d +%Y-%m-%d)
    
    response=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/tugas" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{
            \"perkara_id\":\"$PERKARA_ID\",
            \"judul\":\"Test Tugas E2E\",
            \"deskripsi\":\"Automated test task\",
            \"status\":\"belum_mulai\",
            \"prioritas\":\"tinggi\",
            \"tenggat_waktu\":\"${tomorrow}T23:59:59Z\"
        }" 2>/dev/null)
    
    status=$(get_status "$response")
    body=$(get_body "$response")
    
    if print_result "Create tugas" "201" "$status"; then
        TUGAS_ID=$(extract_id "$body")
        echo -e "    ${CYAN}ℹ️  Tugas ID: $TUGAS_ID${NC}"
    fi
    echo ""
fi

# Read Tugas
if [ -n "$TUGAS_ID" ]; then
    echo -e "${BLUE}3.3.2${NC} READ - Get tugas detail"
    response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/tugas/$TUGAS_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Get tugas detail" "200" "$status"
    
    # Test frontend route
    echo -e "${BLUE}3.3.3${NC} READ - Frontend tugas detail page"
    route_status=$(check_route "/tugas/$TUGAS_ID")
    print_result "Tugas detail page" "200" "$route_status"
    echo ""
    
    # Update Tugas Status
    echo -e "${BLUE}3.3.4${NC} UPDATE - Update tugas status"
    response=$(curl -s -w "\n%{http_code}" -X PATCH "$API_URL/tugas/$TUGAS_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{\"status\":\"sedang_berjalan\"}" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Update tugas status" "200" "$status"
    
    # Test frontend edit page
    echo -e "${BLUE}3.3.5${NC} UPDATE - Frontend tugas edit page"
    route_status=$(check_route "/tugas/$TUGAS_ID/edit")
    print_result "Tugas edit page" "200" "$route_status"
    echo ""
fi

# ============================================================================
# SIDANG CRUD
# ============================================================================

echo "================================================"
echo "3.4 SIDANG CRUD OPERATIONS"
echo "================================================"
echo ""

# Create Sidang
if [ -n "$PERKARA_ID" ]; then
    echo -e "${BLUE}3.4.1${NC} CREATE - Create new sidang"
    next_week=$(date -d "+7 days" +%Y-%m-%d 2>/dev/null || date -v+7d +%Y-%m-%d)
    
    response=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/sidang" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{
            \"perkara_id\":\"$PERKARA_ID\",
            \"jenis_sidang\":\"sidang_pertama\",
            \"tanggal_sidang\":\"${next_week}T09:00:00Z\",
            \"nama_pengadilan\":\"PN Jakarta Pusat\"
        }" 2>/dev/null)
    
    status=$(get_status "$response")
    body=$(get_body "$response")
    
    if print_result "Create sidang" "201" "$status"; then
        SIDANG_ID=$(extract_id "$body")
        echo -e "    ${CYAN}ℹ️  Sidang ID: $SIDANG_ID${NC}"
    fi
    echo ""
fi

# Read Sidang
if [ -n "$SIDANG_ID" ]; then
    echo -e "${BLUE}3.4.2${NC} READ - Get sidang detail"
    response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/sidang/$SIDANG_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Get sidang detail" "200" "$status"
    
    # Test frontend route
    echo -e "${BLUE}3.4.3${NC} READ - Frontend sidang detail page"
    route_status=$(check_route "/sidang/$SIDANG_ID")
    print_result "Sidang detail page" "200" "$route_status"
    echo ""
    
    # Update Sidang
    echo -e "${BLUE}3.4.4${NC} UPDATE - Update sidang"
    response=$(curl -s -w "\n%{http_code}" -X PATCH "$API_URL/sidang/$SIDANG_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{\"agenda_sidang\":\"Updated agenda\"}" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Update sidang" "200" "$status"
    echo ""
fi

# ============================================================================
# KONFLIK CHECK (FIXED - SESUAI BACKEND DTO)
# ============================================================================

echo "================================================"
echo "3.5 KONFLIK CHECK OPERATIONS"
echo "================================================"
echo ""

# Create Konflik - FIXED to match backend DTO
if [ -n "$PERKARA_ID" ]; then  # ✅ Gunakan PERKARA_ID, bukan KLIEN_ID
    echo -e "${BLUE}3.5.1${NC} CREATE - Create konflik check"
    
    response=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/konflik" \
        -H "Authorization: Bearer $ADMIN_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{
            \"perkara_id\":\"$PERKARA_ID\",
            \"nama_klien\":\"PT E2E Test Corp\",
            \"pihak_lawan\":\"PT Lawan Test Corp\",
            \"ada_konflik\":false,
            \"detail_konflik\":\"Tidak ditemukan konflik kepentingan dalam pemeriksaan E2E\"
        }" 2>/dev/null)
    
    status=$(get_status "$response")
    body=$(get_body "$response")
    
    if print_result "Create konflik check" "201" "$status"; then
        KONFLIK_ID=$(extract_id "$body")
        echo -e "    ${CYAN}ℹ️  Konflik ID: $KONFLIK_ID${NC}"
    else
        # Show error for debugging
        error_msg=$(echo "$body" | jq -r '.message // .error // empty' 2>/dev/null)
        if [ -n "$error_msg" ]; then
            echo -e "    ${YELLOW}ℹ️  Error: $error_msg${NC}"
        fi
    fi
    echo ""
    
    # Read Konflik
    if [ -n "$KONFLIK_ID" ]; then
        echo -e "${BLUE}3.5.2${NC} READ - Get konflik detail"
        response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/konflik/$KONFLIK_ID" \
            -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
        
        status=$(get_status "$response")
        print_result "Get konflik detail" "200" "$status"
        
        echo -e "${BLUE}3.5.3${NC} READ - Get konflik list"
        response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/konflik?page=1&limit=10" \
            -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
        
        status=$(get_status "$response")
        print_result "Get konflik list" "200" "$status"
        echo ""
    fi
fi

# ============================================================================
# CLEANUP (DELETE OPERATIONS)
# ============================================================================

echo "================================================"
echo "3.6 CLEANUP - DELETE OPERATIONS"
echo "================================================"
echo ""

# Delete in reverse order (child to parent)

if [ -n "$KONFLIK_ID" ]; then
    echo -e "${BLUE}3.6.1${NC} DELETE - Delete konflik"
    response=$(curl -s -w "\n%{http_code}" -X DELETE "$API_URL/konflik/$KONFLIK_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Delete konflik" "200" "$status"
fi

if [ -n "$SIDANG_ID" ]; then
    echo -e "${BLUE}3.6.2${NC} DELETE - Delete sidang"
    response=$(curl -s -w "\n%{http_code}" -X DELETE "$API_URL/sidang/$SIDANG_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Delete sidang" "200" "$status"
fi

if [ -n "$TUGAS_ID" ]; then
    echo -e "${BLUE}3.6.3${NC} DELETE - Delete tugas"
    response=$(curl -s -w "\n%{http_code}" -X DELETE "$API_URL/tugas/$TUGAS_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Delete tugas" "200" "$status"
fi

if [ -n "$PERKARA_ID" ]; then
    echo -e "${BLUE}3.6.4${NC} DELETE - Delete perkara"
    response=$(curl -s -w "\n%{http_code}" -X DELETE "$API_URL/perkara/$PERKARA_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Delete perkara" "200" "$status"
fi

if [ -n "$KLIEN_ID" ]; then
    echo -e "${BLUE}3.6.5${NC} DELETE - Delete klien"
    response=$(curl -s -w "\n%{http_code}" -X DELETE "$API_URL/klien/$KLIEN_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Delete klien" "200" "$status"
    
    # Verify deletion
    echo -e "${BLUE}3.6.6${NC} VERIFY - Deleted klien returns 404"
    response=$(curl -s -w "\n%{http_code}" -X GET "$API_URL/klien/$KLIEN_ID" \
        -H "Authorization: Bearer $ADMIN_TOKEN" 2>/dev/null)
    
    status=$(get_status "$response")
    print_result "Verify klien deleted" "404" "$status"
fi

echo ""

echo "================================================"
echo "📊 TEST 3 SUMMARY"
echo "================================================"
TOTAL=$((PASSED + FAILED))
echo ""
echo -e "Total CRUD Tests: ${CYAN}$TOTAL${NC}"
echo -e "Passed:           ${GREEN}$PASSED${NC}"
echo -e "Failed:           ${RED}$FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ All CRUD tests passed!${NC}"
    exit 0
else
    echo -e "${RED}❌ Some CRUD tests failed${NC}"
    exit 1
fi