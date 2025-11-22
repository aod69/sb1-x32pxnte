/*
  # Mise à jour des RLS Policies pour Multi-Tenant

  ## Description
  Mise à jour complète de toutes les RLS policies pour assurer l'isolation des données
  par entreprise. Chaque utilisateur ne voit que les données de son entreprise.

  ## Stratégie de sécurité
  1. Isolation stricte par company_id
  2. Super admins : accès multi-entreprise
  3. Propriétaires d'entreprise : accès complet à leur entreprise
  4. Admins/Gestionnaires : accès limité à leur entreprise
  5. Utilisation de la fonction get_user_company_id() pour performance

  ## Tables mises à jour
  - companies
  - profiles
  - categories
  - products
  - customers
  - sales
  - sale_items
  - payments
  - stock_movements
  - audit_log / audit_logs
  - user_invitations
*/

-- ============================================================================
-- SUPPRESSION DES ANCIENNES POLICIES
-- ============================================================================

-- Companies
DROP POLICY IF EXISTS "Super admins can view all companies" ON companies;
DROP POLICY IF EXISTS "Users can view their own company" ON companies;
DROP POLICY IF EXISTS "Company owners can update their company" ON companies;
DROP POLICY IF EXISTS "Super admins can manage all companies" ON companies;
DROP POLICY IF EXISTS "Tous peuvent voir les paramètres entreprise" ON companies;
DROP POLICY IF EXISTS "Seuls les admins peuvent modifier les paramètres" ON companies;

-- Profiles
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir tous les profils" ON profiles;
DROP POLICY IF EXISTS "Les admins peuvent tout gérer sur les profils" ON profiles;
DROP POLICY IF EXISTS "Users can view own profile" ON profiles;
DROP POLICY IF EXISTS "Super admins can view all profiles" ON profiles;
DROP POLICY IF EXISTS "Company users can view company profiles" ON profiles;
DROP POLICY IF EXISTS "Company owners and admins can manage profiles" ON profiles;

-- Categories
DROP POLICY IF EXISTS "Tous peuvent voir les catégories" ON categories;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les catégories" ON categories;
DROP POLICY IF EXISTS "Company users can view categories" ON categories;
DROP POLICY IF EXISTS "Company managers can manage categories" ON categories;

-- Products
DROP POLICY IF EXISTS "Tous peuvent voir les produits" ON products;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les produits" ON products;
DROP POLICY IF EXISTS "Company users can view products" ON products;
DROP POLICY IF EXISTS "Company managers can manage products" ON products;

-- Customers
DROP POLICY IF EXISTS "Tous peuvent voir les clients" ON customers;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les clients" ON customers;
DROP POLICY IF EXISTS "Company users can view customers" ON customers;
DROP POLICY IF EXISTS "Company managers can manage customers" ON customers;

-- Sales
DROP POLICY IF EXISTS "Tous peuvent voir les ventes" ON sales;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les ventes" ON sales;
DROP POLICY IF EXISTS "Company users can view sales" ON sales;
DROP POLICY IF EXISTS "Company managers can manage sales" ON sales;

-- Sale Items
DROP POLICY IF EXISTS "Tous peuvent voir les articles de vente" ON sale_items;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les articles de vente" ON sale_items;
DROP POLICY IF EXISTS "Company users can view sale items" ON sale_items;
DROP POLICY IF EXISTS "Company managers can manage sale items" ON sale_items;

-- Payments
DROP POLICY IF EXISTS "Tous peuvent voir les paiements" ON payments;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les paiements" ON payments;
DROP POLICY IF EXISTS "Company users can view payments" ON payments;
DROP POLICY IF EXISTS "Company managers can manage payments" ON payments;

-- Stock Movements
DROP POLICY IF EXISTS "Tous peuvent voir les mouvements de stock" ON stock_movements;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent créer des mouvements" ON stock_movements;
DROP POLICY IF EXISTS "Company users can view stock movements" ON stock_movements;
DROP POLICY IF EXISTS "Company managers can create stock movements" ON stock_movements;

-- ============================================================================
-- NOUVELLES POLICIES MULTI-TENANT
-- ============================================================================

-- ----------------------------------------------------------------------------
-- COMPANIES
-- ----------------------------------------------------------------------------

-- Super admins voient toutes les entreprises
CREATE POLICY "Super admins can view all companies"
  ON companies FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'super_admin'
    )
  );

-- Utilisateurs voient leur propre entreprise
CREATE POLICY "Users can view their own company"
  ON companies FOR SELECT
  TO authenticated
  USING (id = get_user_company_id());

-- Propriétaires et admins peuvent modifier leur entreprise
CREATE POLICY "Company owners and admins can update their company"
  ON companies FOR UPDATE
  TO authenticated
  USING (
    id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND (profiles.is_company_owner = true OR profiles.role = 'admin')
    )
  )
  WITH CHECK (
    id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND (profiles.is_company_owner = true OR profiles.role = 'admin')
    )
  );

-- Super admins peuvent créer des entreprises
CREATE POLICY "Super admins can create companies"
  ON companies FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'super_admin'
    )
  );

-- ----------------------------------------------------------------------------
-- PROFILES
-- ----------------------------------------------------------------------------

-- Utilisateurs voient les profils de leur entreprise
CREATE POLICY "Users can view company profiles"
  ON profiles FOR SELECT
  TO authenticated
  USING (
    company_id = get_user_company_id()
    OR auth.uid() = id
    OR EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid() AND p.role = 'super_admin'
    )
  );

