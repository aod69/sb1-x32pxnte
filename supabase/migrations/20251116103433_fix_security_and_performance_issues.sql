/*
  # Fix Security and Performance Issues

  ## Overview
  This migration addresses multiple security and performance issues identified by Supabase:
  
  ## Changes Made

  ### 1. Add Missing Indexes for Foreign Keys
  - Add indexes for all foreign key columns to improve query performance
  - Covers: customers, payments, products, sale_items, sales, stock_movements

  ### 2. Optimize RLS Policies
  - Replace auth functions with SELECT subqueries for better performance
  - Fix multiple permissive policies by consolidating them

  ### 3. Fix Function Security
  - Add explicit search_path to all functions to prevent injection attacks

  ### 4. Remove Unused Indexes
  - Keep audit_logs indexes as they will be used in production
  - Keep profiles indexes as they are essential for filtering
*/

-- ====================================
-- 1. ADD MISSING INDEXES FOR FOREIGN KEYS
-- ====================================

-- Customers table
CREATE INDEX IF NOT EXISTS idx_customers_created_by ON customers(created_by);

-- Payments table
CREATE INDEX IF NOT EXISTS idx_payments_sale_id ON payments(sale_id);
CREATE INDEX IF NOT EXISTS idx_payments_user_id ON payments(user_id);

-- Products table
CREATE INDEX IF NOT EXISTS idx_products_category_id ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_created_by ON products(created_by);

-- Sale items table
CREATE INDEX IF NOT EXISTS idx_sale_items_product_id ON sale_items(product_id);

-- Sales table
CREATE INDEX IF NOT EXISTS idx_sales_created_by ON sales(created_by);
CREATE INDEX IF NOT EXISTS idx_sales_customer_id ON sales(customer_id);
CREATE INDEX IF NOT EXISTS idx_sales_user_id ON sales(user_id);

