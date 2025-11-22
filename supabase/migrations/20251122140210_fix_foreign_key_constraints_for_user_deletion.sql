/*
  # Correction des contraintes de clés étrangères pour permettre la suppression d'utilisateurs
  
  ## Problème
  Impossible de supprimer un utilisateur (profile) car les contraintes de clés étrangères
  ont ON DELETE NO ACTION, ce qui bloque la suppression si des données liées existent.
  
  ## Solution
  Modifier les contraintes pour utiliser SET NULL sur les champs d'audit et historiques,
  tout en préservant l'intégrité des données critiques.
  
  ## Stratégie
  - **SET NULL** : Pour les champs d'audit (created_by, user_id) qui sont informatifs
  - **CASCADE** : Pour les données strictement liées (user_invitations)
  - **Garder les données** : Les mouvements de stock, ventes, etc. ne seront pas supprimés
  
  ## Tables modifiées
  1. stock_movements.user_id → SET NULL
  2. sales.user_id → SET NULL
  3. sales.created_by → SET NULL
  4. payments.user_id → SET NULL
  5. categories.created_by → SET NULL
  6. products.created_by → SET NULL
  7. customers.created_by → SET NULL
  8. profiles.created_by → SET NULL
  9. audit_log.user_id → SET NULL
  10. user_invitations.created_by → CASCADE (les invitations seront supprimées)
*/

-- ============================================================================
-- 1. STOCK_MOVEMENTS - user_id (qui a fait le mouvement)
-- ============================================================================

ALTER TABLE stock_movements
  DROP CONSTRAINT IF EXISTS stock_movements_user_id_fkey;

ALTER TABLE stock_movements
  ADD CONSTRAINT stock_movements_user_id_fkey
  FOREIGN KEY (user_id)
  REFERENCES profiles(id)
  ON DELETE SET NULL;

-- ============================================================================
-- 2. SALES - user_id et created_by
-- ============================================================================

ALTER TABLE sales
  DROP CONSTRAINT IF EXISTS sales_user_id_fkey;

ALTER TABLE sales
  ADD CONSTRAINT sales_user_id_fkey
  FOREIGN KEY (user_id)
  REFERENCES profiles(id)
  ON DELETE SET NULL;

ALTER TABLE sales
  DROP CONSTRAINT IF EXISTS sales_created_by_fkey;

ALTER TABLE sales
  ADD CONSTRAINT sales_created_by_fkey
  FOREIGN KEY (created_by)
  REFERENCES profiles(id)
  ON DELETE SET NULL;

-- ============================================================================
-- 3. PAYMENTS - user_id
-- ============================================================================

ALTER TABLE payments
  DROP CONSTRAINT IF EXISTS payments_user_id_fkey;

ALTER TABLE payments
  ADD CONSTRAINT payments_user_id_fkey
  FOREIGN KEY (user_id)
  REFERENCES profiles(id)
  ON DELETE SET NULL;

-- ============================================================================
-- 4. CATEGORIES - created_by
-- ============================================================================

ALTER TABLE categories
  DROP CONSTRAINT IF EXISTS categories_created_by_fkey;

ALTER TABLE categories
  ADD CONSTRAINT categories_created_by_fkey
  FOREIGN KEY (created_by)
  REFERENCES profiles(id)
  ON DELETE SET NULL;

-- ============================================================================
-- 5. PRODUCTS - created_by
-- ============================================================================

ALTER TABLE products
  DROP CONSTRAINT IF EXISTS products_created_by_fkey;

ALTER TABLE products
  ADD CONSTRAINT products_created_by_fkey
  FOREIGN KEY (created_by)
  REFERENCES profiles(id)
  ON DELETE SET NULL;

-- ============================================================================
-- 6. CUSTOMERS - created_by
-- ============================================================================

ALTER TABLE customers
  DROP CONSTRAINT IF EXISTS customers_created_by_fkey;

ALTER TABLE customers
  ADD CONSTRAINT customers_created_by_fkey
  FOREIGN KEY (created_by)
  REFERENCES profiles(id)
  ON DELETE SET NULL;

-- ============================================================================
-- 7. PROFILES - created_by (auto-référence)
-- ============================================================================

ALTER TABLE profiles
  DROP CONSTRAINT IF EXISTS profiles_created_by_fkey;

ALTER TABLE profiles
  ADD CONSTRAINT profiles_created_by_fkey
  FOREIGN KEY (created_by)
  REFERENCES profiles(id)
  ON DELETE SET NULL;

-- ============================================================================
-- 8. AUDIT_LOG - user_id
-- ============================================================================

ALTER TABLE audit_log
  DROP CONSTRAINT IF EXISTS audit_log_user_id_fkey;

ALTER TABLE audit_log
  ADD CONSTRAINT audit_log_user_id_fkey
  FOREIGN KEY (user_id)
  REFERENCES profiles(id)
  ON DELETE SET NULL;

-- ============================================================================
-- 9. USER_INVITATIONS - created_by (CASCADE car invitations liées à l'utilisateur)
-- ============================================================================

ALTER TABLE user_invitations
  DROP CONSTRAINT IF EXISTS user_invitations_created_by_fkey;

ALTER TABLE user_invitations
  ADD CONSTRAINT user_invitations_created_by_fkey
  FOREIGN KEY (created_by)
  REFERENCES profiles(id)
  ON DELETE CASCADE;

-- ============================================================================
-- RÉSUMÉ DES MODIFICATIONS
-- ============================================================================

/*
✅ CONTRAINTES DE CLÉS ÉTRANGÈRES MISES À JOUR

Comportement lors de la suppression d'un utilisateur :

1. ✅ stock_movements.user_id → NULL
   - L'historique des mouvements est conservé
   - Le champ user_id devient NULL

2. ✅ sales.user_id → NULL
   - Les ventes sont conservées
   - On ne sait plus qui a créé la vente

3. ✅ sales.created_by → NULL
   - Même logique

4. ✅ payments.user_id → NULL
   - Les paiements sont conservés

5. ✅ categories.created_by → NULL
   - Les catégories restent

6. ✅ products.created_by → NULL
   - Les produits restent

7. ✅ customers.created_by → NULL
   - Les clients restent

8. ✅ profiles.created_by → NULL
   - Auto-référence gérée

9. ✅ audit_log.user_id → NULL
   - L'audit trail est conservé

10. ✅ user_invitations.created_by → CASCADE
    - Les invitations créées par l'utilisateur sont supprimées

RÉSULTAT FINAL :
🗑️ Suppression d'utilisateur maintenant possible
📊 Données historiques préservées (mouvements, ventes, etc.)
🔒 Intégrité des données maintenue
⚠️ Les champs user_id/created_by deviennent NULL (utilisateur supprimé)
*/
