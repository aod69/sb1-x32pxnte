/*
  # Nettoyage des index inutilisés et correction finale des vues
  
  ## Objectifs
  1. Supprimer les index non utilisés et redondants
  2. Garder uniquement les index essentiels pour les foreign keys actives
  3. S'assurer que les vues n'ont pas SECURITY DEFINER
  4. Créer des index optimisés pour les requêtes fréquentes
  
  ## Impact
  - Réduction de l'overhead de maintenance des index
  - Amélioration des performances d'écriture
  - Optimisation des requêtes de lecture fréquentes
*/

-- ============================================================================
-- 1. SUPPRIMER LES INDEX NON ESSENTIELS SUR AUDIT_LOG
-- ============================================================================

DROP INDEX IF EXISTS idx_audit_log_user_id;
DROP INDEX IF EXISTS idx_audit_log_table_name;
DROP INDEX IF EXISTS idx_audit_log_created_at;
DROP INDEX IF EXISTS idx_audit_log_table_date;
DROP INDEX IF EXISTS idx_audit_log_record;
DROP INDEX IF EXISTS idx_audit_log_action_date;
DROP INDEX IF EXISTS idx_audit_log_user_created;

CREATE INDEX IF NOT EXISTS idx_audit_log_user_table_date 
ON audit_log(user_id, table_name, created_at DESC);

-- ============================================================================
-- 2. SUPPRIMER LES INDEX NON ESSENTIELS SUR AUDIT_LOGS
-- ============================================================================

DROP INDEX IF EXISTS idx_audit_logs_user_id_fk;

-- ============================================================================
-- 3. SIMPLIFIER LES INDEX SUR USER_INVITATIONS
-- ============================================================================

DROP INDEX IF EXISTS idx_user_invitations_token;
DROP INDEX IF EXISTS idx_user_invitations_email;
DROP INDEX IF EXISTS idx_user_invitations_expires_at;
DROP INDEX IF EXISTS idx_user_invitations_created_by_fk;

CREATE INDEX IF NOT EXISTS idx_user_invitations_lookup 
ON user_invitations(email, used, expires_at);

-- ============================================================================
-- 4. SIMPLIFIER LES INDEX SUR PROFILES
-- ============================================================================

DROP INDEX IF EXISTS idx_profiles_status;
DROP INDEX IF EXISTS idx_profiles_email_lower;
DROP INDEX IF EXISTS idx_profiles_created_by_fk;

-- ============================================================================
-- 5. OPTIMISER LES INDEX SUR PRODUCTS
-- ============================================================================

DROP INDEX IF EXISTS idx_products_category_nom;
DROP INDEX IF EXISTS idx_products_stock_alerte;
DROP INDEX IF EXISTS idx_products_created_by_fk;

-- ============================================================================
-- 6. OPTIMISER LES INDEX SUR CUSTOMERS
-- ============================================================================

DROP INDEX IF EXISTS idx_customers_email_lower;
DROP INDEX IF EXISTS idx_customers_created_by_fk;

-- ============================================================================
-- 7. OPTIMISER LES INDEX SUR SALES
-- ============================================================================

DROP INDEX IF EXISTS idx_sales_created_by_fk;
DROP INDEX IF EXISTS idx_sales_user_id_fk;
DROP INDEX IF EXISTS idx_sales_user_created;
DROP INDEX IF EXISTS idx_sales_customer_created;

-- ============================================================================
-- 8. OPTIMISER LES INDEX SUR STOCK_MOVEMENTS
-- ============================================================================

DROP INDEX IF EXISTS idx_stock_movements_user_id_fk;
DROP INDEX IF EXISTS idx_stock_movements_product_created;

-- ============================================================================
-- 9. OPTIMISER LES INDEX SUR PAYMENTS
-- ============================================================================

DROP INDEX IF EXISTS idx_payments_user_id_fk;

-- ============================================================================
-- 10. NETTOYER LES INDEX RÉCEMMENT CRÉÉS MAIS NON UTILISÉS
-- ============================================================================

DROP INDEX IF EXISTS idx_categories_created_by_fk;

-- ============================================================================
-- 11. RECRÉER LES VUES SANS SECURITY DEFINER
-- ============================================================================

DROP VIEW IF EXISTS audit_trail_enriched CASCADE;
DROP VIEW IF EXISTS user_activity_stats CASCADE;

CREATE VIEW audit_trail_enriched AS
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

CREATE POLICY "Admin peut voir audit trail"
  ON audit_log FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE id = (select auth.uid())
      AND role IN ('super_admin', 'admin')
      AND is_active = true
    )
  );

CREATE VIEW user_activity_stats AS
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

-- ============================================================================
-- 12. CRÉER INDEX OPTIMAUX POUR LES FOREIGN KEYS ET REQUÊTES FRÉQUENTES
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_products_category 
ON products(category_id) WHERE category_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_sales_customer 
ON sales(customer_id) WHERE customer_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_sale_items_product 
ON sale_items(product_id);

CREATE INDEX IF NOT EXISTS idx_sale_items_sale_join
ON sale_items(sale_id);

CREATE INDEX IF NOT EXISTS idx_stock_movements_product 
ON stock_movements(product_id);

CREATE INDEX IF NOT EXISTS idx_payments_sale 
ON payments(sale_id);

CREATE INDEX IF NOT EXISTS idx_profiles_active_users 
ON profiles(is_active, role) WHERE is_active = true;

CREATE INDEX IF NOT EXISTS idx_sales_date 
ON sales(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_products_stock_low 
ON products(stock_actuel) WHERE stock_actuel <= stock_minimum;