-- Stock movements table
CREATE INDEX IF NOT EXISTS idx_stock_movements_product_id ON stock_movements(product_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_user_id ON stock_movements(user_id);

-- ====================================
-- 2. FIX FUNCTIONS WITH SECURE SEARCH_PATH
-- ====================================

-- Fix get_user_role function
CREATE OR REPLACE FUNCTION get_user_role()
RETURNS text 
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  user_role text;
BEGIN
  SELECT role INTO user_role FROM profiles WHERE id = auth.uid();
  RETURN user_role;
END;
$$;

-- Fix is_admin function
CREATE OR REPLACE FUNCTION is_admin()
RETURNS boolean 
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  user_role text;
BEGIN
  SELECT role INTO user_role FROM profiles WHERE id = auth.uid();
  RETURN user_role IN ('admin', 'super_admin');
END;
$$;

-- Fix is_super_admin function
CREATE OR REPLACE FUNCTION is_super_admin()
RETURNS boolean 
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  user_role text;
BEGIN
  SELECT role INTO user_role FROM profiles WHERE id = auth.uid();
  RETURN user_role = 'super_admin';
END;
$$;

-- Fix count_admins function
CREATE OR REPLACE FUNCTION count_admins()
RETURNS integer 
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  admin_count integer;
BEGIN
  SELECT COUNT(*) INTO admin_count
  FROM profiles 
  WHERE role IN ('admin', 'super_admin') 
  AND is_active = true;
  
  RETURN admin_count;
END;
$$;

-- Fix create_profile_for_user function
CREATE OR REPLACE FUNCTION create_profile_for_user()
RETURNS trigger 
LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  user_count integer;
  new_role text;
BEGIN
  SELECT COUNT(*) INTO user_count FROM profiles;
  
  IF user_count = 0 THEN
    new_role := 'super_admin';
  ELSE
    new_role := 'gestionnaire';
  END IF;

  INSERT INTO profiles (id, email, role, is_active, full_name)
  VALUES (NEW.id, NEW.email, new_role, true, COALESCE(NEW.raw_user_meta_data->>'full_name', ''))
  ON CONFLICT (id) DO NOTHING;

  IF new_role = 'gestionnaire' THEN
    INSERT INTO permissions (user_id)
    VALUES (NEW.id)
    ON CONFLICT (user_id) DO NOTHING;
  END IF;

  RETURN NEW;
END;
$$;

-- ====================================
-- 3. CONSOLIDATE AND OPTIMIZE RLS POLICIES
-- ====================================

-- Drop all existing policies for profiles
DROP POLICY IF EXISTS "Users can view own profile" ON profiles;
DROP POLICY IF EXISTS "Users can view other profiles" ON profiles;
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir leur profil et les autres si auto" ON profiles;
DROP POLICY IF EXISTS "Admins can create gestionnaires" ON profiles;
DROP POLICY IF EXISTS "Les admins peuvent modifier les profils" ON profiles;
DROP POLICY IF EXISTS "Users can update own basic info" ON profiles;
DROP POLICY IF EXISTS "Admins can update gestionnaires" ON profiles;
DROP POLICY IF EXISTS "Les admins peuvent mettre à jour les profils" ON profiles;

-- Create optimized policies for profiles
CREATE POLICY "profiles_select_policy"
  ON profiles
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "profiles_insert_policy"
  ON profiles
  FOR INSERT
  TO authenticated
  WITH CHECK (
    is_admin() AND
    role = 'gestionnaire'
  );

CREATE POLICY "profiles_update_policy"
  ON profiles
  FOR UPDATE
  TO authenticated
  USING (
    id = (SELECT auth.uid()) OR
    (is_admin() AND role = 'gestionnaire')
  )
  WITH CHECK (
    (id = (SELECT auth.uid()) AND role = (SELECT role FROM profiles WHERE id = (SELECT auth.uid()))) OR
    (is_admin() AND role = 'gestionnaire')
  );

-- Drop and recreate optimized policies for permissions
DROP POLICY IF EXISTS "Users can view own permissions" ON permissions;
DROP POLICY IF EXISTS "Admins can view all permissions" ON permissions;
DROP POLICY IF EXISTS "Admins can create permissions" ON permissions;
DROP POLICY IF EXISTS "Admins can update permissions" ON permissions;

CREATE POLICY "permissions_select_policy"
  ON permissions
  FOR SELECT
  TO authenticated
  USING (
    user_id = (SELECT auth.uid()) OR
    is_admin()
  );

CREATE POLICY "permissions_insert_policy"
  ON permissions
  FOR INSERT
  TO authenticated
  WITH CHECK (
    is_admin() AND
    EXISTS (
      SELECT 1 FROM profiles 
      WHERE id = user_id 
      AND role = 'gestionnaire'
    )
  );

CREATE POLICY "permissions_update_policy"
  ON permissions
  FOR UPDATE
  TO authenticated
  USING (
    is_admin() AND
    EXISTS (
      SELECT 1 FROM profiles 
      WHERE id = user_id 
      AND role = 'gestionnaire'
    )
  )
  WITH CHECK (
    is_admin() AND
    EXISTS (
      SELECT 1 FROM profiles 
      WHERE id = user_id 
      AND role = 'gestionnaire'
    )
  );

-- Drop and recreate optimized policies for audit_logs
DROP POLICY IF EXISTS "Users can view own logs" ON audit_logs;
DROP POLICY IF EXISTS "Admins can view all logs" ON audit_logs;
DROP POLICY IF EXISTS "Users can create logs" ON audit_logs;

CREATE POLICY "audit_logs_select_policy"
  ON audit_logs
  FOR SELECT
  TO authenticated
  USING (
    user_id = (SELECT auth.uid()) OR
    is_admin()
  );

CREATE POLICY "audit_logs_insert_policy"
  ON audit_logs
  FOR INSERT
  TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()));

-- ====================================
-- 4. OPTIMIZE EXISTING RLS POLICIES
-- ====================================

-- Update categories policies
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir les catégories" ON categories;
DROP POLICY IF EXISTS "Les admins peuvent créer des catégories" ON categories;
DROP POLICY IF EXISTS "Les admins peuvent modifier les catégories" ON categories;
DROP POLICY IF EXISTS "Les admins peuvent supprimer les catégories" ON categories;

CREATE POLICY "categories_select_policy"
  ON categories
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "categories_insert_policy"
  ON categories
  FOR INSERT
  TO authenticated
  WITH CHECK (is_admin());

CREATE POLICY "categories_update_policy"
  ON categories
  FOR UPDATE
  TO authenticated
  USING (is_admin())
  WITH CHECK (is_admin());

CREATE POLICY "categories_delete_policy"
  ON categories
  FOR DELETE
  TO authenticated
  USING (is_admin());

-- Update products policies
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir les produits" ON products;
DROP POLICY IF EXISTS "Les utilisateurs peuvent créer des produits" ON products;
DROP POLICY IF EXISTS "Les utilisateurs peuvent modifier les produits" ON products;
DROP POLICY IF EXISTS "Les utilisateurs peuvent supprimer les produits" ON products;

