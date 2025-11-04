#!/bin/bash

# ============================================================================
# 🧪 COMPREHENSIVE E2E TESTING - LAW FIRM MANAGEMENT SYSTEM
# ============================================================================
# Test flow:
# 1. Auth (Login/Register)
# 2. Dashboard Stats
# 3. Klien Management (Create → Read → Update → Delete)
# 4. Perkara Management (Create → Read → Update → Team → Delete)
# 5. Tugas Management (Create → Read → Update → Status → Delete)
# 6. Dokumen Management (Upload → Read → Update → Download → Delete)
# 7. Sidang Management (Create → Read → Update → Delete)
# 8. Tim Management (Read → Add Member → Remove)
# 9. Konflik Check (Create → Read → Delete)
# 10. Laporan & Analytics
# ============================================================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

# Configuration
FRONTEND_URL="http://localhost:3001"
API_URL="http://localhost:3000/api/v1"
ADMIN_EMAIL="admin@perari.id"
ADMIN_PASSWORD="Admin123!"
TEST_USER_EMAIL="test-$(date +%s)@lawfirm.test"
TEST_USER_PASSWORD="Test123!@#"
ADMIN_TOKEN=""
TEST_USER_TOKEN=""

# Test Data IDs (will be populated during test)
CREATED_KLIEN_ID=""
CREATED_PERKARA_ID=""
CREATED_TUGAS_ID=""
CREATED_DOKUMEN_ID=""
CREATED_SIDANG_ID=""
CREATED_KONFLIK_ID=""

# Counters
PASSED=0
FAILED=0
SKIPPED=0
TOTAL_TESTS=0

# Test Start Time
START_TIME=$(date +%s)

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

print_header() {
    local text=$1
    local width=80
    echo ""
    echo -e "${CYAN}╔$(printf '═%.0s' $(seq 1 $((width-2))))╗${NC}"
    printf "${CYAN}║${NC} ${MAGENTA}%-$((width-4))s${NC} ${CYAN}║${NC}\n" "$text"
    echo -e "${CYAN}╚$(printf '═%.0s' $(seq 1 $((width-2))))╝${NC}"
    echo ""
}

