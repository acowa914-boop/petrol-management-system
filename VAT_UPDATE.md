# VAT (5%) Update

The system has been updated to include 5% VAT (Value Added Tax) on all sales.

## What Changed

### Database Schema
- Added `subtotal_amount` column to `sales` table
- Added `vat_rate` column (default: 5.00%)
- Added `vat_amount` column
- Updated `total_amount` to include VAT (total = subtotal + VAT)

### Sales Calculation
- **Subtotal**: Liters × Price per Liter
- **VAT (5%)**: Subtotal × 5%
- **Total**: Subtotal + VAT

### Features
1. **Sales Entry Page** (`sales/add.php`)
   - Shows subtotal, VAT (5%), and total amount
   - Real-time calculation updates

2. **Receipt** (`sales/receipt.php`)
   - Displays subtotal
   - Shows VAT amount (5%)
   - Shows total amount (subtotal + VAT)

## For Existing Databases

If you already have the database installed, run the migration SQL:

```sql
-- Run database_vat_update.sql
-- Or run these commands in phpMyAdmin:
```

Open `database_vat_update.sql` and execute it in phpMyAdmin or MySQL command line.

## For New Installations

The `database.sql` file has been updated with VAT columns. New installations will automatically include VAT support.

## Example Calculation

- Fuel Price: $1.20 per liter
- Liters: 10
- Subtotal: $12.00
- VAT (5%): $0.60
- **Total: $12.60**

