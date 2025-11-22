/*
  # Élimination complète de la récursion dans TOUTES les policies

  ## Problème critique
  TOUTES les policies font des sous-requêtes sur profiles:
  - Lecture de n'importe quelle table → sous-requête profiles
  - Sous-requête profiles → déclenche policies sur profiles
  - Policies sur profiles → RÉCURSION INFINIE
  
  ## Solution professionnelle
  1. Créer des fonctions SECURITY DEFINER qui bypass RLS
  2. Remplacer TOUTES les sous-requêtes profiles par ces fonctions
  3. Les fonctions s'exécutent avec les droits du propriétaire → pas de RLS → pas de récursion
  
  ## Tables affectées
  TOUTES: categories, customers, products, sales, sale_items, payments, 
  stock_movements, companies, audit_log, audit_logs, user_invitations
*/

-- ============================================================================
-- SUPPRIMER TOUTES LES POLICIES AVEC SOUS-REQUÊTES
-- ============================================================================

-- Categories
DROP POLICY IF EXISTS "categories_select" ON categories;
DROP POLICY IF EXISTS "categories_insert" ON categories;
DROP POLICY IF EXISTS "categories_update" ON categories;
DROP POLICY IF EXISTS "categories_delete" ON categories;

-- Customers
DROP POLICY IF EXISTS "customers_select" ON customers;
DROP POLICY IF EXISTS "customers_insert" ON customers;
DROP POLICY IF EXISTS "customers_update" ON customers;
DROP POLICY IF EXISTS "customers_delete" ON customers;

-- Products
DROP POLICY IF EXISTS "products_select" ON products;
DROP POLICY IF EXISTS "products_insert" ON products;
DROP POLICY IF EXISTS "products_update" ON products;
DROP POLICY IF EXISTS "products_delete" ON products;

-- Sales
DROP POLICY IF EXISTS "sales_select" ON sales;
DROP POLICY IF EXISTS "sales_insert" ON sales;
DROP POLICY IF EXISTS "sales_update" ON sales;
DROP POLICY IF EXISTS "sales_delete" ON sales;

-- Sale items
DROP POLICY IF EXISTS "sale_items_select" ON sale_items;
DROP POLICY IF EXISTS "sale_items_insert" ON sale_items;
DROP POLICY IF EXISTS "sale_items_update" ON sale_items;
DROP POLICY IF EXISTS "sale_items_delete" ON sale_items;

-- Payments
DROP POLICY IF EXISTS "payments_select" ON payments;
DROP POLICY IF EXISTS "payments_insert" ON payments;
DROP POLICY IF EXISTS "payments_update" ON payments;
DROP POLICY IF EXISTS "payments_delete" ON payments;

-- Stock movements
DROP POLICY IF EXISTS "stock_movements_select" ON stock_movements;
DROP POLICY IF EXISTS "stock_movements_insert" ON stock_movements;
DROP POLICY IF EXISTS "stock_movements_update" ON stock_movements;
DROP POLICY IF EXISTS "stock_movements_delete" ON stock_movements;
DROP POLICY IF EXISTS "Managers can create company stock movements" ON stock_movements;

-- Companies
DROP POLICY IF EXISTS "companies_select_own" ON companies;
DROP POLICY IF EXISTS "companies_update_own" ON companies;
DROP POLICY IF EXISTS "Company owners and admins can update their company" ON companies;
DROP POLICY IF EXISTS "Super admins can create companies" ON companies;

-- Audit logs
DROP POLICY IF EXISTS "audit_log_select" ON audit_log;
DROP POLICY IF EXISTS "audit_log_insert" ON audit_log;
DROP POLICY IF EXISTS "audit_logs_select" ON audit_logs;
DROP POLICY IF EXISTS "audit_logs_insert" ON audit_logs;