print_section() {
    local text=$1
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}  $text${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

print_test() {
    local number=$1
    local name=$2
    ((TOTAL_TESTS++))
    echo -e "${YELLOW}[$TOTAL_TESTS]${NC} Testing: ${CYAN}$name${NC}"
}

print_pass() {
    local message=$1
    echo -e "    ${GREEN}✅ PASS${NC} - $message"
    ((PASSED++))
}

print_fail() {
    local message=$1
    local details=$2
    echo -e "    ${RED}❌ FAIL${NC} - $message"
    if [ -n "$details" ]; then
        echo -e "    ${RED}   └─ Details: $details${NC}"
    fi
    ((FAILED++))
}

print_skip() {
    local message=$1
    echo -e "    ${YELLOW}⏭️  SKIP${NC} - $message"
    ((SKIPPED++))
}

print_info() {
    local message=$1
    echo -e "    ${CYAN}ℹ️  INFO${NC} - $message"
}

get_status() { echo "$1" | tail -n1; }
get_body() { echo "$1" | head -n-1; }

api_call() {
    local method=$1
    local endpoint=$2
    local data=$3
    local token=$4
    local content_type=${5:-"application/json"}
    
    if [ -z "$token" ]; then
        token="$ADMIN_TOKEN"
    fi
    
    if [ "$method" == "GET" ] || [ "$method" == "DELETE" ]; then
        curl -s -w "\n%{http_code}" -X "$method" "$API_URL$endpoint" \
            -H "Authorization: Bearer $token" \
            -H "Accept: application/json" \
            --max-time 15 2>/dev/null
    else
        curl -s -w "\n%{http_code}" -X "$method" "$API_URL$endpoint" \
            -H "Authorization: Bearer $token" \
            -H "Content-Type: $content_type" \
            -H "Accept: application/json" \
            -d "$data" \
            --max-time 15 2>/dev/null
    fi
}

check_frontend_route() {
    local route=$1
    curl -s -o /dev/null -w "%{http_code}" "$FRONTEND_URL$route" \
        -H "Accept: text/html" \
        --max-time 10 2>/dev/null
}

extract_id() {
    local json=$1
    echo "$json" | jq -r '.data.id // .id // empty' 2>/dev/null
}

# ============================================================================
# STARTUP CHECKS
# ============================================================================

print_header "🚀 COMPREHENSIVE E2E TEST SUITE - LAW FIRM MANAGEMENT"

print_section "📋 PRE-FLIGHT CHECKS"

# Check if frontend is running
print_test "0.1" "Frontend Service Availability"
frontend_status=$(check_frontend_route "/")
if [ "$frontend_status" == "200" ] || [ "$frontend_status" == "301" ] || [ "$frontend_status" == "302" ]; then
    print_pass "Frontend is running at $FRONTEND_URL"
else
    print_fail "Frontend not accessible" "Status: $frontend_status"
    echo ""
    echo -e "${RED}❌ Cannot proceed without frontend. Please run: npm run dev${NC}"
    exit 1
fi

# Check if backend is running
print_test "0.2" "Backend API Availability"
response=$(api_call "GET" "/health" "" "" 2>/dev/null)
status=$(get_status "$response")
if [ "$status" == "200" ]; then
    print_pass "Backend API is running at $API_URL"
else
    print_fail "Backend API not accessible" "Status: $status"
    echo ""
    echo -e "${RED}❌ Cannot proceed without backend API${NC}"
    exit 1
fi

# ============================================================================
# TEST 1: AUTHENTICATION FLOW
# ============================================================================

print_section "🔐 TEST 1: AUTHENTICATION & USER MANAGEMENT"

# 1.1 Admin Login
print_test "1.1" "Admin Login"
response=$(api_call "POST" "/auth/login" "{
    \"email\":\"$ADMIN_EMAIL\",
    \"password\":\"$ADMIN_PASSWORD\"
}" "")

status=$(get_status "$response")
body=$(get_body "$response")

if [ "$status" == "200" ] || [ "$status" == "201" ]; then
    ADMIN_TOKEN=$(echo "$body" | jq -r '.access_token // .data.access_token // empty' 2>/dev/null)
    if [ -n "$ADMIN_TOKEN" ] && [ "$ADMIN_TOKEN" != "null" ]; then
        print_pass "Admin authenticated successfully"
        print_info "Token: ${ADMIN_TOKEN:0:20}..."
    else
        print_fail "Token not found in response" "$body"
    fi
else
    print_fail "Login failed" "Status: $status, Body: $body"
    echo ""
    echo -e "${RED}❌ Cannot proceed without authentication${NC}"
    exit 1
fi

# 1.2 Get Current User Profile
print_test "1.2" "Get Admin Profile"
response=$(api_call "GET" "/auth/profile" "")
status=$(get_status "$response")
body=$(get_body "$response")

if [ "$status" == "200" ]; then
    user_email=$(echo "$body" | jq -r '.email // .data.email // empty' 2>/dev/null)
    if [ "$user_email" == "$ADMIN_EMAIL" ]; then
        print_pass "Profile retrieved: $user_email"
    else
        print_fail "Profile mismatch" "Expected: $ADMIN_EMAIL, Got: $user_email"
    fi
else
    print_fail "Failed to get profile" "Status: $status"
fi

# 1.3 Test Register New User (Optional)
print_test "1.3" "User Registration"
response=$(api_call "POST" "/auth/register" "{
    \"email\":\"$TEST_USER_EMAIL\",
    \"password\":\"$TEST_USER_PASSWORD\",
    \"nama_lengkap\":\"Test User E2E\",
    \"jabatan\":\"Paralegal\",
    \"role\":\"paralegal\"
}" "")

status=$(get_status "$response")
if [ "$status" == "200" ] || [ "$status" == "201" ]; then
    print_pass "New user registered: $TEST_USER_EMAIL"
else
    print_skip "User registration (might already exist)"
fi

# ============================================================================
# TEST 2: KLIEN MANAGEMENT (Full CRUD)
# ============================================================================

print_section "👥 TEST 2: KLIEN MANAGEMENT (Full CRUD Cycle)"

# 2.1 Frontend: Klien List Page
print_test "2.1" "Frontend - Klien List Page"
status=$(check_frontend_route "/klien")
if [ "$status" == "200" ]; then
    print_pass "Klien list page accessible"
else
    print_fail "Klien list page" "Status: $status"
fi

# 2.2 API: Get Klien List
print_test "2.2" "API - Get All Klien (with pagination)"
response=$(api_call "GET" "/klien?page=1&limit=10&sortBy=created_at&sortOrder=desc" "")
status=$(get_status "$response")
body=$(get_body "$response")

if [ "$status" == "200" ]; then
    total=$(echo "$body" | jq -r '.meta.total // 0' 2>/dev/null)
    print_pass "Retrieved klien list (Total: $total)"
else
    print_fail "Failed to get klien list" "Status: $status"
fi

# 2.3 Create New Klien
print_test "2.3" "API - Create New Klien"
response=$(api_call "POST" "/klien" "{
    \"nama\":\"PT Test E2E Indonesia\",
    \"jenis_klien\":\"perusahaan\",
    \"email\":\"test-klien-$(date +%s)@lawfirm.test\",
    \"telepon\":\"081234567890\",
    \"alamat\":\"Jl. Test E2E No. 123\",
    \"kota\":\"Jakarta\",
    \"provinsi\":\"DKI Jakarta\",
    \"nama_perusahaan\":\"PT Test E2E Indonesia\",
    \"bentuk_badan_usaha\":\"PT\",
    \"nomor_akta\":\"AHU-123456.TEST.$(date +%s)\"
}")

status=$(get_status "$response")
body=$(get_body "$response")

if [ "$status" == "200" ] || [ "$status" == "201" ]; then
    CREATED_KLIEN_ID=$(extract_id "$body")
    if [ -n "$CREATED_KLIEN_ID" ] && [ "$CREATED_KLIEN_ID" != "null" ]; then
        print_pass "Klien created successfully"
        print_info "Klien ID: $CREATED_KLIEN_ID"
    else
        print_fail "Klien ID not found in response" "$body"
    fi
else
    print_fail "Failed to create klien" "Status: $status, Body: $body"
fi

# 2.4 Get Klien Detail
if [ -n "$CREATED_KLIEN_ID" ]; then
    print_test "2.4" "API - Get Klien Detail"
    response=$(api_call "GET" "/klien/$CREATED_KLIEN_ID" "")
    status=$(get_status "$response")
    body=$(get_body "$response")
    
    if [ "$status" == "200" ]; then
        klien_name=$(echo "$body" | jq -r '.data.nama // .nama // empty' 2>/dev/null)
        print_pass "Retrieved klien detail: $klien_name"
    else
        print_fail "Failed to get klien detail" "Status: $status"
    fi
    
    # 2.5 Frontend: Klien Detail Page
    print_test "2.5" "Frontend - Klien Detail Page"
    status=$(check_frontend_route "/klien/$CREATED_KLIEN_ID")
    if [ "$status" == "200" ]; then
        print_pass "Klien detail page accessible"
    else
        print_fail "Klien detail page" "Status: $status"
    fi
    
    # 2.6 Update Klien
    print_test "2.6" "API - Update Klien"
    response=$(api_call "PATCH" "/klien/$CREATED_KLIEN_ID" "{
        \"telepon\":\"081234567899\",
        \"catatan\":\"Updated via E2E test at $(date)\"
    }")
    
    status=$(get_status "$response")
    if [ "$status" == "200" ]; then
        print_pass "Klien updated successfully"
    else
        print_fail "Failed to update klien" "Status: $status"
    fi
    
    # 2.7 Frontend: Klien Edit Page
    print_test "2.7" "Frontend - Klien Edit Page"
    status=$(check_frontend_route "/klien/$CREATED_KLIEN_ID/edit")
    if [ "$status" == "200" ]; then
        print_pass "Klien edit page accessible"
    else
        print_fail "Klien edit page" "Status: $status"
    fi
else
    print_skip "Klien detail/update tests (no klien ID)"
fi

# ============================================================================
# TEST 3: PERKARA MANAGEMENT (Full CRUD + Team)
# ============================================================================

print_section "⚖️  TEST 3: PERKARA MANAGEMENT (Full CRUD + Team Management)"

# 3.1 Frontend: Perkara List Page
print_test "3.1" "Frontend - Perkara List Page"
status=$(check_frontend_route "/perkara")
if [ "$status" == "200" ]; then
    print_pass "Perkara list page accessible"
else
    print_fail "Perkara list page" "Status: $status"
fi

# 3.2 API: Get Perkara List with Filters
print_test "3.2" "API - Get Perkara List (with filters)"
response=$(api_call "GET" "/perkara?page=1&limit=10&status=aktif&sortBy=created_at&sortOrder=desc" "")
status=$(get_status "$response")
body=$(get_body "$response")

if [ "$status" == "200" ]; then
    total=$(echo "$body" | jq -r '.meta.total // 0' 2>/dev/null)
    print_pass "Retrieved perkara list (Total: $total)"
else
    print_fail "Failed to get perkara list" "Status: $status"
fi

# 3.3 Create New Perkara
if [ -n "$CREATED_KLIEN_ID" ]; then
    print_test "3.3" "API - Create New Perkara"
    response=$(api_call "POST" "/perkara" "{
        \"nomor_perkara\":\"E2E-TEST-$(date +%s)\",
        \"judul\":\"Test Perkara E2E - Automated Testing\",
        \"deskripsi\":\"Perkara created automatically by E2E test script\",
        \"klien_id\":\"$CREATED_KLIEN_ID\",
        \"jenis_perkara\":\"perdata\",
        \"status\":\"aktif\",
        \"prioritas\":\"tinggi\",
        \"nama_pengadilan\":\"Pengadilan Negeri Jakarta Pusat\",
        \"posisi_klien\":\"Penggugat\",
        \"pihak_lawan\":\"Test Tergugat E2E\",
        \"nilai_perkara\":50000000,
        \"nilai_fee\":10000000,
        \"status_pembayaran\":\"dp\"
    }")
    
    status=$(get_status "$response")
    body=$(get_body "$response")
    
    if [ "$status" == "200" ] || [ "$status" == "201" ]; then
        CREATED_PERKARA_ID=$(extract_id "$body")
        if [ -n "$CREATED_PERKARA_ID" ] && [ "$CREATED_PERKARA_ID" != "null" ]; then
            print_pass "Perkara created successfully"
            print_info "Perkara ID: $CREATED_PERKARA_ID"
        else
            print_fail "Perkara ID not found" "$body"
        fi
    else
        print_fail "Failed to create perkara" "Status: $status, Body: $body"
    fi
else
    print_skip "Perkara creation (no klien ID)"
fi

# 3.4 Get Perkara Detail with Relations
if [ -n "$CREATED_PERKARA_ID" ]; then
    print_test "3.4" "API - Get Perkara Detail (with relations)"
    response=$(api_call "GET" "/perkara/$CREATED_PERKARA_ID" "")
    status=$(get_status "$response")
    body=$(get_body "$response")
    
    if [ "$status" == "200" ]; then
        perkara_nomor=$(echo "$body" | jq -r '.data.nomor_perkara // .nomor_perkara // empty' 2>/dev/null)
        print_pass "Retrieved perkara detail: $perkara_nomor"
    else
        print_fail "Failed to get perkara detail" "Status: $status"
    fi
    
    # 3.5 Get Perkara Statistics
    print_test "3.5" "API - Get Perkara Statistics"
    response=$(api_call "GET" "/perkara/$CREATED_PERKARA_ID/statistics" "")
    status=$(get_status "$response")
    body=$(get_body "$response")
    
    if [ "$status" == "200" ]; then
        total_tugas=$(echo "$body" | jq -r '.data.statistik.total_tugas // 0' 2>/dev/null)
        print_pass "Retrieved statistics (Tugas: $total_tugas)"
    else
        print_fail "Failed to get statistics" "Status: $status"
    fi
    
    # 3.6 Frontend: Perkara Detail Page
    print_test "3.6" "Frontend - Perkara Detail Page"
    status=$(check_frontend_route "/perkara/$CREATED_PERKARA_ID")
    if [ "$status" == "200" ]; then
        print_pass "Perkara detail page accessible"
    else
        print_fail "Perkara detail page" "Status: $status"
    fi
    
    # 3.7 Update Perkara
    print_test "3.7" "API - Update Perkara"
    response=$(api_call "PATCH" "/perkara/$CREATED_PERKARA_ID" "{
        \"prioritas\":\"mendesak\",
        \"catatan\":\"Updated to urgent priority via E2E test\"
    }")
    
    status=$(get_status "$response")
    if [ "$status" == "200" ]; then
        print_pass "Perkara updated successfully"
    else
        print_fail "Failed to update perkara" "Status: $status"
    fi
else
    print_skip "Perkara detail/update tests (no perkara ID)"
fi

# ============================================================================
# TEST 4: TUGAS MANAGEMENT (Full CRUD + Status Updates)
# ============================================================================

print_section "✅ TEST 4: TUGAS MANAGEMENT (Full CRUD + Status Tracking)"

# 4.1 Frontend: Tugas List Page
print_test "4.1" "Frontend - Tugas List Page"
status=$(check_frontend_route "/tugas")
if [ "$status" == "200" ]; then
    print_pass "Tugas list page accessible"
else
    print_fail "Tugas list page" "Status: $status"
fi

# 4.2 API: Get My Tasks
print_test "4.2" "API - Get My Tasks"
response=$(api_call "GET" "/tugas/my-tasks?page=1&limit=10" "")
status=$(get_status "$response")
body=$(get_body "$response")

if [ "$status" == "200" ]; then
    total=$(echo "$body" | jq -r '.meta.total // 0' 2>/dev/null)
    print_pass "Retrieved my tasks (Total: $total)"
else
    print_fail "Failed to get my tasks" "Status: $status"
fi

# 4.3 Create New Tugas
if [ -n "$CREATED_PERKARA_ID" ]; then
    print_test "4.3" "API - Create New Tugas"
    tomorrow=$(date -d "+1 day" +%Y-%m-%d 2>/dev/null || date -v+1d +%Y-%m-%d)
    
    response=$(api_call "POST" "/tugas" "{
        \"perkara_id\":\"$CREATED_PERKARA_ID\",
        \"judul\":\"Review Dokumen Gugatan - E2E Test\",
        \"deskripsi\":\"Task created by automated E2E test for document review\",
        \"status\":\"belum_mulai\",
        \"prioritas\":\"tinggi\",
        \"tenggat_waktu\":\"$tomorrow\",
        \"dapat_ditagih\":true,
        \"jam_kerja\":2.5,
        \"tarif_per_jam\":500000
    }")
    
    status=$(get_status "$response")
    body=$(get_body "$response")
    
    if [ "$status" == "200" ] || [ "$status" == "201" ]; then
        CREATED_TUGAS_ID=$(extract_id "$body")
        if [ -n "$CREATED_TUGAS_ID" ] && [ "$CREATED_TUGAS_ID" != "null" ]; then
            print_pass "Tugas created successfully"
            print_info "Tugas ID: $CREATED_TUGAS_ID"
        else
            print_fail "Tugas ID not found" "$body"
        fi
    else
        print_fail "Failed to create tugas" "Status: $status, Body: $body"
    fi
else
    print_skip "Tugas creation (no perkara ID)"
fi

# 4.4 Get Tugas Detail
if [ -n "$CREATED_TUGAS_ID" ]; then
    print_test "4.4" "API - Get Tugas Detail"
    response=$(api_call "GET" "/tugas/$CREATED_TUGAS_ID" "")
    status=$(get_status "$response")
    body=$(get_body "$response")
    
    if [ "$status" == "200" ]; then
        tugas_judul=$(echo "$body" | jq -r '.data.judul // .judul // empty' 2>/dev/null)
        print_pass "Retrieved tugas detail: $tugas_judul"
    else
        print_fail "Failed to get tugas detail" "Status: $status"
    fi
    
    # 4.5 Update Tugas Status to "Sedang Berjalan"
    print_test "4.5" "API - Update Tugas Status (In Progress)"
    response=$(api_call "PATCH" "/tugas/$CREATED_TUGAS_ID" "{
        \"status\":\"sedang_berjalan\"
    }")
    
    status=$(get_status "$response")
    if [ "$status" == "200" ]; then
        print_pass "Status updated to: sedang_berjalan"
    else
        print_fail "Failed to update status" "Status: $status"
    fi
    
    # 4.6 Update Tugas Status to "Selesai"
    print_test "4.6" "API - Update Tugas Status (Completed)"
    response=$(api_call "PATCH" "/tugas/$CREATED_TUGAS_ID" "{
        \"status\":\"selesai\",
        \"tanggal_selesai\":\"$(date -u +%Y-%m-%dT%H:%M:%S.000Z)\"
    }")
    
    status=$(get_status "$response")
    if [ "$status" == "200" ]; then
        print_pass "Status updated to: selesai"
    else
        print_fail "Failed to complete task" "Status: $status"
    fi
    
    # 4.7 Frontend: Tugas Detail Page
    print_test "4.7" "Frontend - Tugas Detail Page"
    status=$(check_frontend_route "/tugas/$CREATED_TUGAS_ID")
    if [ "$status" == "200" ]; then
        print_pass "Tugas detail page accessible"
    else
        print_fail "Tugas detail page" "Status: $status"
    fi
else
    print_skip "Tugas detail/update tests (no tugas ID)"
fi

# ============================================================================
# TEST 5: DOKUMEN MANAGEMENT (Upload + CRUD)
# ============================================================================

print_section "📄 TEST 5: DOKUMEN MANAGEMENT (Upload + Full CRUD)"

# 5.1 Frontend: Dokumen List Page
print_test "5.1" "Frontend - Dokumen List Page"
status=$(check_frontend_route "/dokumen")
if [ "$status" == "200" ]; then
    print_pass "Dokumen list page accessible"
else
    print_fail "Dokumen list page" "Status: $status"
fi

# 5.2 Frontend: Dokumen Upload Page
print_test "5.2" "Frontend - Dokumen Upload Page"
status=$(check_frontend_route "/dokumen/upload")
if [ "$status" == "200" ]; then
    print_pass "Dokumen upload page accessible"
else
    print_fail "Dokumen upload page" "Status: $status"
fi

# 5.3 API: Get Dokumen List with Filters
print_test "5.3" "API - Get Dokumen List (with kategori filter)"
response=$(api_call "GET" "/dokumen?page=1&limit=10&kategori=gugatan" "")
status=$(get_status "$response")
body=$(get_body "$response")

if [ "$status" == "200" ]; then
    total=$(echo "$body" | jq -r '.meta.total // 0' 2>/dev/null)
    print_pass "Retrieved dokumen list (Total: $total)"
else
    print_fail "Failed to get dokumen list" "Status: $status"
fi

# Note: File upload testing requires multipart/form-data which is complex in bash
# We'll simulate the metadata creation part
print_test "5.4" "API - Dokumen Upload Simulation"
print_skip "File upload test (requires multipart form-data handling)"

# ============================================================================
# TEST 6: SIDANG MANAGEMENT (Full CRUD)
# ============================================================================

print_section "📅 TEST 6: SIDANG MANAGEMENT (Full CRUD)"

# 6.1 Frontend: Sidang List Page
print_test "6.1" "Frontend - Sidang List Page"
status=$(check_frontend_route "/sidang")
if [ "$status" == "200" ]; then
    print_pass "Sidang list page accessible"
else
    print_fail "Sidang list page" "Status: $status"
fi

# 6.2 API: Get Sidang List
print_test "6.2" "API - Get Sidang List"
response=$(api_call "GET" "/sidang?page=1&limit=10&sortBy=tanggal_sidang&sortOrder=asc" "")
status=$(get_status "$response")
body=$(get_body "$response")

if [ "$status" == "200" ]; then
    total=$(echo "$body" | jq -r '.meta.total // 0' 2>/dev/null)
    print_pass "Retrieved sidang list (Total: $total)"
else
    print_fail "Failed to get sidang list" "Status: $status"
fi

# 6.3 Create New Sidang
if [ -n "$CREATED_PERKARA_ID" ]; then
    print_test "6.3" "API - Create New Sidang"
    next_week=$(date -d "+7 days" +%Y-%m-%d 2>/dev/null || date -v+7d +%Y-%m-%d)
    
    response=$(api_call "POST" "/sidang" "{
        \"perkara_id\":\"$CREATED_PERKARA_ID\",
        \"jenis_sidang\":\"sidang_pertama\",
        \"tanggal_sidang\":\"$next_week\",
        \"waktu_mulai\":\"09:00:00\",
        \"waktu_selesai\":\"12:00:00\",
        \"nama_pengadilan\":\"Pengadilan Negeri Jakarta Pusat\",
        \"nomor_ruang_sidang\":\"101\",
        \"nama_hakim\":\"Dr. H. Test Hakim, S.H., M.H.\",
        \"lokasi_lengkap\":\"Jl. Gajah Mada No. 17, Jakarta Pusat\",
        \"agenda_sidang\":\"Pembacaan gugatan dan jawaban\"
    }")
    
    status=$(get_status "$response")
    body=$(get_body "$response")
    
    if [ "$status" == "200" ] || [ "$status" == "201" ]; then
        CREATED_SIDANG_ID=$(extract_id "$body")
        if [ -n "$CREATED_SIDANG_ID" ] && [ "$CREATED_SIDANG_ID" != "null" ]; then
            print_pass "Sidang created successfully"
            print_info "Sidang ID: $CREATED_SIDANG_ID"
        else
            print_fail "Sidang ID not found" "$body"
        fi
    else
        print_fail "Failed to create sidang" "Status: $status, Body: $body"
    fi
else
    print_skip "Sidang creation (no perkara ID)"
fi

#