# Quick Start Guide

Get your Petrol Management System up and running in 5 minutes!

## 🚀 Quick Setup (5 Steps)

### 1. Start XAMPP
- Open XAMPP Control Panel
- Click **Start** for **Apache** and **MySQL**

### 2. Import Database
- Open: `http://localhost/phpmyadmin`
- Click **Import** tab
- Choose file: `database.sql`
- Click **Go**

### 3. Access Setup
- Open: `http://localhost/petrol_system/setup.php`
- Verify all checks pass (green checkmarks)

### 4. Login
- Go to: `http://localhost/petrol_system/login.php`
- Username: `admin`
- Password: `admin123`

### 5. Start Using!
- ✅ Add fuel types
- ✅ Record sales
- ✅ Add staff
- ✅ View reports

## 📋 Default Login

```
Username: admin
Password: admin123
```

⚠️ **Change password after first login!**

## 🎯 First Steps After Login

1. **Settings** → Update company information
2. **Fuel Management** → Verify/Add fuel types
3. **Staff Management** → Add your staff members
4. **Sales** → Record your first sale!

## 📁 Project Location

```
C:\xampp\htdocs\petrol_system\
```

## 🔧 Common Issues

### Can't connect to database?
- Check MySQL is running in XAMPP
- Verify `config/database.php` settings

### Password not working?
- Reset in phpMyAdmin:
  ```sql
  UPDATE users SET password = '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi' WHERE username = 'admin';
  ```

### 404 errors?
- Verify files are in `C:\xampp\htdocs\petrol_system\`
- Check Apache is running

## 📚 Need More Help?

- See `README.md` for full documentation
- See `INSTALL.md` for detailed installation guide

---

**Ready to manage your petrol station! ⛽**

