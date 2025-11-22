/*
  # Correction des problèmes de performance et sécurité

  ## Corrections appliquées

  1. **Indexes sur toutes les foreign keys**
    - Améliore les performances des jointures et requêtes
    - Couvre toutes les tables : audit_logs, customers, payments, products, profiles, sale_items, sales, stock_movements, user_invitations

  2. **Optimisation des RLS policies**
    - Remplacement de `auth.uid()` par `(select auth.uid())`
    - Évite la réévaluation pour chaque ligne
    - Améliore drastiquement les performances à grande échelle

  3. **Nettoyage des policies dupliquées**
    - Suppression des policies redondantes sur company_settings et profiles
    - Conservation uniquement des policies optimales

  4. **Correction de la fonction log_detailed_audit**
    - Ajout de SET search_path = public, auth
    - Sécurise l'exécution de la fonction
*/

-- ============================================================================
-- 1. CRÉATION DES INDEX SUR TOUTES LES FOREIGN KEYS
-- ============================================================================

-- audit_logs
CREATE INDEX IF NOT EXISTS idx_audit_logs_user_id_fk ON audit_logs(user_id);

-- customers
CREATE INDEX IF NOT EXISTS idx_customers_created_by_fk ON customers(created_by);

-- payments
CREATE INDEX IF NOT EXISTS idx_payments_sale_id_fk ON payments(sale_id);
CREATE INDEX IF NOT EXISTS idx_payments_user_id_fk ON payments(user_id);

-- products
CREATE INDEX IF NOT EXISTS idx_products_category_id_fk ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_created_by_fk ON products(created_by);

-- profiles
CREATE INDEX IF NOT EXISTS idx_profiles_created_by_fk ON profiles(created_by);

-- sale_items
CREATE INDEX IF NOT EXISTS idx_sale_items_product_id_fk ON sale_items(product_id);
CREATE INDEX IF NOT EXISTS idx_sale_items_sale_id_fk ON sale_items(sale_id);

-- sales
CREATE INDEX IF NOT EXISTS idx_sales_created_by_fk ON sales(created_by);
CREATE INDEX IF NOT EXISTS idx_sales_customer_id_fk ON sales(customer_id);
CREATE INDEX IF NOT EXISTS idx_sales_user_id_fk ON sales(user_id);

-- stock_movements
CREATE INDEX IF NOT EXISTS idx_stock_movements_product_id_fk ON stock_movements(product_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_user_id_fk ON stock_movements(user_id);

-- user_invitations
CREATE INDEX IF NOT EXISTS idx_user_invitations_created_by_fk ON user_invitations(created_by);

-- ============================================================================
-- 2. NETTOYAGE DES POLICIES DUPLIQUÉES
-- ============================================================================

-- Nettoyer company_settings - garder une seule policy par action
DROP POLICY IF EXISTS "Lecture des paramètres" ON company_settings;
DROP POLICY IF EXISTS "Tout le monde peut lire les paramètres entreprise" ON company_settings;
DROP POLICY IF EXISTS "Mise à jour des paramètres" ON company_settings;
DROP POLICY IF EXISTS "Seul admin peut modifier" ON company_settings;

-- Nettoyer profiles - garder une seule policy par action
DROP POLICY IF EXISTS profiles_select_policy ON profiles;
DROP POLICY IF EXISTS profiles_insert_policy ON profiles;
DROP POLICY IF EXISTS profiles_update_policy ON profiles;
DROP POLICY IF EXISTS "Les admins peuvent supprimer les profils" ON profiles;
DROP POLICY IF EXISTS "Admin et super_admin peuvent gérer tous les profils" ON profiles;

-- ============================================================================
-- 3. RECRÉATION DES POLICIES OPTIMISÉES AVEC (SELECT auth.uid())
-- ============================================================================

-- company_settings policies optimisées
CREATE POLICY "Lecture paramètres entreprise"
  ON company_settings FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admin peut modifier paramètres"
  ON company_settings FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  );

-- profiles policies optimisées
CREATE POLICY "Utilisateurs voient leur profil"
  ON profiles FOR SELECT
  TO authenticated
  USING ((select auth.uid()) = id);

