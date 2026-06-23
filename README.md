# Petrol Management System

A complete web-based petrol management system built with PHP, MySQL, HTML, CSS, and JavaScript.

## Features

### 🔐 Authentication & Roles
- Secure login and logout system
- Role-based access control (Admin, Manager, Staff)
- Session management
- Password hashing

### ⛽ Fuel Management
- Add, edit, and delete fuel types
- Set price per liter
- Track stock in liters
- Automatic stock deduction on sales
- Low stock alerts
- Stock threshold management

### 💰 Sales Management
- Record fuel sales
- Select fuel type
- Enter liters sold
- Auto-calculate total price
- Save date & time
- Assign sale to staff
- Generate printable receipts
- Payment method tracking

### 👥 Staff Management
- Add, edit, and delete staff members
- Assign roles and shifts
- View staff sales performance
- Create user accounts for staff
- Staff code management

### 📊 Reports & Dashboard
- Daily sales report
- Monthly sales report
- Date range reports
- Fuel stock report
- Dashboard with summary cards:
  - Total sales
  - Today's sales
  - Remaining fuel
  - Low stock alerts
- Sales trend chart (last 7 days)

### ⚙️ System Settings
- Update fuel prices
- Company information
- Currency settings
- Database backup instructions

## Requirements

- XAMPP (or any PHP/MySQL server)
- PHP 7.4 or higher
- MySQL 5.7 or higher
- Web browser (Chrome, Firefox, Edge, etc.)

## Installation

### Step 1: Setup XAMPP

1. Download and install XAMPP from [https://www.apachefriends.org/](https://www.apachefriends.org/)
2. Start Apache and MySQL services from XAMPP Control Panel

### Step 2: Database Setup

1. Open phpMyAdmin (http://localhost/phpmyadmin)
2. Import the `database.sql` file:
   - Click on "Import" tab
   - Choose file: `database.sql`
   - Click "Go"

Alternatively, you can run the SQL file directly:
```bash
mysql -u root -p < database.sql
```

### Step 3: File Setup

1. Copy all project files to `C:\xampp\htdocs\petrol_system\`
2. Ensure the folder structure is maintained

### Step 4: Configuration

1. Open `config/database.php`
2. Update database credentials if needed (default XAMPP settings should work):
   ```php
   define('DB_HOST', 'localhost');
   define('DB_USER', 'root');
   define('DB_PASS', '');
   define('DB_NAME', 'petrol_system');
   ```

### Step 5: Access the System

1. Open your web browser
2. Navigate to: `http://localhost/petrol_system/login.php`
3. Login with default credentials:
   - **Username:** `admin`
   - **Password:** `admin123`

## Default Login Credentials

- **Username:** admin
- **Password:** admin123
- **Role:** Admin

⚠️ **Important:** Change the default password after first login!

## Project Structure

```
petrol_system/
├── assets/
│   ├── css/
│   │   ├── style.css          # Main stylesheet
│   │   └── receipt.css        # Receipt print styles
│   └── js/
│       ├── main.js            # Main JavaScript
│       ├── dashboard.js       # Dashboard charts
│       └── chart.js           # Chart utilities
├── config/
│   ├── database.php           # Database connection
│   └── auth.php               # Authentication & session
├── includes/
│   ├── header.php             # Page header/navigation
│   └── footer.php             # Page footer
├── fuel/
│   ├── index.php              # Fuel list
│   ├── add.php                # Add fuel type
│   └── edit.php               # Edit fuel type
├── sales/
│   ├── index.php              # Sales list
│   ├── add.php                # New sale
│   └── receipt.php            # Print receipt
├── staff/
│   ├── index.php              # Staff list
│   ├── add.php                # Add staff
│   ├── edit.php               # Edit staff
│   └── performance.php        # Staff performance
├── reports/
│   └── index.php              # Reports & analytics
├── settings/
│   └── index.php              # System settings
├── login.php                  # Login page
├── logout.php                 # Logout handler
├── dashboard.php              # Main dashboard
├── unauthorized.php          # Access denied page
├── database.sql               # Database schema
└── README.md                  # This file
```

## User Roles

### Admin
- Full system access
- Can manage all modules
- Can delete records
- System settings access

### Manager
- Can manage fuel, staff, and view reports
- Cannot access system settings
- Cannot delete critical records

### Staff
- Can record sales
- Can view reports
- Limited access to other modules

## Features in Detail

### Fuel Management
- Add multiple fuel types (Petrol, Diesel, Premium, etc.)
- Set individual prices per liter
- Track stock levels
- Automatic stock updates on sales
- Low stock warnings

### Sales Processing
- Quick sale entry
- Real-time price calculation
- Stock validation
- Receipt generation
- Payment method tracking
- Staff assignment

### Reporting
- Filter by date range
- Filter by fuel type
- Total sales calculation
- Transaction count
- Stock status report
- Printable reports

### Security Features
- Password hashing (bcrypt)
- Session management
- Role-based access control
- SQL injection prevention (prepared statements)
- Input validation

## Database Backup

To backup your database:

### Using phpMyAdmin:
1. Open phpMyAdmin
2. Select `petrol_system` database
3. Click "Export" tab
4. Choose "Quick" or "Custom" method
5. Click "Go" to download

### Using Command Line:
```bash
mysqldump -u root petrol_system > backup.sql
```

### Restore Database:
```bash
mysql -u root petrol_system < backup.sql
```

## Troubleshooting

### Database Connection Error
- Check if MySQL is running in XAMPP
- Verify database credentials in `config/database.php`
- Ensure database `petrol_system` exists

### Session Issues
- Check PHP session directory permissions
- Ensure cookies are enabled in browser
- Clear browser cache and cookies

### Page Not Found (404)
- Verify file paths are correct
- Check Apache is running
- Ensure files are in correct directory

### Permission Denied
- Check file permissions (should be readable)
- Verify user role has required access
- Check session is active

## Customization

### Change Primary Color
Edit `assets/css/style.css`:
```css
:root {
    --primary-color: #2563eb; /* Change this */
}
```

### Add More Fuel Types
- Go to Fuel Management
- Click "Add Fuel Type"
- Enter details and save

### Modify Receipt Template
Edit `sales/receipt.php` to customize receipt layout

## Support

For issues or questions:
1. Check the troubleshooting section
2. Verify all requirements are met
3. Check PHP error logs in XAMPP

## License

This project is open source and available for educational and commercial use.

## Version

Version 1.0.0 - Initial Release

---

**Developed with ❤️ for efficient petrol station management**

