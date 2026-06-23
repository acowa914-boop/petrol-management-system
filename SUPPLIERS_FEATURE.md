# Fuel Suppliers Module Documentation

## Overview
The Fuel Suppliers module allows you to manage companies or individuals that supply fuel to your petrol stations (branches). Each supplier can supply fuel to one or more branches, and you can track all supplier information including contact details, financial information, and branch assignments.

## Features

### 1. Supplier Management
- **Create Suppliers**: Add new fuel suppliers with complete information
- **Edit Suppliers**: Update supplier details, financial information, and branch assignments
- **View Suppliers**: List all suppliers with their assigned branches and statistics
- **Deactivate Suppliers**: Soft delete suppliers (set status to inactive)
- **Filter by Branch**: View suppliers assigned to specific branches (admin only)

### 2. Branch Assignment
- **Multiple Branch Support**: Suppliers can supply to multiple branches
- **Branch Assignment Page**: Dedicated page to manage branch assignments
- **Branch Filtering**: View suppliers filtered by branch

### 3. Supplier Information
- **Basic Information**:
  - Supplier Code (unique identifier)
  - Supplier Name
  - Supplier Type (Company/Individual)
  - Contact Person
  
- **Contact Details**:
  - Email
  - Phone
  - Mobile
  - Address
  - City
  - Country
  
- **Financial Information**:
  - Tax ID
  - Account Number
  - Bank Name
  - Payment Terms
  - Notes

### 4. Statistics
- **Total Branches**: Number of branches assigned to each supplier
- **Total Deliveries**: Number of delivery records (future feature)

## Installation

### Step 1: Run Database Migration
Execute the migration SQL file to create the necessary tables:

```sql
SOURCE migrations/add_fuel_suppliers.sql;
```

Or import it through phpMyAdmin or your MySQL client.

The migration will create:
1. `fuel_suppliers` table - Main supplier information
2. `branch_suppliers` table - Many-to-many relationship between branches and suppliers
3. `fuel_deliveries` table - Optional table for tracking fuel deliveries (future feature)

### Step 2: Access the Module
1. Log in as Manager or Admin
2. Navigate to **Fuel Suppliers** in the sidebar menu
3. Click **Add New Supplier** to create your first supplier

## Usage

### Creating a New Supplier

1. Go to **Fuel Suppliers** → **Add New Supplier**
2. Fill in required fields:
   - **Supplier Code**: Unique identifier (e.g., SUP001)
   - **Supplier Name**: Company or individual name
   - **Supplier Type**: Select Company or Individual
   - **Assign to Branches**: Select at least one branch
3. Optionally fill in:
   - Contact information
   - Address details
   - Financial information
   - Payment terms
   - Notes
4. Click **Save Supplier**

### Editing a Supplier

1. Go to **Fuel Suppliers** → Click on supplier's action menu (three dots)
2. Select **Edit**
3. Update any fields
4. Modify branch assignments if needed
5. Click **Update Supplier**

### Assigning Branches to Supplier

1. Go to **Fuel Suppliers** → Click on supplier's action menu
2. Select **Assign Branches**
3. Check/uncheck branches as needed
4. Click **Save Branch Assignments**

**Note**: You can also assign branches directly from the Edit Supplier page.

### Filtering Suppliers by Branch (Admin Only)

1. Go to **Fuel Suppliers**
2. Use the **Filter by Branch** dropdown
3. Select a branch to view only suppliers assigned to that branch
4. Click **Clear Filter** to view all suppliers

### Deactivating a Supplier

1. Go to **Fuel Suppliers** → Click on supplier's action menu (three dots)
2. Select **Deactivate** (admin only)
3. Confirm the action

**Note**: Suppliers with delivery records cannot be deleted, only deactivated.

## Database Schema

### Table: `fuel_suppliers`
Stores main supplier information:
- Basic details (code, name, type)
- Contact information
- Financial information
- Status and timestamps

### Table: `branch_suppliers`
Many-to-many relationship table:
- Links suppliers to branches
- Tracks assignment status
- Ensures unique branch-supplier combinations

### Table: `fuel_deliveries` (Optional - Future Feature)
For tracking fuel deliveries:
- Delivery number
- Branch and supplier references
- Fuel type and quantity
- Pricing and payment information
- Invoice tracking

## Access Control

- **Manager Role**: Can create, edit, and view suppliers
- **Admin Role**: Full access including deactivation and branch filtering
- **Staff Role**: No access (requires manager or admin role)

## Branch Filtering

- **Admin Users**: Can see all suppliers and filter by any branch
- **Manager/Staff Users**: See only suppliers assigned to their branch
- Branch filtering is automatically applied based on user's role and assigned branch

## Future Enhancements

Potential improvements:
- Fuel delivery tracking and management
- Purchase order management
- Invoice management
- Payment tracking
- Supplier performance reports
- Delivery schedule management
- Supplier ratings and reviews

## Troubleshooting

### Issue: "Cannot delete supplier that has delivery records"
**Solution**: 
- Deactivate the supplier instead of deleting
- Or delete delivery records first (if implemented)

### Issue: "No active branches available"
**Solution**: 
- Create at least one branch before creating suppliers
- Go to Branches → Add New Branch

### Issue: Supplier not showing in list
**Solution**:
- Check that supplier is assigned to your branch
- Verify supplier status is "active"
- Check branch filter settings

## Related Modules

- **Branches**: Manage petrol stations/branches
- **Fuel Management**: Manage fuel types and stock
- **Sales**: Track fuel sales (future: link to suppliers)
