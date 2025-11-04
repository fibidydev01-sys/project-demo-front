# 🎨 Frontend Testing Suite - Law Firm Management System

Comprehensive frontend testing suite for the Law Firm Management System client application.

## 📋 Test Structure

The test suite is divided into **4 comprehensive test files**:

### 1. **01-fe-routes-navigation.sh** 🗺️
**Routes & Navigation Tests**
- Tests all public routes (landing, login, register)
- Tests all dashboard routes
- Tests CRUD pages (list, create, edit, detail)
- Tests error pages (404, 403)
- Validates route accessibility

**Coverage:**
- ✅ 30+ route tests
- ✅ Public & protected routes
- ✅ Dynamic routes with IDs
- ✅ Error handling pages

---

### 2. **02-fe-auth-flow.sh** 🔐
**Authentication Flow Tests**
- Admin login
- User registration
- Profile retrieval
- Token validation
- Invalid credentials handling
- Unauthorized access blocking

**Coverage:**
- ✅ 7+ authentication scenarios
- ✅ Token management
- ✅ Session validation
- ✅ Security checks

---

### 3. **03-fe-crud-operations.sh** 📝
**Full CRUD Operations Tests**
- **Klien**: Create → Read → Update → Delete
- **Perkara**: Create → Read → Update → Delete
- **Tugas**: Create → Read → Update → Delete
- **Sidang**: Create → Read → Update → Delete
- **Konflik**: Create → Read → Delete
- Tests both API endpoints and frontend routes

**Coverage:**
- ✅ 40+ CRUD operations
- ✅ Entity relationships
- ✅ Data validation
- ✅ Cleanup & deletion verification

---

### 4. **04-fe-integration.sh** 📊
**Integration & Analytics Tests**
- Dashboard statistics
- Chart data endpoints
- Pagination & sorting
- Search & filters
- Team management
- Reports & analytics
- Performance checks

**Coverage:**
- ✅ 50+ integration tests
- ✅ Advanced queries
- ✅ Multi-filter combinations
- ✅ Edge cases
- ✅ Performance monitoring

---

## 🚀 Quick Start

### Prerequisites

1. **Frontend running** on `http://localhost:3001`
   ```bash
   npm run dev
   ```

2. **Backend running** on `http://localhost:3000`
   ```bash
   cd ../server && npm run start:dev
   ```

3. **jq installed** (for JSON parsing)
   ```bash
   # Windows (Git Bash)
   Already included in Git for Windows
   
   # macOS
   brew install jq
   
   # Linux
   sudo apt-get install jq
   ```

4. **Database seeded** with admin user
   ```bash
   cd ../server && npx prisma db seed
   ```

---

## 🎯 Running Tests

### Run All Tests
```bash
# Make scripts executable
chmod +x *.sh

# Run complete test suite
./run-all-fe-tests.sh
```

### Run Individual Test Suites
```bash
# Test 1: Routes & Navigation
./01-fe-routes-navigation.sh

# Test 2: Authentication
./02-fe-auth-flow.sh

# Test 3: CRUD Operations
./03-fe-crud-operations.sh

# Test 4: Integration & Analytics
./04-fe-integration.sh
```

---

## 📊 Expected Output

### Successful Test Run
```
╔══════════════════════════════════════════════════════════════════╗
║      🎨 FIRMA HUKUM CLIENT - FULL FRONTEND TEST SUITE 🎨       ║
╚══════════════════════════════════════════════════════════════════╝

⏳ Checking frontend server status...
✓ Frontend is running
⏳ Checking backend API status...
✓ Backend API is running

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋 Running: Routes & Navigation Tests
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

...tests...
✓ Routes & Navigation Tests completed successfully

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋 Running: Authentication Flow Tests
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

...tests...
✓ Authentication Flow Tests completed successfully

╔══════════════════════════════════════════════════════════════════╗
║                     📊 FINAL SUMMARY 📊                          ║
╚══════════════════════════════════════════════════════════════════╝

✓ PASSED - Routes & Navigation Tests
✓ PASSED - Authentication Flow Tests
✓ PASSED - CRUD Operations Tests
✓ PASSED - Integration & Analytics Tests

═══════════════════════════════════════════════════════════════════
Total Test Suites: 4
Passed: 4
Failed: 0
Skipped: 0
Duration: 45s
═══════════════════════════════════════════════════════════════════

╔══════════════════════════════════════════════════════════════════╗
║                                                                  ║
║              🎉🎉🎉 ALL TESTS PASSED! 🎉🎉🎉                      ║
║                                                                  ║
║           Your Frontend is production-ready! 🚀                 ║
║                                                                  ║
╚══════════════════════════════════════════════════════════════════╝
```

