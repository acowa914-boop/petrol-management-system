<?php
session_start();
require_once 'config/database.php';

$error = '';

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $username = trim($_POST['username'] ?? '');
    $password = $_POST['password'] ?? '';
    
    if (empty($username) || empty($password)) {
        $error = 'Please enter both username and password';
    } else {
        $conn = getDBConnection();
        $stmt = $conn->prepare("SELECT id, username, password, role, full_name, status FROM users WHERE username = ?");
        $stmt->bind_param("s", $username);
        $stmt->execute();
        $result = $stmt->get_result();
        
        if ($result->num_rows == 1) {
            $user = $result->fetch_assoc();
            
            if ($user['status'] == 'inactive') {
                $error = 'Your account is inactive. Please contact administrator.';
            } elseif (password_verify($password, $user['password'])) {
                $_SESSION['user_id'] = $user['id'];
                $_SESSION['username'] = $user['username'];
                $_SESSION['role'] = $user['role'];
                $_SESSION['full_name'] = $user['full_name'];
                
                // Log successful login
                require_once 'config/utilities.php';
                logLogin($user['id'], $user['username'], true);
                
                // Set branch_id based on user's assigned branch
                // Admin users can have NULL branch_id (all branches access)
                // Other users must have a branch_id assigned
                $stmt2 = $conn->prepare("SELECT branch_id FROM users WHERE id = ?");
                $stmt2->bind_param("i", $user['id']);
                $stmt2->execute();
                $result2 = $stmt2->get_result();
                $userData = $result2->fetch_assoc();
                $stmt2->close();
                
                if ($user['role'] === 'admin') {
                    // Admin: Set to NULL initially (all branches), or get first active branch
                    $_SESSION['branch_id'] = null;
                    
                    // Optionally, set to first active branch for admin convenience
                    $branchResult = $conn->query("SELECT id FROM branches WHERE status = 'active' ORDER BY id ASC LIMIT 1");
                    if ($branchResult && $branchResult->num_rows > 0) {
                        $firstBranch = $branchResult->fetch_assoc();
                        $_SESSION['branch_id'] = $firstBranch['id'];
                    }
                } else {
                    // Non-admin: Use their assigned branch_id
                    if ($userData['branch_id']) {
                        // Verify branch is active
                        $branchStmt = $conn->prepare("SELECT id FROM branches WHERE id = ? AND status = 'active'");
                        $branchStmt->bind_param("i", $userData['branch_id']);
                        $branchStmt->execute();
                        $branchResult = $branchStmt->get_result();
                        if ($branchResult->num_rows > 0) {
                            $_SESSION['branch_id'] = $userData['branch_id'];
                        } else {
                            $error = 'Your assigned branch is inactive. Please contact administrator.';
                        }
                        $branchStmt->close();
                    } else {
                        $error = 'No branch assigned to your account. Please contact administrator.';
                    }
                }
                
                // Close connection before redirect or showing error
                closeDBConnection($conn);
                
                // Only redirect if no error occurred
                if (empty($error)) {
                    header('Location: dashboard.php');
                    exit();
                }
            } else {
                // Log failed login attempt
                require_once 'config/utilities.php';
                if (isset($user)) {
                    logLogin(null, $username, false);
                }
                $error = 'Invalid username or password';
            }
        } else {
            // Log failed login attempt (user not found)
            require_once 'config/utilities.php';
            logLogin(null, $username, false);
            $error = 'Invalid username or password';
        }
        
        $stmt->close();
        closeDBConnection($conn);
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Petrol Management System</title>
    <link rel="stylesheet" href="assets/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body class="login-page">
    <div class="login-container">
        <div class="login-box">
            <div class="login-header">
                <i class="fas fa-gas-pump"></i>
                <h1>Petrol Management System</h1>
                <p>Sign in to your account</p>
            </div>
            
            <?php if ($error): ?>
                <div class="alert alert-error">
                    <i class="fas fa-exclamation-circle"></i> <?php echo htmlspecialchars($error); ?>
                </div>
            <?php endif; ?>
            
            <form method="POST" action="" class="login-form">
                <div class="form-group">
                    <label for="username">
                        <i class="fas fa-user"></i> Username
                    </label>
                    <input type="text" id="username" name="username" required autofocus>
                </div>
                
                <div class="form-group">
                    <label for="password">
                        <i class="fas fa-lock"></i> Password
                    </label>
                    <input type="password" id="password" name="password" required>
                </div>
                
                <button type="submit" class="btn btn-primary btn-block">
                    <i class="fas fa-sign-in-alt"></i> Sign In
                </button>
            </form>
            
            <div class="login-footer">
                <p><small>Default: admin / admin123</small></p>
            </div>
        </div>
    </div>
</body>
</html>