CREATE POLICY "Admin gère tous les profils SELECT"
  ON profiles FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = (select auth.uid())
      AND p.role IN ('admin', 'super_admin')
    )
  );

CREATE POLICY "Admin gère tous les profils INSERT"
  ON profiles FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  );

CREATE POLICY "Admin gère tous les profils UPDATE"
  ON profiles FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  );

CREATE POLICY "Admin gère tous les profils DELETE"
  ON profiles FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  );

-- user_invitations policies optimisées
DROP POLICY IF EXISTS "Admin peut créer invitations" ON user_invitations;
DROP POLICY IF EXISTS "Admin peut voir invitations" ON user_invitations;
DROP POLICY IF EXISTS "Admin peut mettre à jour invitations" ON user_invitations;
DROP POLICY IF EXISTS "Invité peut voir sa propre invitation" ON user_invitations;

CREATE POLICY "Admin crée invitations"
  ON user_invitations FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  );

CREATE POLICY "Admin voit invitations"
  ON user_invitations FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  );

CREATE POLICY "Admin met à jour invitations"
  ON user_invitations FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  );

CREATE POLICY "Invité voit invitation valide"
  ON user_invitations FOR SELECT
  TO anon
  USING (used = false AND expires_at > now());

-- audit_log policy optimisée
DROP POLICY IF EXISTS "Tous les utilisateurs authentifiés peuvent voir audit" ON audit_log;

CREATE POLICY "Utilisateurs voient audit"
  ON audit_log FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
    )
  );

-- ============================================================================
-- 4. CORRECTION DE LA FONCTION log_detailed_audit
-- ============================================================================

CREATE OR REPLACE FUNCTION log_detailed_audit()
RETURNS TRIGGER AS $$
DECLARE
  user_email_val text;
BEGIN
  SELECT email INTO user_email_val
  FROM profiles
  WHERE id = auth.uid();

  IF TG_OP = 'INSERT' THEN
    INSERT INTO audit_log (user_id, user_email, action, table_name, record_id, new_data)
    VALUES (
      auth.uid(),
      COALESCE(user_email_val, 'system'),
      'INSERT',
      TG_TABLE_NAME,
      NEW.id::text,
      to_jsonb(NEW)
    );
  ELSIF TG_OP = 'UPDATE' THEN
    INSERT INTO audit_log (user_id, user_email, action, table_name, record_id, old_data, new_data)
    VALUES (
      auth.uid(),
      COALESCE(user_email_val, 'system'),
      'UPDATE',
      TG_TABLE_NAME,
      NEW.id::text,
      to_jsonb(OLD),
      to_jsonb(NEW)
    );
  ELSIF TG_OP = 'DELETE' THEN
    INSERT INTO audit_log (user_id, user_email, action, table_name, record_id, old_data)
    VALUES (
      auth.uid(),
      COALESCE(user_email_val, 'system'),
      'DELETE',
      TG_TABLE_NAME,
      OLD.id::text,
      to_jsonb(OLD)
    );
  END IF;

  RETURN COALESCE(NEW, OLD);
EXCEPTION WHEN OTHERS THEN
  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth;

-- ============================================================================
-- 5. INDEXES ADDITIONNELS POUR OPTIMISATION DES REQUÊTES FRÉQUENTES
-- ============================================================================

-- Index composites pour les requêtes fréquentes
CREATE INDEX IF NOT EXISTS idx_sales_user_created ON sales(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_sales_customer_created ON sales(customer_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_stock_movements_product_created ON stock_movements(product_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_log_user_created ON audit_log(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_products_category_nom ON products(category_id, nom);

-- Index pour les recherches par email
CREATE INDEX IF NOT EXISTS idx_profiles_email_lower ON profiles(LOWER(email));
CREATE INDEX IF NOT EXISTS idx_customers_email_lower ON customers(LOWER(email)) WHERE email IS NOT NULL;

-- Index pour les statuts actifs
CREATE INDEX IF NOT EXISTS idx_profiles_active_role ON profiles(is_active, role) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_products_stock_alerte ON products(stock_actuel, stock_minimum) WHERE stock_actuel <= stock_minimum;