-- Propriétaires et admins peuvent gérer les profils de leur entreprise
CREATE POLICY "Company owners and admins can manage profiles"
  ON profiles FOR ALL
  TO authenticated
  USING (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid() 
      AND p.company_id = profiles.company_id
      AND (p.is_company_owner = true OR p.role = 'admin')
    )
  )
  WITH CHECK (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid() 
      AND p.company_id = profiles.company_id
      AND (p.is_company_owner = true OR p.role = 'admin')
    )
  );

-- Super admins peuvent tout gérer
CREATE POLICY "Super admins can manage all profiles"
  ON profiles FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid() AND p.role = 'super_admin'
    )
  );

-- ----------------------------------------------------------------------------
-- CATEGORIES
-- ----------------------------------------------------------------------------

CREATE POLICY "Users can view company categories"
  ON categories FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id());

CREATE POLICY "Managers can manage company categories"
  ON categories FOR ALL
  TO authenticated
  USING (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = categories.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = categories.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- ----------------------------------------------------------------------------
-- PRODUCTS
-- ----------------------------------------------------------------------------

CREATE POLICY "Users can view company products"
  ON products FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id());

CREATE POLICY "Managers can manage company products"
  ON products FOR ALL
  TO authenticated
  USING (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = products.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = products.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- ----------------------------------------------------------------------------
-- CUSTOMERS
-- ----------------------------------------------------------------------------

CREATE POLICY "Users can view company customers"
  ON customers FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id());

CREATE POLICY "Managers can manage company customers"
  ON customers FOR ALL
  TO authenticated
  USING (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = customers.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = customers.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- ----------------------------------------------------------------------------
-- SALES
-- ----------------------------------------------------------------------------

CREATE POLICY "Users can view company sales"
  ON sales FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id());

CREATE POLICY "Managers can manage company sales"
  ON sales FOR ALL
  TO authenticated
  USING (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = sales.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = sales.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- ----------------------------------------------------------------------------
-- SALE_ITEMS
-- ----------------------------------------------------------------------------

CREATE POLICY "Users can view company sale items"
  ON sale_items FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id());

CREATE POLICY "Managers can manage company sale items"
  ON sale_items FOR ALL
  TO authenticated
  USING (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = sale_items.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = sale_items.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- ----------------------------------------------------------------------------
-- PAYMENTS
-- ----------------------------------------------------------------------------

CREATE POLICY "Users can view company payments"
  ON payments FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id());

CREATE POLICY "Managers can manage company payments"
  ON payments FOR ALL
  TO authenticated
  USING (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = payments.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = payments.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- ----------------------------------------------------------------------------
-- STOCK_MOVEMENTS
-- ----------------------------------------------------------------------------

CREATE POLICY "Users can view company stock movements"
  ON stock_movements FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id());

CREATE POLICY "Managers can create company stock movements"
  ON stock_movements FOR INSERT
  TO authenticated
  WITH CHECK (
    company_id = get_user_company_id()
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() 
      AND profiles.company_id = stock_movements.company_id
      AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- ----------------------------------------------------------------------------
-- AUDIT_LOG (si existe)
-- ----------------------------------------------------------------------------

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'audit_log') THEN
    EXECUTE 'DROP POLICY IF EXISTS "Users can view company audit log" ON audit_log';
    EXECUTE 'DROP POLICY IF EXISTS "Admins can view company audit log" ON audit_log';
    
    EXECUTE 'CREATE POLICY "Users can view company audit log"
      ON audit_log FOR SELECT
      TO authenticated
      USING (company_id = get_user_company_id())';
  END IF;
END $$;

-- ----------------------------------------------------------------------------
-- AUDIT_LOGS (si existe)
-- ----------------------------------------------------------------------------

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'audit_logs') THEN
    EXECUTE 'DROP POLICY IF EXISTS "Users can view company audit logs" ON audit_logs';
    EXECUTE 'DROP POLICY IF EXISTS "Admins can view company audit logs" ON audit_logs';
    
    EXECUTE 'CREATE POLICY "Users can view company audit logs"
      ON audit_logs FOR SELECT
      TO authenticated
      USING (company_id = get_user_company_id())';
  END IF;
END $$;

-- ----------------------------------------------------------------------------
-- USER_INVITATIONS (si existe)
-- ----------------------------------------------------------------------------

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'user_invitations') THEN
    EXECUTE 'DROP POLICY IF EXISTS "Admins can manage company invitations" ON user_invitations';
    EXECUTE 'DROP POLICY IF EXISTS "Users can view company invitations" ON user_invitations';
    
    EXECUTE 'CREATE POLICY "Admins can manage company invitations"
      ON user_invitations FOR ALL
      TO authenticated
      USING (
        company_id = get_user_company_id()
        AND EXISTS (
          SELECT 1 FROM profiles
          WHERE profiles.id = auth.uid() 
          AND profiles.company_id = user_invitations.company_id
          AND profiles.role IN (''admin'', ''super_admin'')
        )
      )
      WITH CHECK (
        company_id = get_user_company_id()
        AND EXISTS (
          SELECT 1 FROM profiles
          WHERE profiles.id = auth.uid() 
          AND profiles.company_id = user_invitations.company_id
          AND profiles.role IN (''admin'', ''super_admin'')
        )
      )';
  END IF;
END $$;