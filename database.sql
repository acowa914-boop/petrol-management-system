-- Petrol Management System Database Schema
-- Created for XAMPP MySQL

CREATE DATABASE IF NOT EXISTS petrol_system;
USE petrol_system;

-- Users table for authentication
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'manager', 'staff') NOT NULL DEFAULT 'staff',
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('active', 'inactive') DEFAULT 'active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Fuel types table
CREATE TABLE IF NOT EXISTS fuel (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fuel_name VARCHAR(50) NOT NULL,
    price_per_liter DECIMAL(10, 2) NOT NULL,
    stock_liters DECIMAL(10, 2) NOT NULL DEFAULT 0,
    low_stock_threshold DECIMAL(10, 2) DEFAULT 100.00,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Staff table
CREATE TABLE IF NOT EXISTS staff (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    staff_code VARCHAR(20) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    shift ENUM('morning', 'afternoon', 'night', 'full') DEFAULT 'full',
    hire_date DATE,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Sales table
CREATE TABLE IF NOT EXISTS sales (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sale_number VARCHAR(20) UNIQUE NOT NULL,
    fuel_id INT NOT NULL,
    liters_sold DECIMAL(10, 2) NOT NULL,
    price_per_liter DECIMAL(10, 2) NOT NULL,
    subtotal_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    vat_rate DECIMAL(5, 2) DEFAULT 5.00,
    vat_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    total_amount DECIMAL(10, 2) NOT NULL,
    staff_id INT,
    sale_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    payment_method ENUM('cash', 'card', 'mobile') DEFAULT 'cash',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (fuel_id) REFERENCES fuel(id) ON DELETE RESTRICT,
    FOREIGN KEY (staff_id) REFERENCES staff(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Settings table
CREATE TABLE IF NOT EXISTS settings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    setting_key VARCHAR(50) UNIQUE NOT NULL,
    setting_value TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert default admin user (password: admin123)
-- IMPORTANT: If login fails, use reset_password.php to fix the password
-- The password hash will be generated properly by PHP password_hash() function
-- For now, we'll insert a temporary hash that needs to be reset
INSERT INTO users (username, password, role, full_name, email) VALUES
('admin', '$2y$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'admin', 'System Administrator', 'admin@petrolsystem.com');

-- Insert default settings
INSERT INTO settings (setting_key, setting_value) VALUES
('company_name', 'Petrol Management System'),
('company_address', '123 Main Street, City, Country'),
('company_phone', '+1234567890'),
('company_email', 'info@petrolsystem.com'),
('currency', 'USD'),
('currency_symbol', '$');

-- Insert sample fuel types
INSERT INTO fuel (fuel_name, price_per_liter, stock_liters, low_stock_threshold) VALUES
('Petrol', 1.20, 5000.00, 500.00),
('Diesel', 1.15, 4500.00, 500.00),
('Premium Petrol', 1.35, 3000.00, 300.00);

