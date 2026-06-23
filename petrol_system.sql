-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jan 07, 2026 at 03:55 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `petrol_system`
--

-- --------------------------------------------------------

--
-- Table structure for table `fuel`
--

CREATE TABLE `fuel` (
  `id` int(11) NOT NULL,
  `fuel_name` varchar(50) NOT NULL,
  `price_per_liter` decimal(10,2) NOT NULL,
  `stock_liters` decimal(10,2) NOT NULL DEFAULT 0.00,
  `low_stock_threshold` decimal(10,2) DEFAULT 100.00,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `fuel`
--

INSERT INTO `fuel` (`id`, `fuel_name`, `price_per_liter`, `stock_liters`, `low_stock_threshold`, `status`, `created_at`, `updated_at`) VALUES
(1, 'Petrol', 1.20, 4979.00, 500.00, 'active', '2026-01-04 15:03:38', '2026-01-07 14:49:55'),
(2, 'Diesel', 1.15, 4495.00, 500.00, 'active', '2026-01-04 15:03:38', '2026-01-04 16:26:18'),
(3, 'Premium Petrol', 1.35, 3000.00, 300.00, 'active', '2026-01-04 15:03:38', '2026-01-04 15:03:38');

-- --------------------------------------------------------

--
-- Table structure for table `sales`
--

CREATE TABLE `sales` (
  `id` int(11) NOT NULL,
  `sale_number` varchar(20) NOT NULL,
  `fuel_id` int(11) NOT NULL,
  `liters_sold` decimal(10,2) NOT NULL,
  `price_per_liter` decimal(10,2) NOT NULL,
  `subtotal_amount` decimal(10,2) DEFAULT 0.00,
  `vat_rate` decimal(5,2) DEFAULT 5.00,
  `vat_amount` decimal(10,2) DEFAULT 0.00,
  `total_amount` decimal(10,2) NOT NULL,
  `staff_id` int(11) DEFAULT NULL,
  `sale_date` datetime DEFAULT current_timestamp(),
  `payment_method` enum('cash','card','mobile') DEFAULT 'cash',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `sales`
--

INSERT INTO `sales` (`id`, `sale_number`, `fuel_id`, `liters_sold`, `price_per_liter`, `subtotal_amount`, `vat_rate`, `vat_amount`, `total_amount`, `staff_id`, `sale_date`, `payment_method`, `created_at`) VALUES
(1, 'SALE-20260104-7154', 2, 5.00, 1.15, 5.48, 5.00, 0.27, 5.75, 1, '2026-01-04 19:26:18', 'cash', '2026-01-04 16:26:18'),
(2, 'SALE-20260104-3204', 1, 5.00, 1.20, 5.71, 5.00, 0.29, 6.00, 1, '2026-01-04 19:40:44', 'mobile', '2026-01-04 16:40:44'),
(3, 'SALE-20260104-8194', 1, 5.00, 1.20, 6.00, 5.00, 0.30, 6.30, 1, '2026-01-04 20:22:02', 'mobile', '2026-01-04 17:22:02'),
(4, 'SALE-20260106-5964', 1, 5.00, 1.20, 6.00, 5.00, 0.30, 6.30, 3, '2026-01-06 15:49:04', 'mobile', '2026-01-06 12:49:04'),
(5, 'SALE-20260107-5602', 1, 6.00, 1.20, 7.20, 5.00, 0.36, 7.56, 2, '2026-01-07 17:49:55', 'card', '2026-01-07 14:49:55');

-- --------------------------------------------------------

--
-- Table structure for table `settings`
--

CREATE TABLE `settings` (
  `id` int(11) NOT NULL,
  `setting_key` varchar(50) NOT NULL,
  `setting_value` text DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `settings`
--

INSERT INTO `settings` (`id`, `setting_key`, `setting_value`, `updated_at`) VALUES
(1, 'company_name', 'AL NUUR petroleum', '2026-01-04 16:49:16'),
(2, 'company_address', 'Wadada sodonka, Mogadishu, Somalia', '2026-01-04 16:49:16'),
(3, 'company_phone', '+1234567890', '2026-01-04 15:03:38'),
(4, 'company_email', 'info@petrolsystem.com', '2026-01-04 15:03:38'),
(5, 'currency', 'USD', '2026-01-04 15:03:38'),
(6, 'currency_symbol', '$', '2026-01-04 15:03:38');

-- --------------------------------------------------------

--
-- Table structure for table `staff`
--

CREATE TABLE `staff` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `staff_code` varchar(20) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `shift` enum('morning','afternoon','night','full') DEFAULT 'full',
  `hire_date` date DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `staff`
--

INSERT INTO `staff` (`id`, `user_id`, `staff_code`, `full_name`, `email`, `phone`, `address`, `shift`, `hire_date`, `status`, `created_at`) VALUES
(1, NULL, '10021', 'Salman Ali Yusuf', 'salmanali23@gmail.com', '612434323', 'hodan', 'full', '2026-01-04', 'active', '2026-01-04 16:25:15'),
(2, 2, '10022', 'Mohamed Abdirahman', 'maxameddeeq348@gmail.com', '616625516', 'Hodan', 'night', '2026-01-04', 'active', '2026-01-04 17:29:46'),
(3, 3, '10023', 'yaxye axmed ali', 'yaxye4@gmail.com', '612342190', 'yaqshiid', 'morning', '2026-01-04', 'active', '2026-01-04 17:34:09');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('admin','manager','staff') NOT NULL DEFAULT 'staff',
  `full_name` varchar(100) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `status` enum('active','inactive') DEFAULT 'active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `password`, `role`, `full_name`, `email`, `phone`, `created_at`, `status`) VALUES
(1, 'admin', '$2y$10$QE5iuzNfxxFD/st3oEnDmeFrytw80wiDtyOjqrANaMe3l.KDgq/Yi', 'admin', 'System Administrator', 'admin@petrolsystem.com', NULL, '2026-01-04 15:03:38', 'active'),
(2, 'mahadaay', '$2y$10$oaKF7Se1ygW/kc7Ko2Q./u530QLNmPVw1wuVmlu0bjBwTspx1Q5Am', 'manager', 'Mohamed Abdirahman', 'maxameddeeq348@gmail.com', '616625516', '2026-01-04 17:29:46', 'active'),
(3, 'yaxye', '$2y$10$9HYvRzwIMXRjNXhZClUQD.cubZCTIsh7YTbE3iQa80.B.CKR6Su2a', 'staff', 'yaxye axmed ali', 'yaxye4@gmail.com', '612342190', '2026-01-04 17:34:09', 'active');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `fuel`
--
ALTER TABLE `fuel`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `sales`
--
ALTER TABLE `sales`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `sale_number` (`sale_number`),
  ADD KEY `fuel_id` (`fuel_id`),
  ADD KEY `staff_id` (`staff_id`);

--
-- Indexes for table `settings`
--
ALTER TABLE `settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `setting_key` (`setting_key`);

--
-- Indexes for table `staff`
--
ALTER TABLE `staff`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `staff_code` (`staff_code`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `fuel`
--
ALTER TABLE `fuel`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `sales`
--
ALTER TABLE `sales`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `settings`
--
ALTER TABLE `settings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `staff`
--
ALTER TABLE `staff`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `sales`
--
ALTER TABLE `sales`
  ADD CONSTRAINT `sales_ibfk_1` FOREIGN KEY (`fuel_id`) REFERENCES `fuel` (`id`),
  ADD CONSTRAINT `sales_ibfk_2` FOREIGN KEY (`staff_id`) REFERENCES `staff` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `staff`
--
ALTER TABLE `staff`
  ADD CONSTRAINT `staff_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
