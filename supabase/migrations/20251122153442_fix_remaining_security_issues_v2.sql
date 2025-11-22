/*
  # Correction des problèmes de sécurité restants

  ## Problèmes corrigés
  1. Suppression de la vue orphaned_auth_users (expose auth.users)
  2. Simplification des policies (une seule par action)
  3. Conservation des index essentiels pour le multi-tenant
  4. Suppression des index vraiment inutiles
*/

-- ============================================================================
-- 1. SUPPRIMER LA VUE orphaned_auth_users (EXPOSE auth.users)
-- ============================================================================

DROP VIEW IF EXISTS orphaned_auth_users;

-- Créer une fonction admin-only pour voir les orphelins
CREATE OR REPLACE FUNCTION get_orphaned_auth_users()
RETURNS TABLE (
  id uuid,
  email text,
  created_at timestamptz,
  last_sign_in_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM profiles
    WHERE profiles.id = auth.uid() AND profiles.role = 'super_admin'
  ) THEN
    RAISE EXCEPTION 'Permission denied. Super admin only.';
  END IF;

  RETURN QUERY
  SELECT 
    au.id,
    au.email,
    au.created_at,
    au.last_sign_in_at
  FROM auth.users au
  LEFT JOIN profiles p ON p.id = au.id
  WHERE p.id IS NULL;
END;
$$;

GRANT EXECUTE ON FUNCTION get_orphaned_auth_users() TO authenticated;

-- ============================================================================
-- 2. SIMPLIFIER LES POLICIES (UNE SEULE PAR ACTION)
-- ============================================================================

-- CATEGORIES
DROP POLICY IF EXISTS "Users can view company categories" ON categories;
DROP POLICY IF EXISTS "Managers can manage company categories" ON categories;
DROP POLICY IF EXISTS "Users view company categories" ON categories;
DROP POLICY IF EXISTS "Managers manage categories" ON categories;

CREATE POLICY "categories_select_policy"
  ON categories FOR SELECT
  TO authenticated
  USING (company_id = (SELECT get_user_company_id()));

CREATE POLICY "categories_insert_policy"
  ON categories FOR INSERT
  TO authenticated
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = categories.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "categories_update_policy"
  ON categories FOR UPDATE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = categories.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = categories.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "categories_delete_policy"
  ON categories FOR DELETE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = categories.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- PRODUCTS
DROP POLICY IF EXISTS "Users can view company products" ON products;
DROP POLICY IF EXISTS "Managers can manage company products" ON products;
DROP POLICY IF EXISTS "Users view company products" ON products;
DROP POLICY IF EXISTS "Managers manage products" ON products;

CREATE POLICY "products_select_policy"
  ON products FOR SELECT
  TO authenticated
  USING (company_id = (SELECT get_user_company_id()));

CREATE POLICY "products_insert_policy"
  ON products FOR INSERT
  TO authenticated
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = products.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "products_update_policy"
  ON products FOR UPDATE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = products.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = products.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "products_delete_policy"
  ON products FOR DELETE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = products.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- CUSTOMERS
DROP POLICY IF EXISTS "Users can view company customers" ON customers;
DROP POLICY IF EXISTS "Managers can manage company customers" ON customers;
DROP POLICY IF EXISTS "Users view company customers" ON customers;
DROP POLICY IF EXISTS "Managers manage customers" ON customers;

CREATE POLICY "customers_select_policy"
  ON customers FOR SELECT
  TO authenticated
  USING (company_id = (SELECT get_user_company_id()));

CREATE POLICY "customers_insert_policy"
  ON customers FOR INSERT
  TO authenticated
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = customers.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "customers_update_policy"
  ON customers FOR UPDATE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = customers.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = customers.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "customers_delete_policy"
  ON customers FOR DELETE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = customers.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- SALES
DROP POLICY IF EXISTS "Users can view company sales" ON sales;
DROP POLICY IF EXISTS "Managers can manage company sales" ON sales;
DROP POLICY IF EXISTS "Users view company sales" ON sales;
DROP POLICY IF EXISTS "Managers manage sales" ON sales;

CREATE POLICY "sales_select_policy"
  ON sales FOR SELECT
  TO authenticated
  USING (company_id = (SELECT get_user_company_id()));

