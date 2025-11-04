#!/bin/bash

# ============================================================================
# FIRMA HUKUM CLIENT - COMPREHENSIVE FRONTEND TEST SUITE
# ============================================================================
# This is the main test runner that orchestrates all frontend tests
# ============================================================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

echo ""
echo -e "${MAGENTA}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${MAGENTA}║                                                                  ║${NC}"
echo -e "${MAGENTA}║      🎨 FIRMA HUKUM CLIENT - FULL FRONTEND TEST SUITE 🎨       ║${NC}"
echo -e "${MAGENTA}║                                                                  ║${NC}"
echo -e "${MAGENTA}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Configuration
FRONTEND_URL="http://localhost:3001"
API_URL="http://localhost:3000/api/v1"

# Check if frontend is running
echo -e "${CYAN}⏳ Checking frontend server status...${NC}"
frontend_status=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$FRONTEND_URL" 2>/dev/null)
if [ "$frontend_status" != "200" ] && [ "$frontend_status" != "301" ] && [ "$frontend_status" != "302" ]; then
    echo -e "${RED}❌ Frontend not running on $FRONTEND_URL${NC}"
    echo -e "${YELLOW}Please start the frontend first:${NC}"
    echo "   npm run dev"
    exit 1
fi
echo -e "${GREEN}✓ Frontend is running${NC}"

# Check if backend is running
echo -e "${CYAN}⏳ Checking backend API status...${NC}"
backend_status=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$API_URL/health" 2>/dev/null)
if [ "$backend_status" != "200" ]; then
    echo -e "${YELLOW}⚠️  Backend API not available (some tests may fail)${NC}"
else
    echo -e "${GREEN}✓ Backend API is running${NC}"
fi
echo ""

# Array to track results
declare -a test_results
declare -a test_names

# Function to run a test suite
run_test_suite() {
    local test_file=$1
    local test_name=$2
    
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}📋 Running: $test_name${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    if [ ! -f "$test_file" ]; then
        echo -e "${RED}❌ Test file not found: $test_file${NC}"
        test_results+=("SKIP")
        test_names+=("$test_name")
        return
    fi
    
    chmod +x "$test_file"
    
    if ./"$test_file"; then
        test_results+=("PASS")
        echo -e "${GREEN}✓ $test_name completed successfully${NC}"
    else
        test_results+=("FAIL")
        echo -e "${RED}✗ $test_name failed${NC}"
    fi
    
    test_names+=("$test_name")
    echo ""
}

# Record start time
start_time=$(date +%s)

# Run all test suites in order
run_test_suite "01-fe-routes-navigation.sh" "Routes & Navigation Tests"
run_test_suite "02-fe-auth-flow.sh" "Authentication Flow Tests"
run_test_suite "03-fe-crud-operations.sh" "CRUD Operations Tests"
run_test_suite "04-fe-integration.sh" "Integration & Analytics Tests"

# Calculate duration
end_time=$(date +%s)
duration=$((end_time - start_time))

# Print summary
echo ""
echo -e "${MAGENTA}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${MAGENTA}║                     📊 FINAL SUMMARY 📊                          ║${NC}"
echo -e "${MAGENTA}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""

total_suites=${#test_results[@]}
passed_suites=0
failed_suites=0
skipped_suites=0

for i in "${!test_results[@]}"; do
    result="${test_results[$i]}"
    name="${test_names[$i]}"
    
    case $result in
        PASS)
            echo -e "${GREEN}✓ PASSED${NC} - $name"
            ((passed_suites++))
            ;;
        FAIL)
            echo -e "${RED}✗ FAILED${NC} - $name"
            ((failed_suites++))
            ;;
        SKIP)
            echo -e "${YELLOW}⊘ SKIPPED${NC} - $name"
            ((skipped_suites++))
            ;;
    esac
done

echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}Total Test Suites: $total_suites${NC}"
echo -e "${GREEN}Passed: $passed_suites${NC}"
echo -e "${RED}Failed: $failed_suites${NC}"
echo -e "${YELLOW}Skipped: $skipped_suites${NC}"
echo -e "${CYAN}Duration: ${duration}s${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════${NC}"
echo ""

# Final result
if [ $failed_suites -eq 0 ] && [ $skipped_suites -eq 0 ]; then
    echo -e "${GREEN}╔══════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                                                                  ║${NC}"
    echo -e "${GREEN}║              🎉🎉🎉 ALL TESTS PASSED! 🎉🎉🎉                      ║${NC}"
    echo -e "${GREEN}║                                                                  ║${NC}"
    echo -e "${GREEN}║           Your Frontend is production-ready! 🚀                 ║${NC}"
    echo -e "${GREEN}║                                                                  ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════════════╝${NC}"
    exit 0
elif [ $failed_suites -eq 0 ]; then
    echo -e "${YELLOW}╔══════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${YELLOW}║              ⚠️  SOME TESTS WERE SKIPPED ⚠️                      ║${NC}"
    echo -e "${YELLOW}╚══════════════════════════════════════════════════════════════════╝${NC}"
    exit 0
else
    echo -e "${RED}╔══════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║                                                                  ║${NC}"
    echo -e "${RED}║              ❌ SOME TESTS FAILED ❌                              ║${NC}"
    echo -e "${RED}║                                                                  ║${NC}"
    echo -e "${RED}║          Please review the failed test suites above             ║${NC}"
    echo -e "${RED}║                                                                  ║${NC}"
    echo -e "${RED}╚══════════════════════════════════════════════════════════════════╝${NC}"
    exit 1
fi