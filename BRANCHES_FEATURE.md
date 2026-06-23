# Branches Feature Documentation

## Overview
The Branches feature allows the petrol management system to work with multiple petrol stations (branches). Each branch has its own separate:
- Accounting (sales, revenue)
- Stock (fuel inventory)
- Staff (branch-specific employees)

All branches are managed from a single centralized system.

## Features

### 1. Branch Management
- **Access**: Admin only
- **Location**: `Branches` menu item in the sidebar
- **Functions**:
  - Create new branches
  - Edit branch details (name, address, phone, email, manager)
  - View branch statistics (total sales, staff count, fuel types, stock)
  - Activate/Deactivate branches

### 2. Branch-Based Data Isolation
- **Fuel Stock**: Each branch maintains its own fuel inventory
- **Sales**: All sales are tracked per branch
- **Staff**: Staff members are assigned to specific branches
- **Reports**: Reports can be filtered by branch

### 3. User Access Control
- **Admin Users**: 
  - Can access all branches
  - Can switch between branches using the branch selector in the header
  - Branch ID is NULL in the database (allows access to all)
  
- **Manager/Staff Users**:
  - Assigned to a specific branch
  - Can only view/edit data from their assigned branch
  - Branch ID is set in their user record

### 4. Branch Selector
- Located in the header (top right)
- Only visible to Admin users with multiple branches
- Allows switching between branches to view/manage different branch data
- Current branch is displayed for all users

## Installation

### Step 1: Run Database Migration
Execute the migration SQL file to add the branches table and update existing tables:

```sql
SOURCE migrations/add_branches_feature.sql;
```

Or import it through phpMyAdmin or your MySQL client.

The migration will:
1. Create the `branches` table
2. Add `branch_id` column to `users`, `fuel`, `sales`, and `staff` tables
3. Create a default "Main Branch" for existing data
4. Assign all existing data to the default branch

### Step 2: Create Your First Branch
1. Log in as admin
2. Navigate to **Branches** in the sidebar
3. Click **Add New Branch**
4. Fill in branch details:
   - Branch Code (e.g., BR001)
   - Branch Name
   - Address
   - Phone, Email (optional)
   - Manager Name (optional)

### Step 3: Assign Users to Branches
- **Admin users**: Leave branch_id as NULL (they can access all branches)
- **Other users**: Edit the user record and assign them to a branch

### Step 4: Migrate Existing Data (if needed)
If you have existing data:
1. All existing fuel, sales, and staff will be assigned to the default "Main Branch"
2. You can reassign them to different branches through the edit forms

## Usage

### For Administrators

#### Creating a New Branch
1. Go to **Branches** → **Add New Branch**
2. Enter branch code (must be unique)
3. Fill in branch details
4. Click **Save Branch**

#### Switching Branches
1. Use the branch selector dropdown in the header
2. Select the branch you want to view/manage
3. All data shown will be filtered for that branch

#### Managing Branch Data
- When viewing Dashboard, Sales, Fuel, Staff, or Reports, data is automatically filtered by the selected branch
- You can still see all branches when switching using the selector

### For Managers/Staff

#### Working with Your Branch
- You can only view/edit data from your assigned branch
- The current branch is displayed in the header
- All sales, stock, and staff lists show only your branch's data

#### Creating Sales
- New sales are automatically associated with your branch
- You can only select fuel types and staff from your branch

#### Managing Fuel Stock
- Fuel stock is managed per branch
- Each branch has its own inventory levels
- Low stock alerts are branch-specific

## Database Schema

### New Table: `branches`
```sql
CREATE TABLE branches (
    id INT AUTO_INCREMENT PRIMARY KEY,
    branch_code VARCHAR(20) UNIQUE NOT NULL,
    branch_name VARCHAR(100) NOT NULL,
    address TEXT,
    phone VARCHAR(20),
    email VARCHAR(100),
    manager_name VARCHAR(100),
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

### Modified Tables
- `users`: Added `branch_id` (NULL for admin, branch ID for others)
- `fuel`: Added `branch_id` (NOT NULL, each fuel type belongs to a branch)
- `sales`: Added `branch_id` (NOT NULL, each sale belongs to a branch)
- `staff`: Added `branch_id` (NOT NULL, each staff member belongs to a branch)

## Security Notes

1. **Data Isolation**: Branch filtering is enforced at the application level. Users can only access data from their assigned branch (or all branches for admin).

2. **Admin Privileges**: Admin users have branch_id = NULL, allowing them to see all branches. The branch selector allows them to filter their view.

3. **SQL Injection Protection**: All queries use prepared statements with branch filtering to prevent unauthorized data access.

## Troubleshooting

### Issue: "No branch assigned" error
**Solution**: 
- For admin: This shouldn't happen, but if it does, check that at least one branch exists
- For other users: Assign them to a branch via the user management (or edit staff member)

### Issue: Can't see any data after migration
**Solution**: 
- Check that existing data was assigned to the default branch
- Run: `SELECT * FROM branches WHERE branch_code = 'BR001';`
- Check that fuel, sales, and staff have branch_id set

### Issue: Branch selector not showing
**Solution**:
- Only visible to admin users
- Must have at least 2 active branches
- Check user role and branch count

## Future Enhancements

Potential improvements:
- Branch-to-branch stock transfers
- Consolidated reports across all branches
- Branch performance comparisons
- Multi-branch inventory management
- Branch-specific pricing rules