CREATE POLICY "sales_insert_policy"
  ON sales FOR INSERT
  TO authenticated
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = sales.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "sales_update_policy"
  ON sales FOR UPDATE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = sales.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = sales.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "sales_delete_policy"
  ON sales FOR DELETE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = sales.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- SALE_ITEMS
DROP POLICY IF EXISTS "Users can view company sale items" ON sale_items;
DROP POLICY IF EXISTS "Managers can manage company sale items" ON sale_items;
DROP POLICY IF EXISTS "Users view company sale items" ON sale_items;
DROP POLICY IF EXISTS "Managers manage sale items" ON sale_items;

CREATE POLICY "sale_items_select_policy"
  ON sale_items FOR SELECT
  TO authenticated
  USING (company_id = (SELECT get_user_company_id()));

CREATE POLICY "sale_items_insert_policy"
  ON sale_items FOR INSERT
  TO authenticated
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = sale_items.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "sale_items_update_policy"
  ON sale_items FOR UPDATE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = sale_items.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = sale_items.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "sale_items_delete_policy"
  ON sale_items FOR DELETE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = sale_items.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- PAYMENTS
DROP POLICY IF EXISTS "Users can view company payments" ON payments;
DROP POLICY IF EXISTS "Managers can manage company payments" ON payments;
DROP POLICY IF EXISTS "Users view company payments" ON payments;
DROP POLICY IF EXISTS "Managers manage payments" ON payments;

CREATE POLICY "payments_select_policy"
  ON payments FOR SELECT
  TO authenticated
  USING (company_id = (SELECT get_user_company_id()));

CREATE POLICY "payments_insert_policy"
  ON payments FOR INSERT
  TO authenticated
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = payments.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "payments_update_policy"
  ON payments FOR UPDATE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = payments.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = payments.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

CREATE POLICY "payments_delete_policy"
  ON payments FOR DELETE
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid())
      AND profiles.company_id = payments.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- PROFILES
DROP POLICY IF EXISTS "Users can view company profiles" ON profiles;
DROP POLICY IF EXISTS "Company owners and admins can manage profiles" ON profiles;
DROP POLICY IF EXISTS "Super admins can manage all profiles" ON profiles;
DROP POLICY IF EXISTS "View company profiles" ON profiles;
DROP POLICY IF EXISTS "Admins manage profiles" ON profiles;
DROP POLICY IF EXISTS "Super admins all access" ON profiles;

CREATE POLICY "profiles_select_policy"
  ON profiles FOR SELECT
  TO authenticated
  USING (
    company_id = (SELECT get_user_company_id())
    OR id = (SELECT auth.uid())
    OR EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = (SELECT auth.uid()) AND p.role = 'super_admin'
    )
  );

CREATE POLICY "profiles_insert_policy"
  ON profiles FOR INSERT
  TO authenticated
  WITH CHECK (
    (
      company_id = (SELECT get_user_company_id())
      AND EXISTS (
        SELECT 1 FROM profiles p
        WHERE p.id = (SELECT auth.uid())
        AND p.company_id = profiles.company_id
        AND (p.is_company_owner = true OR p.role = 'admin')
      )
    )
    OR EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = (SELECT auth.uid()) AND p.role = 'super_admin'
    )
  );

CREATE POLICY "profiles_update_policy"
  ON profiles FOR UPDATE
  TO authenticated
  USING (
    (
      company_id = (SELECT get_user_company_id())
      AND EXISTS (
        SELECT 1 FROM profiles p
        WHERE p.id = (SELECT auth.uid())
        AND p.company_id = profiles.company_id
        AND (p.is_company_owner = true OR p.role = 'admin')
      )
    )
    OR EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = (SELECT auth.uid()) AND p.role = 'super_admin'
    )
  )
  WITH CHECK (
    (
      company_id = (SELECT get_user_company_id())
      AND EXISTS (
        SELECT 1 FROM profiles p
        WHERE p.id = (SELECT auth.uid())
        AND p.company_id = profiles.company_id
        AND (p.is_company_owner = true OR p.role = 'admin')
      )
    )
    OR EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = (SELECT auth.uid()) AND p.role = 'super_admin'
    )
  );

