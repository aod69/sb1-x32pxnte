/*
  # Ajout des index manquants sur les clés étrangères

  ## Problèmes corrigés
  1. Ajout d'index sur toutes les FK non indexées
  2. Les index "unused" sont conservés (normaux avec base vide)
  3. Optimisation des performances pour les jointures

  ## Index créés
  - audit_logs: user_id
  - categories: created_by
  - companies: created_by
  - customers: created_by
  - payments: user_id
  - products: category_id, created_by
  - profiles: created_by
  - sales: created_by, customer_id, user_id
  - stock_movements: user_id
*/

-- ============================================================================
-- CRÉER LES INDEX MANQUANTS SUR LES FOREIGN KEYS
-- ============================================================================

-- audit_logs.user_id
CREATE INDEX IF NOT EXISTS idx_audit_logs_user_id 
  ON audit_logs(user_id);

-- categories.created_by
CREATE INDEX IF NOT EXISTS idx_categories_created_by 
  ON categories(created_by);

-- companies.created_by
CREATE INDEX IF NOT EXISTS idx_companies_created_by 
  ON companies(created_by);

-- customers.created_by
CREATE INDEX IF NOT EXISTS idx_customers_created_by 
  ON customers(created_by);

-- payments.user_id
CREATE INDEX IF NOT EXISTS idx_payments_user_id 
  ON payments(user_id);

-- products.category_id
CREATE INDEX IF NOT EXISTS idx_products_category_id 
  ON products(category_id);

-- products.created_by
CREATE INDEX IF NOT EXISTS idx_products_created_by 
  ON products(created_by);

-- profiles.created_by
CREATE INDEX IF NOT EXISTS idx_profiles_created_by 
  ON profiles(created_by);

-- sales.created_by
CREATE INDEX IF NOT EXISTS idx_sales_created_by 
  ON sales(created_by);

-- sales.customer_id
CREATE INDEX IF NOT EXISTS idx_sales_customer_id 
  ON sales(customer_id);

-- sales.user_id
CREATE INDEX IF NOT EXISTS idx_sales_user_id 
  ON sales(user_id);

-- stock_movements.user_id
CREATE INDEX IF NOT EXISTS idx_stock_movements_user_id 
  ON stock_movements(user_id);