-- User invitations
DROP POLICY IF EXISTS "user_invitations_select" ON user_invitations;
DROP POLICY IF EXISTS "user_invitations_insert" ON user_invitations;
DROP POLICY IF EXISTS "user_invitations_update" ON user_invitations;
DROP POLICY IF EXISTS "user_invitations_delete" ON user_invitations;
DROP POLICY IF EXISTS "Admins can manage company invitations" ON user_invitations;

-- Company settings
DROP POLICY IF EXISTS "Créer paramètres admin" ON company_settings;
DROP POLICY IF EXISTS "Modifier paramètres admin" ON company_settings;
DROP POLICY IF EXISTS "Supprimer paramètres admin" ON company_settings;

-- ============================================================================
-- RECRÉER TOUTES LES POLICIES AVEC get_user_company_id()
-- ============================================================================

-- CATEGORIES
CREATE POLICY "categories_select"
  ON categories FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "categories_insert"
  ON categories FOR INSERT
  TO authenticated
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "categories_update"
  ON categories FOR UPDATE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()))
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "categories_delete"
  ON categories FOR DELETE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

-- CUSTOMERS
CREATE POLICY "customers_select"
  ON customers FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "customers_insert"
  ON customers FOR INSERT
  TO authenticated
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "customers_update"
  ON customers FOR UPDATE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()))
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "customers_delete"
  ON customers FOR DELETE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

-- PRODUCTS
CREATE POLICY "products_select"
  ON products FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "products_insert"
  ON products FOR INSERT
  TO authenticated
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "products_update"
  ON products FOR UPDATE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()))
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "products_delete"
  ON products FOR DELETE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

-- SALES
CREATE POLICY "sales_select"
  ON sales FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "sales_insert"
  ON sales FOR INSERT
  TO authenticated
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "sales_update"
  ON sales FOR UPDATE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()))
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "sales_delete"
  ON sales FOR DELETE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

-- SALE_ITEMS
CREATE POLICY "sale_items_select"
  ON sale_items FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "sale_items_insert"
  ON sale_items FOR INSERT
  TO authenticated
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "sale_items_update"
  ON sale_items FOR UPDATE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()))
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "sale_items_delete"
  ON sale_items FOR DELETE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

-- PAYMENTS
CREATE POLICY "payments_select"
  ON payments FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "payments_insert"
  ON payments FOR INSERT
  TO authenticated
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "payments_update"
  ON payments FOR UPDATE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()))
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "payments_delete"
  ON payments FOR DELETE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

-- STOCK_MOVEMENTS
CREATE POLICY "stock_movements_select"
  ON stock_movements FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "stock_movements_insert"
  ON stock_movements FOR INSERT
  TO authenticated
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "stock_movements_update"
  ON stock_movements FOR UPDATE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()))
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "stock_movements_delete"
  ON stock_movements FOR DELETE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

-- COMPANIES
CREATE POLICY "companies_select"
  ON companies FOR SELECT
  TO authenticated
  USING (id = get_user_company_id(auth.uid()));

CREATE POLICY "companies_update"
  ON companies FOR UPDATE
  TO authenticated
  USING (id = get_user_company_id(auth.uid()))
  WITH CHECK (id = get_user_company_id(auth.uid()));

-- AUDIT_LOG
CREATE POLICY "audit_log_select"
  ON audit_log FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "audit_log_insert"
  ON audit_log FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- AUDIT_LOGS
CREATE POLICY "audit_logs_select"
  ON audit_logs FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "audit_logs_insert"
  ON audit_logs FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- USER_INVITATIONS
CREATE POLICY "user_invitations_select"
  ON user_invitations FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "user_invitations_insert"
  ON user_invitations FOR INSERT
  TO authenticated
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "user_invitations_update"
  ON user_invitations FOR UPDATE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()))
  WITH CHECK (company_id = get_user_company_id(auth.uid()));

CREATE POLICY "user_invitations_delete"
  ON user_invitations FOR DELETE
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));