---

## 🔍 Test Details

### Test Coverage Summary

| Test Suite | Tests | API | Frontend | Description |
|------------|-------|-----|----------|-------------|
| Routes & Navigation | ~30 | ❌ | ✅ | All routes accessible |
| Authentication | ~10 | ✅ | ✅ | Login, register, tokens |
| CRUD Operations | ~40 | ✅ | ✅ | Full CRUD cycle |
| Integration | ~50 | ✅ | ✅ | Analytics, filters, performance |
| **TOTAL** | **~130** | ✅ | ✅ | Comprehensive coverage |

---

## 🐛 Troubleshooting

### Frontend Not Running
```bash
Error: ❌ Frontend not running on http://localhost:3001
Solution: npm run dev
```

### Backend Not Available
```bash
Warning: ⚠️  Backend API not available (some tests may fail)
Solution: cd ../server && npm run start:dev
```

### Authentication Failed
```bash
Error: ✗ Failed to authenticate
Possible causes:
1. Database not seeded: npx prisma db seed
2. Wrong credentials in script
3. Backend API not responding
```

### jq Command Not Found
```bash
Error: jq: command not found
Solution:
- Windows: Already in Git Bash
- macOS: brew install jq
- Linux: sudo apt-get install jq
```

---

## 📝 Test Configuration

### Default Configuration
```bash
FRONTEND_URL="http://localhost:3001"
API_URL="http://localhost:3000/api/v1"
ADMIN_EMAIL="admin@perari.id"
ADMIN_PASSWORD="Admin123!"
```

### Customizing Configuration
Edit the variables at the top of each test file or `run-all-fe-tests.sh`

---

## 🎨 Test Features

### ✅ Automated Testing
- No manual intervention required
- Full test automation
- Sequential test execution

### ✅ Comprehensive Coverage
- All routes tested
- All CRUD operations
- All filters & search
- Performance monitoring

### ✅ Clear Reporting
- Color-coded output
- Pass/Fail indicators
- Detailed error messages
- Performance metrics

### ✅ Clean Execution
- Automatic cleanup
- No test data leftovers
- Safe to run multiple times

---

## 📈 CI/CD Integration

### GitHub Actions Example
```yaml
name: Frontend Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      
      - name: Setup Node.js
        uses: actions/setup-node@v2
        with:
          node-version: '18'
      
      - name: Install dependencies
        run: npm ci
      
      - name: Start backend
        run: |
          cd ../server
          npm ci
          npm run start:dev &
          sleep 10
      
      - name: Start frontend
        run: |
          npm run dev &
          sleep 10
      
      - name: Run tests
        run: ./run-all-fe-tests.sh
```

---

## 🔄 Continuous Improvement

### Adding New Tests

1. **Identify test category** (routes, auth, CRUD, integration)
2. **Add to appropriate test file**
3. **Follow existing patterns**
4. **Update README if needed**

### Example: Adding a New Route Test
```bash
# In 01-fe-routes-navigation.sh
echo -e "${BLUE}1.X${NC} NEW ROUTE TEST"
check_route "/new-route" "New feature page"
```

---

## 📞 Support

For issues or questions:
1. Check troubleshooting section
2. Review test output for specific errors
3. Verify prerequisites are met
4. Check backend logs if API tests fail

---

## 📄 License

Part of Law Firm Management System
© 2025 All Rights Reserved

---

**Happy Testing! 🚀**