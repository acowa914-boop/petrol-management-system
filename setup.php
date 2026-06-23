<?php
/**
 * Setup Script for Petrol Management System
 * Run this file once to initialize the system
 */

// Check if already installed
if (file_exists('config/installed.flag')) {
    die('System is already installed. Delete config/installed.flag to reinstall.');
}

require_once 'config/database.php';

$errors = [];
$success = [];

// Test database connection
try {
    $conn = getDBConnection();
    $success[] = 'Database connection successful';
    
    // Check if database exists
    $result = $conn->query("SHOW DATABASES LIKE 'petrol_system'");
    if ($result->num_rows > 0) {
        $success[] = 'Database exists';
        
        // Check if tables exist
        $tables = ['users', 'fuel', 'sales', 'staff', 'settings'];
        $missingTables = [];
        
        foreach ($tables as $table) {
            $check = $conn->query("SHOW TABLES LIKE '$table'");
            if ($check->num_rows == 0) {
                $missingTables[] = $table;
            }
        }
        
        if (empty($missingTables)) {
            $success[] = 'All tables exist';
        } else {
            $errors[] = 'Missing tables: ' . implode(', ', $missingTables);
            $errors[] = 'Please import database.sql file';
        }
        
        // Check admin user
        $adminCheck = $conn->query("SELECT id FROM users WHERE username = 'admin'");
        if ($adminCheck->num_rows > 0) {
            $success[] = 'Admin user exists';
        } else {
            $errors[] = 'Admin user not found. Please check database.sql was imported correctly.';
        }
        
    } else {
        $errors[] = 'Database "petrol_system" does not exist. Please create it first.';
    }
    
    closeDBConnection($conn);
    
} catch (Exception $e) {
    $errors[] = 'Database connection failed: ' . $e->getMessage();
}

// Create installed flag if no errors
if (empty($errors)) {
    file_put_contents('config/installed.flag', date('Y-m-d H:i:s'));
    $success[] = 'Setup completed successfully!';
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Setup - Petrol Management System</title>
    <link rel="stylesheet" href="assets/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body class="login-page">
    <div class="login-container">
        <div class="login-box">
            <div class="login-header">
                <i class="fas fa-cog"></i>
                <h1>System Setup</h1>
                <p>Petrol Management System</p>
            </div>
            
            <?php if (!empty($success)): ?>
                <div class="alert alert-success">
                    <i class="fas fa-check-circle"></i>
                    <ul style="margin: 0; padding-left: 20px;">
                        <?php foreach ($success as $msg): ?>
                            <li><?php echo htmlspecialchars($msg); ?></li>
                        <?php endforeach; ?>
                    </ul>
                </div>
            <?php endif; ?>
            
            <?php if (!empty($errors)): ?>
                <div class="alert alert-error">
                    <i class="fas fa-exclamation-circle"></i>
                    <ul style="margin: 0; padding-left: 20px;">
                        <?php foreach ($errors as $msg): ?>
                            <li><?php echo htmlspecialchars($msg); ?></li>
                        <?php endforeach; ?>
                    </ul>
                </div>
            <?php endif; ?>
            
            <div style="margin-top: 20px;">
                <h3>Setup Instructions:</h3>
                <ol style="text-align: left; margin-top: 10px;">
                    <li>Ensure XAMPP Apache and MySQL are running</li>
                    <li>Open phpMyAdmin (http://localhost/phpmyadmin)</li>
                    <li>Import the <code>database.sql</code> file</li>
                    <li>Verify database connection in <code>config/database.php</code></li>
                    <li>Refresh this page to verify setup</li>
                </ol>
            </div>
            
            <?php if (empty($errors)): ?>
                <div style="margin-top: 30px;">
                    <a href="login.php" class="btn btn-primary btn-block">
                        <i class="fas fa-sign-in-alt"></i> Go to Login
                    </a>
                </div>
            <?php else: ?>
                <div style="margin-top: 30px;">
                    <p><strong>Default Login Credentials:</strong></p>
                    <p>Username: <code>admin</code></p>
                    <p>Password: <code>admin123</code></p>
                </div>
            <?php endif; ?>
        </div>
    </div>
</body>
</html>

