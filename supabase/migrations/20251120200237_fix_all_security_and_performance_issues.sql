/*
  # Correction complète des problèmes de sécurité et performance
  
  ## Objectifs
  1. Ajouter index manquant sur foreign key categories.created_by
  2. Optimiser toutes les policies RLS avec (select auth.uid())
  3. Supprimer les index dupliqués
  4. Nettoyer les policies multiples
  5. Retirer SECURITY DEFINER des vues
  
  ## Tables concernées
  - Toutes les tables avec policies RLS
  - audit_log, sale_items (index dupliqués)
  - categories (index manquant)
*/

-- ============================================================================
-- 1. AJOUTER INDEX MANQUANT SUR FOREIGN KEY
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_categories_created_by_fk 
ON categories(created_by);

-- ============================================================================
-- 2. SUPPRIMER INDEX DUPLIQUÉS
-- ============================================================================

-- Supprimer idx_audit_log_user_date (garder idx_audit_log_user_created)
DROP INDEX IF EXISTS idx_audit_log_user_date;

-- Supprimer idx_sale_items_sale_id_fk (garder idx_sale_items_sale)
DROP INDEX IF EXISTS idx_sale_items_sale_id_fk;

-- ============================================================================
-- 3. SUPPRIMER POLICIES MULTIPLES ET RECRÉER OPTIMISÉES
-- ============================================================================

-- PROFILES
DROP POLICY IF EXISTS "Créer profils admin" ON profiles;
DROP POLICY IF EXISTS "Modifier profils admin" ON profiles;
DROP POLICY IF EXISTS "Supprimer profils admin" ON profiles;

CREATE POLICY "Créer profils admin"
  ON profiles FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

CREATE POLICY "Modifier profils admin"
  ON profiles FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

CREATE POLICY "Supprimer profils admin"
  ON profiles FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

-- ============================================================================
-- CATEGORIES - NETTOYER ET OPTIMISER
-- ============================================================================

DROP POLICY IF EXISTS "Lecture catégories" ON categories;
DROP POLICY IF EXISTS "Lecture des catégories" ON categories;
DROP POLICY IF EXISTS "Les utilisateurs authentifiés peuvent voir les catégories" ON categories;
DROP POLICY IF EXISTS "Lire catégories" ON categories;
DROP POLICY IF EXISTS "Créer catégories" ON categories;
DROP POLICY IF EXISTS "Les admins et gestionnaires peuvent créer des catégories" ON categories;
DROP POLICY IF EXISTS "Modifier catégories" ON categories;
DROP POLICY IF EXISTS "Les admins et gestionnaires peuvent modifier des catégories" ON categories;
DROP POLICY IF EXISTS "Supprimer catégories" ON categories;
DROP POLICY IF EXISTS "Les admins peuvent supprimer des catégories" ON categories;

CREATE POLICY "Lecture catégories"
  ON categories FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Créer catégories"
  ON categories FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Modifier catégories"
  ON categories FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Supprimer catégories"
  ON categories FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

-- ============================================================================
-- PRODUCTS - OPTIMISER
-- ============================================================================

DROP POLICY IF EXISTS "Créer produits" ON products;
DROP POLICY IF EXISTS "Modifier produits" ON products;
DROP POLICY IF EXISTS "Supprimer produits" ON products;

CREATE POLICY "Créer produits"
  ON products FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Modifier produits"
  ON products FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Supprimer produits"
  ON products FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

-- ============================================================================
-- CUSTOMERS - OPTIMISER ET NETTOYER
-- ============================================================================

DROP POLICY IF EXISTS "Lecture des clients" ON customers;
DROP POLICY IF EXISTS "Lire clients" ON customers;
DROP POLICY IF EXISTS "Créer clients" ON customers;
DROP POLICY IF EXISTS "Modifier clients" ON customers;
DROP POLICY IF EXISTS "Supprimer clients" ON customers;

CREATE POLICY "Lire clients"
  ON customers FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Créer clients"
  ON customers FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Modifier clients"
  ON customers FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Supprimer clients"
  ON customers FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

-- ============================================================================
-- SALES - OPTIMISER
-- ============================================================================

DROP POLICY IF EXISTS "Créer ventes" ON sales;
DROP POLICY IF EXISTS "Modifier ventes" ON sales;
DROP POLICY IF EXISTS "Supprimer ventes" ON sales;

