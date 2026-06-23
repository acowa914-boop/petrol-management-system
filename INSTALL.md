# Installation Guide

## Quick Start Guide

### Step 1: Install XAMPP

1. Download XAMPP from [https://www.apachefriends.org/](https://www.apachefriends.org/)
2. Install XAMPP to `C:\xampp\` (default location)
3. Start XAMPP Control Panel
4. Start **Apache** and **MySQL** services

### Step 2: Setup Database

#### Option A: Using phpMyAdmin (Recommended)

1. Open your browser and go to: `http://localhost/phpmyadmin`
2. Click on the **"Import"** tab
3. Click **"Choose File"** and select `database.sql` from the project folder
4. Click **"Go"** to import
5. Verify the database `petrol_system` was created with all tables

#### Option B: Using Command Line

1. Open Command Prompt or PowerShell
2. Navigate to XAMPP MySQL bin directory:
   ```bash
   cd C:\xampp\mysql\bin
   ```
3. Run the import command:
   ```bash
   mysql -u root -e "CREATE DATABASE IF NOT EXISTS petrol_system;"
   mysql -u root petrol_system < C:\xampp\htdocs\petrol_system\database.sql
   ```

### Step 3: Copy Project Files

1. Copy the entire `petrol_system` folder to `C:\xampp\htdocs\`
2. Ensure the folder structure is maintained

### Step 4: Verify Configuration

1. Open `config/database.php`
2. Verify these settings match your XAMPP configuration:
   ```php
   define('DB_HOST', 'localhost');
   define('DB_USER', 'root');
   define('DB_PASS', '');  // Usually empty for XAMPP
   define('DB_NAME', 'petrol_system');
   ```

### Step 5: Run Setup Script

1. Open your browser
2. Navigate to: `http://localhost/petrol_system/setup.php`
3. Follow the on-screen instructions
4. Fix any errors if shown

### Step 6: Login

1. Navigate to: `http://localhost/petrol_system/login.php`
2. Use default credentials:
   - **Username:** `admin`
   - **Password:** `admin123`

⚠️ **IMPORTANT:** Change the default password immediately after first login!

## Troubleshooting

### Database Connection Error

**Problem:** "Connection failed" error

**Solutions:**
- Ensure MySQL is running in XAMPP Control Panel
- Check if MySQL port (3306) is not blocked
- Verify database credentials in `config/database.php`
- Ensure database `petrol_system` exists

### Password Not Working

**Problem:** Cannot login with admin/admin123

**Solutions:**
1. Reset password using phpMyAdmin:
   ```sql
   UPDATE users 
   SET password = '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi' 
   WHERE username = 'admin';
   ```

2. Or create a new admin user:
   ```sql
   INSERT INTO users (username, password, role, full_name, email) 
   VALUES ('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', 'Admin', 'admin@test.com');
   ```

### 404 Page Not Found

**Problem:** Pages show "404 Not Found"

**Solutions:**
- Verify files are in `C:\xampp\htdocs\petrol_system\`
- Check Apache is running
- Verify file permissions (should be readable)
- Check `.htaccess` file exists

### Session Issues

**Problem:** Logged out frequently or session errors

**Solutions:**
- Check PHP session directory is writable
- Enable cookies in browser
- Clear browser cache
- Check `php.ini` session settings

### Permission Denied

**Problem:** "Access Denied" or "Unauthorized" errors

**Solutions:**
- Verify you're logged in
- Check your user role has required permissions
- Admin can access all pages
- Manager can access most pages except settings
- Staff can only access sales and reports

## File Permissions

On Windows (XAMPP), file permissions are usually fine. If you encounter issues:

1. Right-click the `petrol_system` folder
2. Properties → Security
3. Ensure "Users" have "Read & Execute" permissions

## Database Backup

### Using phpMyAdmin:
1. Select `petrol_system` database
2. Click "Export" tab
3. Choose "Quick" method
4. Click "Go"

### Using Command Line:
```bash
cd C:\xampp\mysql\bin
mysqldump -u root petrol_system > backup.sql
```

## System Requirements

- **OS:** Windows 10/11 (or Linux/Mac with XAMPP)
- **PHP:** 7.4 or higher
- **MySQL:** 5.7 or higher
- **Apache:** 2.4 or higher
- **Browser:** Chrome, Firefox, Edge (latest versions)
- **RAM:** Minimum 2GB
- **Disk Space:** 50MB

## Post-Installation

After successful installation:

1. ✅ Change default admin password
2. ✅ Update company information in Settings
3. ✅ Configure fuel types and prices
4. ✅ Add staff members
5. ✅ Test a sample sale
6. ✅ Review and customize settings

## Support

If you encounter issues:

1. Check this troubleshooting guide
2. Verify all requirements are met
3. Check XAMPP error logs:
   - Apache: `C:\xampp\apache\logs\error.log`
   - MySQL: `C:\xampp\mysql\data\*.err`
4. Check PHP error logs in XAMPP Control Panel

---

**Happy Managing! 🚀**