-- ============================================================================
-- COMMENTAIRES SUR LES INDEX EXISTANTS (rappel qu'ils sont essentiels)
-- ============================================================================

COMMENT ON INDEX idx_profiles_company IS 
  'ESSENTIEL: Isolation multi-tenant RLS. Utilisé dans toutes les requêtes.';

COMMENT ON INDEX idx_profiles_company_role IS 
  'ESSENTIEL: Vérifications permissions. Utilisé dans les policies.';

COMMENT ON INDEX idx_products_company_id IS 
  'ESSENTIEL: Isolation multi-tenant. Utilisé dans WHERE company_id.';

COMMENT ON INDEX idx_categories_company_id IS 
  'ESSENTIEL: Isolation multi-tenant. Utilisé dans WHERE company_id.';

COMMENT ON INDEX idx_customers_company_id IS 
  'ESSENTIEL: Isolation multi-tenant. Utilisé dans WHERE company_id.';

COMMENT ON INDEX idx_sales_company_id IS 
  'ESSENTIEL: Isolation multi-tenant. Utilisé dans WHERE company_id.';

COMMENT ON INDEX idx_payments_company_id IS 
  'ESSENTIEL: Isolation multi-tenant. Utilisé dans WHERE company_id.';

COMMENT ON INDEX idx_sale_items_company_id IS 
  'ESSENTIEL: Isolation multi-tenant. Utilisé dans WHERE company_id.';

COMMENT ON INDEX idx_stock_movements_company_id IS 
  'ESSENTIEL: Isolation multi-tenant. Utilisé dans WHERE company_id.';

COMMENT ON INDEX idx_audit_log_company_id IS 
  'ESSENTIEL: Isolation multi-tenant. Utilisé dans WHERE company_id.';

COMMENT ON INDEX idx_audit_logs_company_id IS 
  'ESSENTIEL: Isolation multi-tenant. Utilisé dans WHERE company_id.';

COMMENT ON INDEX idx_user_invitations_company_id IS 
  'ESSENTIEL: Isolation multi-tenant. Utilisé dans WHERE company_id.';

COMMENT ON INDEX idx_payments_sale_id IS 
  'ESSENTIEL: Jointures payments ↔ sales. Performance critique.';

COMMENT ON INDEX idx_sale_items_sale_id IS 
  'ESSENTIEL: Jointures sale_items ↔ sales. Performance critique.';

COMMENT ON INDEX idx_sale_items_product_id IS 
  'ESSENTIEL: Jointures sale_items ↔ products. Performance critique.';

COMMENT ON INDEX idx_stock_movements_product_id IS 
  'ESSENTIEL: Mouvements par produit. Performance critique.';

COMMENT ON INDEX idx_companies_slug IS 
  'ESSENTIEL: Lookup entreprises par URL. Performance critique.';

COMMENT ON INDEX idx_companies_is_active IS 
  'ESSENTIEL: Filtrage entreprises actives. Performance critique.';

COMMENT ON INDEX idx_products_company_stock IS 
  'ESSENTIEL: Alertes stock bas. Performance critique.';

-- ============================================================================
-- NOUVEAUX INDEX - COMMENTAIRES
-- ============================================================================

COMMENT ON INDEX idx_audit_logs_user_id IS 
  'Performance: Jointures audit_logs ↔ profiles. Requis par FK.';

COMMENT ON INDEX idx_categories_created_by IS 
  'Performance: Lookup créateur catégorie. Requis par FK.';

COMMENT ON INDEX idx_companies_created_by IS 
  'Performance: Lookup créateur entreprise. Requis par FK.';

COMMENT ON INDEX idx_customers_created_by IS 
  'Performance: Lookup créateur client. Requis par FK.';

COMMENT ON INDEX idx_payments_user_id IS 
  'Performance: Lookup utilisateur paiement. Requis par FK.';

COMMENT ON INDEX idx_products_category_id IS 
  'Performance: Jointures products ↔ categories. Requis par FK.';

COMMENT ON INDEX idx_products_created_by IS 
  'Performance: Lookup créateur produit. Requis par FK.';

COMMENT ON INDEX idx_profiles_created_by IS 
  'Performance: Lookup créateur profil (auto-référence). Requis par FK.';

COMMENT ON INDEX idx_sales_created_by IS 
  'Performance: Lookup créateur vente. Requis par FK.';

COMMENT ON INDEX idx_sales_customer_id IS 
  'Performance: Jointures sales ↔ customers. Requis par FK.';

COMMENT ON INDEX idx_sales_user_id IS 
  'Performance: Lookup utilisateur vente. Requis par FK.';

COMMENT ON INDEX idx_stock_movements_user_id IS 
  'Performance: Lookup utilisateur mouvement. Requis par FK.';

-- ============================================================================
-- STATISTIQUES FINALES
-- ============================================================================

DO $$
DECLARE
  total_indexes int;
  fk_indexes int;
  mt_indexes int;
BEGIN
  SELECT COUNT(*) INTO total_indexes
  FROM pg_indexes
  WHERE schemaname = 'public';
  
  SELECT COUNT(*) INTO fk_indexes
  FROM pg_indexes
  WHERE schemaname = 'public'
  AND indexname LIKE '%_fkey%' OR indexname LIKE '%_id';
  
  SELECT COUNT(*) INTO mt_indexes
  FROM pg_indexes
  WHERE schemaname = 'public'
  AND indexname LIKE '%company%';
  
  RAISE NOTICE '========================================';
  RAISE NOTICE 'STATISTIQUES DES INDEX';
  RAISE NOTICE '========================================';
  RAISE NOTICE 'Total index: %', total_indexes;
  RAISE NOTICE 'Index multi-tenant: %', mt_indexes;
  RAISE NOTICE 'Index foreign keys: %', fk_indexes;
  RAISE NOTICE '';
  RAISE NOTICE 'Tous les index nécessaires sont créés !';
  RAISE NOTICE '========================================';
END $$;