CREATE POLICY "Créer ventes"
  ON sales FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Modifier ventes"
  ON sales FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Supprimer ventes"
  ON sales FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

-- ============================================================================
-- SALE_ITEMS - OPTIMISER ET NETTOYER
-- ============================================================================

DROP POLICY IF EXISTS "Lecture des articles de vente" ON sale_items;
DROP POLICY IF EXISTS "Lire articles vente" ON sale_items;
DROP POLICY IF EXISTS "Créer articles vente" ON sale_items;
DROP POLICY IF EXISTS "Modifier articles vente" ON sale_items;
DROP POLICY IF EXISTS "Supprimer articles vente" ON sale_items;

CREATE POLICY "Lire articles vente"
  ON sale_items FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Créer articles vente"
  ON sale_items FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Modifier articles vente"
  ON sale_items FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Supprimer articles vente"
  ON sale_items FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

-- ============================================================================
-- STOCK_MOVEMENTS - OPTIMISER ET NETTOYER
-- ============================================================================

DROP POLICY IF EXISTS "Lecture des mouvements de stock" ON stock_movements;
DROP POLICY IF EXISTS "Lire mouvements stock" ON stock_movements;
DROP POLICY IF EXISTS "Créer mouvements stock" ON stock_movements;
DROP POLICY IF EXISTS "Modifier mouvements stock" ON stock_movements;
DROP POLICY IF EXISTS stock_movements_update_policy ON stock_movements;
DROP POLICY IF EXISTS "Supprimer mouvements stock" ON stock_movements;
DROP POLICY IF EXISTS stock_movements_delete_policy ON stock_movements;

CREATE POLICY "Lire mouvements stock"
  ON stock_movements FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Créer mouvements stock"
  ON stock_movements FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Modifier mouvements stock"
  ON stock_movements FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

CREATE POLICY "Supprimer mouvements stock"
  ON stock_movements FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

-- ============================================================================
-- PAYMENTS - OPTIMISER ET NETTOYER
-- ============================================================================

DROP POLICY IF EXISTS "Lecture des paiements" ON payments;
DROP POLICY IF EXISTS "Lire paiements" ON payments;
DROP POLICY IF EXISTS "Créer paiements" ON payments;
DROP POLICY IF EXISTS "Modifier paiements" ON payments;
DROP POLICY IF EXISTS "Supprimer paiements" ON payments;

CREATE POLICY "Lire paiements"
  ON payments FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Créer paiements"
  ON payments FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Modifier paiements"
  ON payments FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin', 'gestionnaire')
      AND is_active = true
    )
  );

CREATE POLICY "Supprimer paiements"
  ON payments FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

-- ============================================================================
-- COMPANY_SETTINGS - OPTIMISER
-- ============================================================================

DROP POLICY IF EXISTS "Créer paramètres" ON company_settings;
DROP POLICY IF EXISTS "Modifier paramètres" ON company_settings;
DROP POLICY IF EXISTS "Supprimer paramètres" ON company_settings;

CREATE POLICY "Créer paramètres"
  ON company_settings FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

CREATE POLICY "Modifier paramètres"
  ON company_settings FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

CREATE POLICY "Supprimer paramètres"
  ON company_settings FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

-- ============================================================================
-- USER_INVITATIONS - OPTIMISER
-- ============================================================================

DROP POLICY IF EXISTS "Créer invitations" ON user_invitations;
DROP POLICY IF EXISTS "Voir invitations" ON user_invitations;
DROP POLICY IF EXISTS "Modifier invitations" ON user_invitations;

CREATE POLICY "Créer invitations"
  ON user_invitations FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

CREATE POLICY "Voir invitations"
  ON user_invitations FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

CREATE POLICY "Modifier invitations"
  ON user_invitations FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

-- ============================================================================
-- 4. RECRÉER LES VUES SANS SECURITY DEFINER
-- ============================================================================

DROP VIEW IF EXISTS audit_trail_enriched;