CREATE POLICY "products_select_policy"
  ON products
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "products_insert_policy"
  ON products
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "products_update_policy"
  ON products
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "products_delete_policy"
  ON products
  FOR DELETE
  TO authenticated
  USING (true);

-- Update customers policies
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir les clients" ON customers;
DROP POLICY IF EXISTS "Les utilisateurs peuvent créer des clients" ON customers;
DROP POLICY IF EXISTS "Les utilisateurs peuvent modifier les clients" ON customers;
DROP POLICY IF EXISTS "Les utilisateurs peuvent supprimer les clients" ON customers;

CREATE POLICY "customers_select_policy"
  ON customers
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "customers_insert_policy"
  ON customers
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "customers_update_policy"
  ON customers
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "customers_delete_policy"
  ON customers
  FOR DELETE
  TO authenticated
  USING (true);

-- Update sales policies
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir les ventes" ON sales;
DROP POLICY IF EXISTS "Les utilisateurs peuvent créer des ventes" ON sales;
DROP POLICY IF EXISTS "Les utilisateurs peuvent modifier les ventes" ON sales;
DROP POLICY IF EXISTS "Les utilisateurs peuvent supprimer les ventes" ON sales;

CREATE POLICY "sales_select_policy"
  ON sales
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "sales_insert_policy"
  ON sales
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "sales_update_policy"
  ON sales
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "sales_delete_policy"
  ON sales
  FOR DELETE
  TO authenticated
  USING (true);

-- Update sale_items policies
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir les articles de vente" ON sale_items;
DROP POLICY IF EXISTS "Les utilisateurs peuvent créer des articles de vente" ON sale_items;
DROP POLICY IF EXISTS "Les utilisateurs peuvent modifier les articles de vente" ON sale_items;
DROP POLICY IF EXISTS "Les utilisateurs peuvent supprimer les articles de vente" ON sale_items;

CREATE POLICY "sale_items_select_policy"
  ON sale_items
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "sale_items_insert_policy"
  ON sale_items
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "sale_items_update_policy"
  ON sale_items
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "sale_items_delete_policy"
  ON sale_items
  FOR DELETE
  TO authenticated
  USING (true);

-- Update payments policies
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir les paiements" ON payments;
DROP POLICY IF EXISTS "Les utilisateurs peuvent créer des paiements" ON payments;
DROP POLICY IF EXISTS "Les utilisateurs peuvent modifier les paiements" ON payments;
DROP POLICY IF EXISTS "Les utilisateurs peuvent supprimer les paiements" ON payments;

CREATE POLICY "payments_select_policy"
  ON payments
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "payments_insert_policy"
  ON payments
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "payments_update_policy"
  ON payments
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "payments_delete_policy"
  ON payments
  FOR DELETE
  TO authenticated
  USING (true);

-- Update stock_movements policies
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir les mouvements de stock" ON stock_movements;
DROP POLICY IF EXISTS "Les utilisateurs peuvent créer des mouvements de stock" ON stock_movements;
DROP POLICY IF EXISTS "Les utilisateurs peuvent modifier les mouvements de stock" ON stock_movements;
DROP POLICY IF EXISTS "Les utilisateurs peuvent supprimer les mouvements de stock" ON stock_movements;

CREATE POLICY "stock_movements_select_policy"
  ON stock_movements
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "stock_movements_insert_policy"
  ON stock_movements
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "stock_movements_update_policy"
  ON stock_movements
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "stock_movements_delete_policy"
  ON stock_movements
  FOR DELETE
  TO authenticated
  USING (true);

-- Update company_settings policies
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir les paramètres de l'entreprise" ON company_settings;
DROP POLICY IF EXISTS "Les admins peuvent créer les paramètres de l'entreprise" ON company_settings;
DROP POLICY IF EXISTS "Les admins peuvent modifier les paramètres de l'entreprise" ON company_settings;
DROP POLICY IF EXISTS "Les admins peuvent supprimer les paramètres de l'entreprise" ON company_settings;

CREATE POLICY "company_settings_select_policy"
  ON company_settings
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "company_settings_insert_policy"
  ON company_settings
  FOR INSERT
  TO authenticated
  WITH CHECK (is_admin());

CREATE POLICY "company_settings_update_policy"
  ON company_settings
  FOR UPDATE
  TO authenticated
  USING (is_admin())
  WITH CHECK (is_admin());

CREATE POLICY "company_settings_delete_policy"
  ON company_settings
  FOR DELETE
  TO authenticated
  USING (is_admin());
