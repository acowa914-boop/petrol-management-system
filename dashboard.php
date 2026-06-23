<?php
$pageTitle = 'Dashboard';
require_once 'config/auth.php';
require_once 'config/database.php';
requireLogin();

$conn = getDBConnection();

// Get branch filter for queries - specify table aliases to avoid ambiguity
$branchFilterSales = getBranchFilter('s.branch_id');
$branchFilterFuel = getBranchFilter('f.branch_id');
$branchFilterSalesSimple = getBranchFilter('branch_id'); // For single-table queries

// Get dashboard statistics
$stats = [];

// Total Sales (filtered by branch)
$result = $conn->query("SELECT SUM(total_amount) as total FROM sales WHERE 1=1" . $branchFilterSalesSimple);
$stats['total_sales'] = $result->fetch_assoc()['total'] ?? 0;

// Today's Sales (filtered by branch)
$result = $conn->query("SELECT SUM(total_amount) as total FROM sales WHERE DATE(sale_date) = CURDATE()" . $branchFilterSalesSimple);
$stats['today_sales'] = $result->fetch_assoc()['total'] ?? 0;

// Total Fuel Stock (filtered by branch)
$result = $conn->query("SELECT SUM(stock_liters) as total FROM fuel WHERE status = 'active'" . $branchFilterSalesSimple);
$stats['total_stock'] = $result->fetch_assoc()['total'] ?? 0;

// Today's Transactions (filtered by branch)
$result = $conn->query("SELECT COUNT(*) as count FROM sales WHERE DATE(sale_date) = CURDATE()" . $branchFilterSalesSimple);
$stats['today_transactions'] = $result->fetch_assoc()['count'] ?? 0;

// Low Stock Alerts (filtered by branch)
$result = $conn->query("SELECT COUNT(*) as count FROM fuel WHERE stock_liters <= low_stock_threshold AND status = 'active'" . $branchFilterSalesSimple);
$stats['low_stock_count'] = $result->fetch_assoc()['count'] ?? 0;

// Recent Sales (filtered by branch) - use s.branch_id to avoid ambiguity in JOIN
$recentSales = [];
$query = "SELECT s.*, f.fuel_name, st.full_name as staff_name 
          FROM sales s 
          LEFT JOIN fuel f ON s.fuel_id = f.id 
          LEFT JOIN staff st ON s.staff_id = st.id 
          WHERE 1=1" . $branchFilterSales . "
          ORDER BY s.sale_date DESC 
          LIMIT 10";
$result = $conn->query($query);
if ($result) {
    while ($row = $result->fetch_assoc()) {
        $recentSales[] = $row;
    }
}

// Sales Chart Data (Last 7 days) - filtered by branch
$chartData = [];
for ($i = 6; $i >= 0; $i--) {
    $date = date('Y-m-d', strtotime("-$i days"));
    $escapedDate = $conn->real_escape_string($date);
    $result = $conn->query("SELECT SUM(total_amount) as total FROM sales WHERE DATE(sale_date) = '$escapedDate'" . $branchFilterSalesSimple);
    $total = $result->fetch_assoc()['total'] ?? 0;
    $chartData[] = [
        'date' => date('M d', strtotime($date)),
        'amount' => floatval($total)
    ];
}

closeDBConnection($conn);

require_once 'includes/header.php';
?>

<div class="dashboard-grid">
    <!-- Summary Cards -->
    <div class="stat-card stat-primary">
        <div class="stat-icon">
            <i class="fas fa-dollar-sign"></i>
        </div>
        <div class="stat-content">
            <h3>Total Sales</h3>
            <p class="stat-value">$<?php echo number_format($stats['total_sales'], 2); ?></p>
        </div>
    </div>
    
    <div class="stat-card stat-success">
        <div class="stat-icon">
            <i class="fas fa-calendar-day"></i>
        </div>
        <div class="stat-content">
            <h3>Today's Sales</h3>
            <p class="stat-value">$<?php echo number_format($stats['today_sales'], 2); ?></p>
        </div>
    </div>
    
    <div class="stat-card stat-info">
        <div class="stat-icon">
            <i class="fas fa-oil-can"></i>
        </div>
        <div class="stat-content">
            <h3>Total Stock</h3>
            <p class="stat-value"><?php echo number_format($stats['total_stock'], 2); ?> L</p>
        </div>
    </div>
    
    <div class="stat-card stat-warning">
        <div class="stat-icon">
            <i class="fas fa-exclamation-triangle"></i>
        </div>
        <div class="stat-content">
            <h3>Low Stock Alerts</h3>
            <p class="stat-value"><?php echo $stats['low_stock_count']; ?></p>
        </div>
    </div>
</div>

<div class="dashboard-content">
    <!-- Sales Chart -->
    <div class="card">
        <div class="card-header">
            <h3><i class="fas fa-chart-line"></i> Sales Trend (Last 7 Days)</h3>
        </div>
        <div class="card-body">
            <canvas id="salesChart" height="80"></canvas>
        </div>
    </div>
    
    <!-- Recent Sales -->
    <div class="card">
        <div class="card-header">
            <h3><i class="fas fa-receipt"></i> Recent Sales</h3>
            <a href="sales/index.php" class="btn btn-sm btn-primary">View All</a>
        </div>
        <div class="card-body">
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Sale #</th>
                            <th>Fuel Type</th>
                            <th>Liters</th>
                            <th>Amount</th>
                            <th>Staff</th>
                            <th>Date</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php if (empty($recentSales)): ?>
                            <tr>
                                <td colspan="6" class="text-center">No sales recorded yet</td>
                            </tr>
                        <?php else: ?>
                            <?php foreach ($recentSales as $sale): ?>
                                <tr>
                                    <td><?php echo htmlspecialchars($sale['sale_number']); ?></td>
                                    <td><?php echo htmlspecialchars($sale['fuel_name']); ?></td>
                                    <td><?php echo number_format($sale['liters_sold'], 2); ?> L</td>
                                    <td>$<?php echo number_format($sale['total_amount'], 2); ?></td>
                                    <td><?php echo htmlspecialchars($sale['staff_name'] ?? 'N/A'); ?></td>
                                    <td><?php echo date('M d, Y H:i', strtotime($sale['sale_date'])); ?></td>
                                </tr>
                            <?php endforeach; ?>
                        <?php endif; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<script>
const chartData = <?php echo json_encode($chartData); ?>;
</script>
<script src="assets/js/chart.js"></script>

<?php
$additionalScripts = ['assets/js/dashboard.js'];
require_once 'includes/footer.php';
?>