CREATE POLICY "profiles_delete_policy"
  ON profiles FOR DELETE
  TO authenticated
  USING (
    (
      company_id = (SELECT get_user_company_id())
      AND EXISTS (
        SELECT 1 FROM profiles p
        WHERE p.id = (SELECT auth.uid())
        AND p.company_id = profiles.company_id
        AND (p.is_company_owner = true OR p.role = 'admin')
      )
    )
    OR EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = (SELECT auth.uid()) AND p.role = 'super_admin'
    )
  );

-- COMPANIES
DROP POLICY IF EXISTS "Super admins can view all companies" ON companies;
DROP POLICY IF EXISTS "Users can view their own company" ON companies;
DROP POLICY IF EXISTS "View own company" ON companies;

CREATE POLICY "companies_select_policy"
  ON companies FOR SELECT
  TO authenticated
  USING (
    id = (SELECT get_user_company_id())
    OR EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (SELECT auth.uid()) AND profiles.role = 'super_admin'
    )
  );

-- ============================================================================
-- 3. SUPPRIMER LES INDEX INUTILES
-- ============================================================================

DROP INDEX IF EXISTS idx_profiles_created_by;
DROP INDEX IF EXISTS idx_categories_created_by;
DROP INDEX IF EXISTS idx_products_created_by;
DROP INDEX IF EXISTS idx_customers_created_by;
DROP INDEX IF EXISTS idx_sales_created_by;
DROP INDEX IF EXISTS idx_profiles_active_role;
DROP INDEX IF EXISTS idx_sales_company_created;
DROP INDEX IF EXISTS idx_products_category_id_fk;
DROP INDEX IF EXISTS idx_sales_customer_id_fk;
DROP INDEX IF EXISTS idx_stock_movements_user_id;
DROP INDEX IF EXISTS idx_audit_logs_user_id;
DROP INDEX IF EXISTS idx_payments_user_id;
DROP INDEX IF EXISTS idx_sales_user_id;
DROP INDEX IF EXISTS idx_companies_created_by;

-- ============================================================================
-- 4. COMMENTAIRES SUR LES INDEX ESSENTIELS
-- ============================================================================

COMMENT ON INDEX idx_profiles_company IS 'ESSENTIEL: Isolation multi-tenant RLS. Ne pas supprimer.';
COMMENT ON INDEX idx_products_company_id IS 'ESSENTIEL: Isolation multi-tenant. Ne pas supprimer.';
COMMENT ON INDEX idx_categories_company_id IS 'ESSENTIEL: Isolation multi-tenant. Ne pas supprimer.';
COMMENT ON INDEX idx_customers_company_id IS 'ESSENTIEL: Isolation multi-tenant. Ne pas supprimer.';
COMMENT ON INDEX idx_sales_company_id IS 'ESSENTIEL: Isolation multi-tenant. Ne pas supprimer.';
COMMENT ON INDEX idx_payments_company_id IS 'ESSENTIEL: Isolation multi-tenant. Ne pas supprimer.';
COMMENT ON INDEX idx_sale_items_company_id IS 'ESSENTIEL: Isolation multi-tenant. Ne pas supprimer.';
COMMENT ON INDEX idx_stock_movements_company_id IS 'ESSENTIEL: Isolation multi-tenant. Ne pas supprimer.';
COMMENT ON INDEX idx_payments_sale_id IS 'ESSENTIEL: Performance jointures sales. Ne pas supprimer.';
COMMENT ON INDEX idx_sale_items_sale_id IS 'ESSENTIEL: Performance jointures sales. Ne pas supprimer.';
COMMENT ON INDEX idx_sale_items_product_id IS 'ESSENTIEL: Performance jointures products. Ne pas supprimer.';
COMMENT ON INDEX idx_stock_movements_product_id IS 'ESSENTIEL: Performance mouvements stock. Ne pas supprimer.';
COMMENT ON INDEX idx_companies_slug IS 'ESSENTIEL: Lookup entreprises par URL. Ne pas supprimer.';
COMMENT ON INDEX idx_companies_is_active IS 'ESSENTIEL: Filtrage entreprises actives. Ne pas supprimer.';
COMMENT ON INDEX idx_products_company_stock IS 'ESSENTIEL: Alertes stock bas. Ne pas supprimer.';
COMMENT ON INDEX idx_profiles_company_role IS 'ESSENTIEL: Vérifications permissions. Ne pas supprimer.';