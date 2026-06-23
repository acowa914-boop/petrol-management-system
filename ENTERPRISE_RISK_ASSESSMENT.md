# Enterprise Risk Assessment
## Petrol Management System - Critical Security & Operational Risks

**Assessment Date:** 2026-01-07  
**Assessment Level:** Enterprise Production System  
**Risk Rating:** CRITICAL - Multiple high-severity issues identified

---

## 🔴 CRITICAL RISKS (Immediate Action Required)

### 1. RACE CONDITION IN STOCK MANAGEMENT ⚠️ CRITICAL
**Risk Level:** CRITICAL  
**Impact:** Financial Loss, Data Integrity Violation, Negative Stock

**Issue:**
- Stock check happens BEFORE transaction begins (sales/add.php line 50-60)
- Gap between stock check and stock update allows concurrent requests to sell same stock
- No pessimistic locking (SELECT FOR UPDATE)
- No optimistic locking (version fields)
- Multiple users can sell more stock than available

**Example Attack Scenario:**
```
User A: Checks stock = 100L → Proceeds
User B: Checks stock = 100L → Proceeds (same time)
User A: Sells 80L → Stock = 20L
User B: Sells 60L → Stock = -40L (NEGATIVE!)
```

**Current Code (VULNERABLE):**
```php
// sales/add.php lines 50-60
$fuelStmt = $conn->prepare("SELECT price_per_liter, stock_liters FROM fuel WHERE id = ?");
// ... gets stock = 100L
if ($fuelData['stock_liters'] < $liters_sold) { // Check passes
    // START TRANSACTION (too late!)
    $conn->begin_transaction();
    // ... sale inserted
    // ... stock updated (race condition here!)
}
```

**Fix Required:**
```php
// Use SELECT FOR UPDATE with transaction
$conn->begin_transaction();
$fuelStmt = $conn->prepare("SELECT price_per_liter, stock_liters FROM fuel WHERE id = ? FOR UPDATE");
// Lock row, then check, then update
```

**Also Affects:**
- `sales/edit.php` - Stock adjustments on edit
- `sales/index.php` - Stock restoration on delete
- `deliveries/index.php` - Stock update on delivery receipt
- `deliveries/add.php` - Stock update on delivery

