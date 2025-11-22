/*
  # Remplacement de toutes les policies utilisant get_user_role()

  ## Corrections

  1. Remplacement de get_user_role() par des requêtes optimisées avec (select auth.uid())
  2. Mise à jour de toutes les tables : categories, products, stock_movements, customers, sales, sale_items, payments, company_settings
  3. Suppression de la fonction get_user_role() obsolète
*/

-- ============================================================================
-- CATEGORIES
-- ============================================================================

DROP POLICY IF EXISTS "Gestion des catégories" ON categories;
DROP POLICY IF EXISTS "Modification des catégories" ON categories;
DROP POLICY IF EXISTS "Suppression des catégories" ON categories;

CREATE POLICY "Lecture catégories"
  ON categories FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Création catégories"
  ON categories FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Modification catégories"
  ON categories FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Suppression catégories"
  ON categories FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

-- ============================================================================
-- PRODUCTS
-- ============================================================================

DROP POLICY IF EXISTS "Création des produits" ON products;
DROP POLICY IF EXISTS "Modification des produits" ON products;
DROP POLICY IF EXISTS "Suppression des produits" ON products;

CREATE POLICY "Création produits"
  ON products FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Modification produits"
  ON products FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Suppression produits"
  ON products FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

-- ============================================================================
-- STOCK_MOVEMENTS
-- ============================================================================

DROP POLICY IF EXISTS "Création des mouvements de stock" ON stock_movements;

CREATE POLICY "Création mouvements stock"
  ON stock_movements FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

-- ============================================================================
-- CUSTOMERS
-- ============================================================================

DROP POLICY IF EXISTS "Création des clients" ON customers;
DROP POLICY IF EXISTS "Modification des clients" ON customers;
DROP POLICY IF EXISTS "Suppression des clients" ON customers;

CREATE POLICY "Création clients"
  ON customers FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Modification clients"
  ON customers FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Suppression clients"
  ON customers FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

-- ============================================================================
-- SALES
-- ============================================================================

DROP POLICY IF EXISTS "Création des ventes" ON sales;
DROP POLICY IF EXISTS "Modification des ventes" ON sales;
DROP POLICY IF EXISTS "Suppression des ventes" ON sales;

CREATE POLICY "Création ventes"
  ON sales FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Modification ventes"
  ON sales FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Suppression ventes"
  ON sales FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

-- ============================================================================
-- SALE_ITEMS
-- ============================================================================

DROP POLICY IF EXISTS "Création des articles de vente" ON sale_items;
DROP POLICY IF EXISTS "Modification des articles de vente" ON sale_items;
DROP POLICY IF EXISTS "Suppression des articles de vente" ON sale_items;

CREATE POLICY "Création articles vente"
  ON sale_items FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Modification articles vente"
  ON sale_items FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Suppression articles vente"
  ON sale_items FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

-- ============================================================================
-- PAYMENTS
-- ============================================================================

DROP POLICY IF EXISTS "Création des paiements" ON payments;
DROP POLICY IF EXISTS "Modification des paiements" ON payments;
DROP POLICY IF EXISTS "Suppression des paiements" ON payments;

CREATE POLICY "Création paiements"
  ON payments FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Modification paiements"
  ON payments FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

CREATE POLICY "Suppression paiements"
  ON payments FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
    )
  );

-- ============================================================================
-- COMPANY_SETTINGS - Finir le nettoyage
-- ============================================================================

DROP POLICY IF EXISTS "Modification des paramètres" ON company_settings;
DROP POLICY IF EXISTS "Suppression des paramètres" ON company_settings;

CREATE POLICY "Admin crée paramètres"
  ON company_settings FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  );

CREATE POLICY "Admin supprime paramètres"
  ON company_settings FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = (select auth.uid())
      AND profiles.role IN ('admin', 'super_admin')
    )
  );

-- ============================================================================
-- SUPPRESSION DE LA FONCTION OBSOLÈTE
-- ============================================================================

DROP FUNCTION IF EXISTS get_user_role() CASCADE;