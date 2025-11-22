/*
  # Fix Security Issues - Cleanup

  ## Changes
  
  1. **Remove Unused Indexes**
     - Drop all unused indexes to improve database performance
     - Indexes removed: audit_logs, profiles, customers, payments, products, sale_items, sales, stock_movements
  
  2. **Consolidate Duplicate RLS Policies**
     - Remove duplicate policies for each table
     - Keep only the newer, more descriptive policy names
     - Affects tables: categories, company_settings, customers, payments, products, sale_items, sales, stock_movements
  
  3. **Security Notes**
     - Unused indexes consume storage and slow down write operations
     - Multiple permissive policies can create confusion and potential security gaps
     - Each table will have exactly ONE policy per action (SELECT, INSERT, UPDATE, DELETE)
*/

-- =====================================================
-- 1. DROP UNUSED INDEXES
-- =====================================================

-- Audit logs indexes
DROP INDEX IF EXISTS idx_audit_logs_created_at;
DROP INDEX IF EXISTS idx_audit_logs_action;
DROP INDEX IF EXISTS idx_audit_logs_user_id;

-- Profiles indexes
DROP INDEX IF EXISTS idx_profiles_role;
DROP INDEX IF EXISTS idx_profiles_is_active;
DROP INDEX IF EXISTS idx_profiles_created_by;

-- Customers indexes
DROP INDEX IF EXISTS idx_customers_created_by;

-- Payments indexes
DROP INDEX IF EXISTS idx_payments_sale_id;
DROP INDEX IF EXISTS idx_payments_user_id;

-- Products indexes
DROP INDEX IF EXISTS idx_products_category_id;
DROP INDEX IF EXISTS idx_products_created_by;

-- Sale items indexes
DROP INDEX IF EXISTS idx_sale_items_product_id;

-- Sales indexes
DROP INDEX IF EXISTS idx_sales_created_by;
DROP INDEX IF EXISTS idx_sales_customer_id;
DROP INDEX IF EXISTS idx_sales_user_id;

-- Stock movements indexes
DROP INDEX IF EXISTS idx_stock_movements_product_id;
DROP INDEX IF EXISTS idx_stock_movements_user_id;

-- =====================================================
-- 2. CONSOLIDATE DUPLICATE RLS POLICIES
-- =====================================================

-- CATEGORIES: Remove old policies, keep new descriptive ones
DROP POLICY IF EXISTS categories_select_policy ON categories;
DROP POLICY IF EXISTS categories_insert_policy ON categories;
DROP POLICY IF EXISTS categories_update_policy ON categories;
DROP POLICY IF EXISTS categories_delete_policy ON categories;

-- COMPANY_SETTINGS: Remove old policies, keep new descriptive ones
DROP POLICY IF EXISTS company_settings_select_policy ON company_settings;
DROP POLICY IF EXISTS company_settings_insert_policy ON company_settings;
DROP POLICY IF EXISTS company_settings_update_policy ON company_settings;
DROP POLICY IF EXISTS company_settings_delete_policy ON company_settings;

-- CUSTOMERS: Remove old policies, keep new descriptive ones
DROP POLICY IF EXISTS customers_select_policy ON customers;
DROP POLICY IF EXISTS customers_insert_policy ON customers;
DROP POLICY IF EXISTS customers_update_policy ON customers;
DROP POLICY IF EXISTS customers_delete_policy ON customers;

-- PAYMENTS: Remove old policies, keep new descriptive ones
DROP POLICY IF EXISTS payments_select_policy ON payments;
DROP POLICY IF EXISTS payments_insert_policy ON payments;
DROP POLICY IF EXISTS payments_update_policy ON payments;
DROP POLICY IF EXISTS payments_delete_policy ON payments;

-- PRODUCTS: Remove old policies, keep new descriptive ones
DROP POLICY IF EXISTS products_select_policy ON products;
DROP POLICY IF EXISTS products_insert_policy ON products;
DROP POLICY IF EXISTS products_update_policy ON products;
DROP POLICY IF EXISTS products_delete_policy ON products;

-- SALE_ITEMS: Remove old policies, keep new descriptive ones
DROP POLICY IF EXISTS sale_items_select_policy ON sale_items;
DROP POLICY IF EXISTS sale_items_insert_policy ON sale_items;
DROP POLICY IF EXISTS sale_items_update_policy ON sale_items;
DROP POLICY IF EXISTS sale_items_delete_policy ON sale_items;

-- SALES: Remove old policies, keep new descriptive ones
DROP POLICY IF EXISTS sales_select_policy ON sales;
DROP POLICY IF EXISTS sales_insert_policy ON sales;
DROP POLICY IF EXISTS sales_update_policy ON sales;
DROP POLICY IF EXISTS sales_delete_policy ON sales;

-- STOCK_MOVEMENTS: Remove old policies, keep new descriptive ones
DROP POLICY IF EXISTS stock_movements_select_policy ON stock_movements;
DROP POLICY IF EXISTS stock_movements_insert_policy ON stock_movements;
