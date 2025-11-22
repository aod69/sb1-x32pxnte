/*
  # Suppression de SECURITY DEFINER des vues
  
  ## Problème
  Les vues audit_trail_enriched et user_activity_stats sont détectées comme ayant
  SECURITY DEFINER, ce qui est un problème de sécurité potentiel.
  
  ## Solution
  1. Supprimer complètement les vues
  2. Les recréer en tant que vues normales simples
  3. Utiliser RLS sur les tables sous-jacentes pour la sécurité
*/

-- ============================================================================
-- SUPPRIMER LES VUES EXISTANTES
-- ============================================================================

DROP VIEW IF EXISTS user_activity_stats CASCADE;
DROP VIEW IF EXISTS audit_trail_enriched CASCADE;

-- ============================================================================
-- RECRÉER audit_trail_enriched SANS SECURITY DEFINER
-- ============================================================================

CREATE OR REPLACE VIEW audit_trail_enriched 
WITH (security_barrier = false, security_invoker = true)
AS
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

-- Permissions
GRANT SELECT ON audit_trail_enriched TO authenticated;

-- ============================================================================
-- RECRÉER user_activity_stats SANS SECURITY DEFINER
-- ============================================================================

CREATE OR REPLACE VIEW user_activity_stats
WITH (security_barrier = false, security_invoker = true)
AS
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

-- Permissions
GRANT SELECT ON user_activity_stats TO authenticated;