CREATE OR REPLACE VIEW audit_trail_enriched AS
SELECT 
  al.id,
  al.created_at as action_date,
  al.action as action_type,
  al.table_name as affected_table,
  al.record_id,
  p.id as user_id,
  p.full_name as user_name,
  p.email as user_email,
  p.role as user_role,
  al.old_data,
  al.new_data,
  al.ip_address,
  CASE 
    WHEN al.action = 'INSERT' THEN 'Création'
    WHEN al.action = 'UPDATE' THEN 'Modification'
    WHEN al.action = 'DELETE' THEN 'Suppression'
    ELSE al.action
  END as action_label_fr,
  CASE 
    WHEN al.action = 'DELETE' THEN 3
    WHEN al.action = 'UPDATE' AND al.table_name IN ('profiles', 'company_settings') THEN 3
    WHEN al.action = 'INSERT' AND al.table_name IN ('sales', 'products') THEN 2
    ELSE 1
  END as severity_level,
  CASE 
    WHEN al.table_name = 'products' AND al.action = 'INSERT' THEN 
      COALESCE(p.full_name, 'Utilisateur inconnu') || ' a ajouté le produit "' || 
      COALESCE(al.new_data->>'nom', 'Sans nom') || '"'
    WHEN al.table_name = 'sales' AND al.action = 'INSERT' THEN 
      COALESCE(p.full_name, 'Utilisateur inconnu') || ' a créé la vente ' || 
      COALESCE(al.new_data->>'numero_facture', 'N/A')
    WHEN al.table_name = 'customers' AND al.action = 'INSERT' THEN 
      COALESCE(p.full_name, 'Utilisateur inconnu') || ' a ajouté le client "' || 
      COALESCE(al.new_data->>'nom', 'Sans nom') || '"'
    WHEN al.table_name = 'profiles' AND al.action = 'INSERT' THEN 
      COALESCE(p.full_name, 'Utilisateur inconnu') || ' a créé le compte de ' || 
      COALESCE(al.new_data->>'full_name', al.new_data->>'email')
    WHEN al.table_name = 'profiles' AND al.action = 'UPDATE' THEN 
      COALESCE(p.full_name, 'Utilisateur inconnu') || ' a modifié le profil de ' || 
      COALESCE(al.new_data->>'full_name', al.new_data->>'email')
    WHEN al.table_name = 'stock_movements' THEN 
      COALESCE(p.full_name, 'Utilisateur inconnu') || ' a effectué un mouvement de stock'
    WHEN al.action = 'UPDATE' THEN 
      COALESCE(p.full_name, 'Utilisateur inconnu') || ' a modifié ' || al.table_name
    WHEN al.action = 'DELETE' THEN 
      COALESCE(p.full_name, 'Utilisateur inconnu') || ' a supprimé un élément de ' || al.table_name
    ELSE 
      COALESCE(p.full_name, 'Utilisateur inconnu') || ' a effectué une action sur ' || al.table_name
  END as action_description
FROM audit_log al
LEFT JOIN profiles p ON al.user_id = p.id
ORDER BY al.created_at DESC;

GRANT SELECT ON audit_trail_enriched TO authenticated;

DROP VIEW IF EXISTS user_activity_stats;

CREATE OR REPLACE VIEW user_activity_stats AS
SELECT 
  p.id as user_id,
  p.full_name,
  p.email,
  p.role,
  p.is_active,
  p.last_login,
  COUNT(al.id) as total_actions,
  COUNT(CASE WHEN al.action = 'INSERT' THEN 1 END) as creations,
  COUNT(CASE WHEN al.action = 'UPDATE' THEN 1 END) as modifications,
  COUNT(CASE WHEN al.action = 'DELETE' THEN 1 END) as deletions,
  COUNT(CASE WHEN al.table_name = 'products' THEN 1 END) as products_actions,
  COUNT(CASE WHEN al.table_name = 'sales' THEN 1 END) as sales_actions,
  COUNT(CASE WHEN al.table_name = 'customers' THEN 1 END) as customers_actions,
  COUNT(CASE WHEN al.table_name = 'stock_movements' THEN 1 END) as stock_actions,
  MAX(al.created_at) as last_action_date,
  MIN(al.created_at) as first_action_date,
  COUNT(CASE WHEN al.created_at >= NOW() - INTERVAL '7 days' THEN 1 END) as actions_last_7_days,
  COUNT(CASE WHEN al.created_at >= NOW() - INTERVAL '30 days' THEN 1 END) as actions_last_30_days
FROM profiles p
LEFT JOIN audit_log al ON p.id = al.user_id
GROUP BY p.id, p.full_name, p.email, p.role, p.is_active, p.last_login
ORDER BY total_actions DESC;

GRANT SELECT ON user_activity_stats TO authenticated;