**Business Impact:** 
- Financial loss (sold fuel that doesn't exist)
- Inventory discrepancies
- Customer complaints
- Regulatory issues (negative stock reporting)

---

### 2. MISSING DATABASE CONSTRAINTS FOR NEGATIVE VALUES ⚠️ CRITICAL
**Risk Level:** CRITICAL  
**Impact:** Data Integrity Violation

**Issue:**
- No CHECK constraints preventing negative stock_liters
- No CHECK constraints preventing negative amounts
- No CHECK constraints preventing negative prices
- Database allows invalid data even if application validates

**Example:**
```sql
-- Currently possible:
UPDATE fuel SET stock_liters = -100 WHERE id = 1; -- ALLOWED!
UPDATE sales SET total_amount = -50 WHERE id = 1; -- ALLOWED!
UPDATE expenses SET amount = -100 WHERE id = 1; -- ALLOWED!
```

**Fix Required:**
```sql
ALTER TABLE fuel ADD CONSTRAINT chk_stock_positive CHECK (stock_liters >= 0);
ALTER TABLE fuel ADD CONSTRAINT chk_price_positive CHECK (price_per_liter > 0);
ALTER TABLE sales ADD CONSTRAINT chk_amount_positive CHECK (total_amount > 0);
ALTER TABLE expenses ADD CONSTRAINT chk_expense_positive CHECK (amount > 0);
ALTER TABLE fuel_deliveries ADD CONSTRAINT chk_quantity_positive CHECK (quantity_liters > 0);
```

---

### 3. SESSION SECURITY VULNERABILITIES ⚠️ HIGH
**Risk Level:** HIGH  
**Impact:** Account Takeover, Unauthorized Access

**Issues Identified:**
1. **No Session Timeout**
   - Sessions never expire (infinite lifetime)
   - Abandoned sessions remain active indefinitely
   - Risk: Session hijacking from abandoned devices

2. **No Session Regeneration**
   - Session ID not regenerated on login
   - Same session ID used throughout session lifetime
   - Risk: Session fixation attacks

3. **No Secure Cookie Settings**
   - Missing HttpOnly flag
   - Missing Secure flag (HTTPS only)
   - Missing SameSite attribute (CSRF protection)
   - Risk: XSS theft, MITM attacks

4. **No Session Activity Tracking**
   - No last activity timestamp
   - No automatic logout on inactivity
   - Risk: Unauthorized access from abandoned sessions

**Current Code (VULNERABLE):**
```php
// config/auth.php
session_start(); // No secure settings!
// No timeout check
// No regeneration
```

**Fix Required:**
```php
// Secure session configuration
ini_set('session.cookie_httponly', 1);
ini_set('session.cookie_secure', 1); // Requires HTTPS
ini_set('session.cookie_samesite', 'Strict');
ini_set('session.gc_maxlifetime', 1800); // 30 minutes

// Check timeout on every request
if (isset($_SESSION['last_activity']) && (time() - $_SESSION['last_activity'] > 1800)) {
    session_unset();
    session_destroy();
    header('Location: login.php?timeout=1');
    exit();
}
$_SESSION['last_activity'] = time();

// Regenerate on login
session_regenerate_id(true);
```

---

### 4. NO BRUTE FORCE PROTECTION ⚠️ HIGH
**Risk Level:** HIGH  
**Impact:** Account Compromise, Unauthorized Access

**Issue:**
- No account lockout after failed login attempts
- No rate limiting on login endpoint
- No CAPTCHA after multiple failures
- Attackers can attempt unlimited password guesses

**Current Code (VULNERABLE):**
```php
// login.php
// No attempt tracking
// No lockout mechanism
// No rate limiting
```

**Fix Required:**
```sql
-- Add to users table:
ALTER TABLE users ADD COLUMN failed_login_attempts INT DEFAULT 0;
ALTER TABLE users ADD COLUMN account_locked_until DATETIME NULL;
ALTER TABLE users ADD COLUMN last_failed_login DATETIME NULL;
```

```php
// login.php - Add lockout check
$checkLockout = $conn->prepare("
    SELECT failed_login_attempts, account_locked_until 
    FROM users 
    WHERE username = ?
");
// Check if locked, increment attempts, lock after 5 failures
```

---

### 5. CLOSING LOCK ENFORCEMENT GAPS ⚠️ HIGH
**Risk Level:** HIGH  
**Impact:** Financial Integrity Violation, Audit Trail Corruption

**Issue:**
- Closing locks checked in `expenses/add.php` and `expenses/edit.php`
- **BUT:** No verification that `sales/edit.php` checks closing locks
- **BUT:** No verification that `sales/delete.php` checks closing locks
- **BUT:** No verification that expense deletion checks closing locks
- Risk: Sales/expenses can be modified after closing is locked

**Verification Needed:**
- [ ] `sales/edit.php` - Check closing lock
- [ ] `sales/index.php` (delete) - Check closing lock
- [ ] `expenses/index.php` (delete) - Check closing lock
- [ ] `deliveries/edit.php` - Check closing lock (if implemented)
- [ ] `deliveries/index.php` (delete) - Check closing lock

**Current Status:**
```php
// expenses/add.php - HAS CHECK ✓
// expenses/edit.php - HAS CHECK ✓
// sales/add.php - NO CHECK ✗
// sales/edit.php - NEEDS VERIFICATION ✗
// sales/index.php (delete) - NEEDS VERIFICATION ✗
```

**Fix Required:**
Create reusable function:
```php
// config/utilities.php
function checkClosingLock($branchId, $date) {
    $conn = getDBConnection();
    $stmt = $conn->prepare("
        SELECT id FROM daily_closings 
        WHERE branch_id = ? 
        AND closing_date = DATE(?) 
        AND status = 'locked'
    ");
    $stmt->bind_param("is", $branchId, $date);
    $stmt->execute();
    $result = $stmt->get_result();
    $stmt->close();
    closeDBConnection($conn);
    
    if ($result->num_rows > 0) {
        throw new Exception('Cannot modify records. The day has been closed and locked.');
    }
}
```

---

### 6. UNIQUE CONSTRAINT ENFORCEMENT GAPS ⚠️ MEDIUM
**Risk Level:** MEDIUM  
**Impact:** Duplicate Records, Data Integrity Issues

**Issues:**
1. **Sale Numbers** - Generated with `rand()` but no UNIQUE constraint enforcement
   ```php
   // sales/add.php line 69
   $sale_number = 'SALE-' . date('Ymd') . '-' . str_pad(rand(1, 9999), 4, '0', STR_PAD_LEFT);
   // Low probability but possible duplicate
   ```

2. **Delivery Numbers** - Same issue
3. **Closing Numbers** - Same issue
4. **Expense Numbers** - Same issue

**Fix Required:**
```php
// Ensure uniqueness with retry logic
do {
    $sale_number = 'SALE-' . date('Ymd') . '-' . str_pad(rand(1, 9999), 4, '0', STR_PAD_LEFT);
    $check = $conn->prepare("SELECT id FROM sales WHERE sale_number = ?");
    $check->bind_param("s", $sale_number);
    $check->execute();
    $exists = $check->get_result()->num_rows > 0;
    $check->close();
} while ($exists && $retries++ < 10);

if ($exists) {
    throw new Exception('Failed to generate unique sale number');
}
```

**Better Fix:**
```sql
-- Add UNIQUE constraints (already exist in schema, but verify)
ALTER TABLE sales ADD UNIQUE KEY unique_sale_number (sale_number);
ALTER TABLE fuel_deliveries ADD UNIQUE KEY unique_delivery_number (delivery_number);
ALTER TABLE daily_closings ADD UNIQUE KEY unique_closing_number (closing_number);
ALTER TABLE expenses ADD UNIQUE KEY unique_expense_number (expense_number);
```

---

### 7. AUDIT LOG TAMPERING RISK ⚠️ HIGH
**Risk Level:** HIGH  
**Impact:** Compliance Violation, Audit Trail Corruption

**Issue:**
- Audit logs stored in regular database table
- Admins can potentially modify/delete audit logs
- No read-only protection on audit_logs table
- No integrity checks (hashes, signatures)
- No separate audit log database/user

**Risk Scenario:**
```sql
-- Admin with database access can:
DELETE FROM audit_logs WHERE user_id = 123; -- Remove evidence
UPDATE audit_logs SET action_type = 'view' WHERE action_type = 'delete'; -- Modify history
```

**Fix Required:**
1. **Separate Database User** (Read-only for application, write-only for logging)
2. **Triggers** - Auto-log critical operations via database triggers
3. **Integrity Checks** - Hash previous entry, chain audit records
4. **Read-Only Access** - Application should not have DELETE/UPDATE on audit_logs
5. **Separate Logging Service** - Consider external audit logging service

```sql
-- Create read-only user for audit queries
CREATE USER 'audit_reader'@'localhost' IDENTIFIED BY 'secure_password';
GRANT SELECT ON petrol_system.audit_logs TO 'audit_reader'@'localhost';

-- Remove DELETE/UPDATE from application user
REVOKE DELETE, UPDATE ON petrol_system.audit_logs FROM 'app_user'@'localhost';
```

---

### 8. PASSWORD SECURITY WEAKNESSES ⚠️ HIGH
**Risk Level:** HIGH  
**Impact:** Account Compromise

**Issues:**
1. **No Password Policy**
   - No minimum length requirement
   - No complexity requirements (uppercase, lowercase, numbers, symbols)
   - No password history (can reuse old passwords)
   - No password expiration

2. **No Password Strength Validation**
   - Accepts weak passwords like "123456" or "password"
   - No client-side or server-side strength meter

3. **No Password Reset Security**
   - No secure password reset tokens
   - No password reset expiration
   - No rate limiting on password reset

**Fix Required:**
```php
// config/utilities.php
function validatePasswordPolicy($password) {
    if (strlen($password) < 8) {
        throw new Exception('Password must be at least 8 characters long');
    }
    if (!preg_match('/[A-Z]/', $password)) {
        throw new Exception('Password must contain at least one uppercase letter');
    }
    if (!preg_match('/[a-z]/', $password)) {
        throw new Exception('Password must contain at least one lowercase letter');
    }
    if (!preg_match('/[0-9]/', $password)) {
        throw new Exception('Password must contain at least one number');
    }
    if (!preg_match('/[^A-Za-z0-9]/', $password)) {
        throw new Exception('Password must contain at least one special character');
    }
    return true;
}
```

---

### 9. SQL INJECTION VECTOR IN STAFF/EDIT.PHP ⚠️ CRITICAL
**Risk Level:** CRITICAL  
**Impact:** Database Compromise, Data Theft

**Issue Found:**
```php
// staff/edit.php line 52
$branchResult = $conn->query("SELECT id, branch_name FROM branches WHERE id = $currentBranchId AND status = 'active'");
// ✗ DIRECT VARIABLE INTERPOLATION - SQL INJECTION RISK!
```

**Fix Required:**
```php
// Use prepared statement
$stmt = $conn->prepare("SELECT id, branch_name FROM branches WHERE id = ? AND status = 'active'");
$stmt->bind_param("i", $currentBranchId);
$stmt->execute();
```

**Impact:** If `$currentBranchId` is ever user-controlled or tampered with, SQL injection is possible.

---

### 10. MISSING HTTPS ENFORCEMENT ⚠️ HIGH
**Risk Level:** HIGH  
**Impact:** Data Interception, Man-in-the-Middle Attacks

**Issue:**
- No HTTPS enforcement
- No HSTS (HTTP Strict Transport Security) headers
- Sensitive data (passwords, financial data) transmitted in plain text
- Session cookies not secure without HTTPS

**Fix Required:**
```php
// config/security.php
// Force HTTPS in production
if (!isset($_SERVER['HTTPS']) || $_SERVER['HTTPS'] !== 'on') {
    if ($_SERVER['SERVER_NAME'] !== 'localhost') { // Allow localhost for development
        header('Location: https://' . $_SERVER['SERVER_NAME'] . $_SERVER['REQUEST_URI'], true, 301);
        exit();
    }
}

// Add security headers
header('Strict-Transport-Security: max-age=31536000; includeSubDomains');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: DENY');
header('X-XSS-Protection: 1; mode=block');
header('Content-Security-Policy: default-src \'self\'');
```

---

### 11. MISSING INPUT VALIDATION ON CRITICAL FIELDS ⚠️ MEDIUM
**Risk Level:** MEDIUM  
**Impact:** Data Integrity, Business Logic Bypass

**Issues:**
1. **Price Changes** - No validation on price changes (can set to 0 or negative)
2. **Stock Adjustments** - Direct stock editing without audit trail in `fuel/edit.php`
3. **Date Manipulation** - No validation on date ranges (can create future/past dates)
4. **Amount Limits** - No maximum limits on sale/expense amounts

**Example:**
```php
// fuel/edit.php line 44
$stock_liters = floatval($_POST['stock_liters'] ?? 0);
// No validation on stock adjustment
// No audit log for stock manual adjustments
// Can set to negative if no DB constraint
```

**Fix Required:**
```php
// Validate all critical fields
if ($price_per_liter <= 0 || $price_per_liter > 1000) {
    throw new Exception('Invalid price per liter');
}
if ($stock_liters < 0) {
    throw new Exception('Stock cannot be negative');
}
// Log manual stock adjustments
logAuditAction('manual_stock_adjustment', 'update', 'fuel', $id, 
    "Manual stock adjustment: {$oldStock} -> {$stock_liters}");
```

---

### 12. NO TRANSACTION ROLLBACK VERIFICATION ⚠️ MEDIUM
**Risk Level:** MEDIUM  
**Impact:** Partial Data Updates, Inconsistent State

**Issue:**
- Transactions used but no verification of rollback success
- Stock restoration on sale delete not in transaction
- Partial failures can leave data inconsistent

**Example:**
```php
// sales/index.php (delete)
// Stock restoration happens OUTSIDE transaction
$restoreStmt->execute(); // If this fails, sale deleted but stock not restored
$deleteStmt->execute(); // Stock and sale are now inconsistent
```

**Fix Required:**
```php
$conn->begin_transaction();
try {
    // Restore stock
    // Delete sale
    $conn->commit();
} catch (Exception $e) {
    $conn->rollback();
    // Verify rollback
    if ($conn->in_transaction) {
        $conn->rollback(); // Force rollback
    }
    throw $e;
}
```

---

### 13. DIRECT OBJECT REFERENCE VULNERABILITY ⚠️ MEDIUM
**Risk Level:** MEDIUM  
**Impact:** Unauthorized Data Access

**Issue:**
- Record IDs in URLs (e.g., `?id=123`)
- Admin can access any record by changing ID
- Non-admin users might access other branches' data if branch filter fails

**Example:**
```
Staff user: sales/edit.php?id=1 (their branch)
Staff user: sales/edit.php?id=999 (another branch's sale)
```

**Current Protection:**
- Branch filtering exists but needs verification on ALL endpoints
- Need to verify every edit/delete/view endpoint checks branch access

**Fix Required:**
```php
// Verify branch access on every operation
function verifyRecordAccess($table, $id, $userId, $branchId) {
    // Check if user has access to this record's branch
    // Prevent direct object reference attacks
}
```

---

### 14. NO DATA BACKUP VERIFICATION ⚠️ MEDIUM
**Risk Level:** MEDIUM  
**Impact:** Data Loss, Disaster Recovery Failure

**Issues:**
1. No backup verification system
2. No backup integrity checks (checksums)
3. No automated restore testing
4. No backup retention policy enforcement
5. No off-site backup storage

**Fix Required:**
- Implement backup verification
- Store backup checksums
- Test restore procedures monthly
- Implement retention policy
- Store backups off-site (cloud/secondary server)

---

### 15. MISSING ERROR LOGGING & MONITORING ⚠️ MEDIUM
**Risk Level:** MEDIUM  
**Impact:** Undetected Issues, Security Incidents

**Issues:**
1. Errors displayed to users (security risk - information disclosure)
2. No centralized error logging
3. No error alerting system
4. No monitoring for suspicious activities
5. No log aggregation/analysis

**Fix Required:**
```php
// config/error_handler.php
function errorHandler($errno, $errstr, $errfile, $errline) {
    // Log to file/database
    error_log("[$errno] $errstr in $errfile on line $errline");
    // Alert on critical errors
    if ($errno === E_ERROR || $errno === E_CORE_ERROR) {
        sendAlert('critical', "Critical error: $errstr");
    }
    // Hide details from users in production
    if (!defined('DEBUG_MODE')) {
        echo "An error occurred. Please contact support.";
    }
}
set_error_handler('errorHandler');
```

---

## 🟡 MEDIUM RISKS (Address Soon)

### 16. No Rate Limiting on API Endpoints
### 17. Missing CSRF Protection on Some Forms
### 18. No File Upload Validation (if file uploads exist)
### 19. Missing Content Security Policy Headers
### 20. No Database Connection Pooling
### 21. Missing Indexes on Frequently Queried Columns
### 22. No Query Performance Monitoring
### 23. Missing Data Archiving Automation
### 24. No Disaster Recovery Plan Documentation
### 25. Missing Compliance Reports (GDPR, Financial Regulations)

---

## 🟢 LOW RISKS (Nice to Have)

### 26. No Two-Factor Authentication
### 27. No Activity Monitoring Dashboard
### 28. Missing Automated Security Scanning
### 29. No Penetration Testing
### 30. Missing User Training Materials

---

## 📋 PRIORITY ACTION PLAN

### Immediate (This Week):
1. ✅ Fix race condition in stock management (CRITICAL)
2. ✅ Add database CHECK constraints (CRITICAL)
3. ✅ Fix SQL injection in staff/edit.php (CRITICAL)
4. ✅ Implement session security (HIGH)
5. ✅ Add brute force protection (HIGH)

### Short-term (This Month):
6. ✅ Verify closing lock enforcement on ALL endpoints
7. ✅ Implement audit log protection
8. ✅ Add password policy enforcement
9. ✅ Force HTTPS in production
10. ✅ Add comprehensive input validation

### Medium-term (Next Quarter):
11. ✅ Implement error logging & monitoring
12. ✅ Add backup verification
13. ✅ Implement rate limiting
14. ✅ Add security headers
15. ✅ Create disaster recovery plan

---

## 🔍 VERIFICATION CHECKLIST

Before production deployment, verify:

- [ ] All race conditions fixed with SELECT FOR UPDATE
- [ ] All database CHECK constraints added
- [ ] All SQL injection vectors fixed
- [ ] Session security implemented
- [ ] Brute force protection active
- [ ] Closing locks enforced on ALL operations
- [ ] Audit logs protected from tampering
- [ ] Password policy enforced
- [ ] HTTPS enforced in production
- [ ] All input validation complete
- [ ] Error handling secure (no information disclosure)
- [ ] Backups verified and tested
- [ ] Security headers configured
- [ ] Rate limiting implemented
- [ ] Penetration testing completed

---

**Report Generated:** 2026-01-07  
**Next Review:** After critical fixes implemented  
**Status:** ⚠️ NOT PRODUCTION-READY - Critical issues must be addressed
