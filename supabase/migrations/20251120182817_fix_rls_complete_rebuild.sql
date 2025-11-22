/*
  # Reconstruction complète des policies RLS

  ## Stratégie
  1. Supprimer la fonction current_user_role() avec CASCADE
  2. Recréer toutes les policies avec une approche simple et fonctionnelle
*/

-- Supprimer la fonction et toutes les policies qui en dépendent
DROP FUNCTION IF EXISTS public.current_user_role() CASCADE;

-- ============================================================================
-- PROFILES - Lecture permissive pour éviter récursion
-- ============================================================================

CREATE POLICY "Voir profils"
  ON profiles FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Créer profils admin"
  ON profiles FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role IN ('admin', 'super_admin')
    )
  );

CREATE POLICY "Modifier profils admin"
  ON profiles FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role IN ('admin', 'super_admin')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role IN ('admin', 'super_admin')
    )
  );

CREATE POLICY "Supprimer profils admin"
  ON profiles FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role IN ('admin', 'super_admin')
    )
  );

-- ============================================================================
-- CATEGORIES
-- ============================================================================

CREATE POLICY "Lire catégories"
  ON categories FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Créer catégories"
  ON categories FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Modifier catégories"
  ON categories FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Supprimer catégories"
  ON categories FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

-- ============================================================================
-- PRODUCTS
-- ============================================================================

CREATE POLICY "Lire produits"
  ON products FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Créer produits"
  ON products FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Modifier produits"
  ON products FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Supprimer produits"
  ON products FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

-- ============================================================================
-- CUSTOMERS
-- ============================================================================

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
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Modifier clients"
  ON customers FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Supprimer clients"
  ON customers FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

-- ============================================================================
-- SALES
-- ============================================================================

CREATE POLICY "Lire ventes"
  ON sales FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Créer ventes"
  ON sales FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Modifier ventes"
  ON sales FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Supprimer ventes"
  ON sales FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

-- ============================================================================
-- SALE_ITEMS
-- ============================================================================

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
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Modifier articles vente"
  ON sale_items FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Supprimer articles vente"
  ON sale_items FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

-- ============================================================================
-- STOCK_MOVEMENTS
-- ============================================================================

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
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Modifier mouvements stock"
  ON stock_movements FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Supprimer mouvements stock"
  ON stock_movements FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

-- ============================================================================
-- PAYMENTS
-- ============================================================================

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
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Modifier paiements"
  ON payments FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Supprimer paiements"
  ON payments FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin', 'gestionnaire')
      AND profiles.is_active = true
    )
  );

-- ============================================================================
-- COMPANY_SETTINGS
-- ============================================================================

CREATE POLICY "Modifier paramètres"
  ON company_settings FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin')
      AND profiles.is_active = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Créer paramètres"
  ON company_settings FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Supprimer paramètres"
  ON company_settings FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin')
      AND profiles.is_active = true
    )
  );

-- ============================================================================
-- USER_INVITATIONS
-- ============================================================================

CREATE POLICY "Créer invitations"
  ON user_invitations FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Voir invitations"
  ON user_invitations FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin')
      AND profiles.is_active = true
    )
  );

CREATE POLICY "Modifier invitations"
  ON user_invitations FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin')
      AND profiles.is_active = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role IN ('admin', 'super_admin')
      AND profiles.is_active = true
    )
  );

-- ============================================================================
-- AUDIT_LOG
-- ============================================================================

CREATE POLICY "Voir audit"
  ON audit_log FOR SELECT
  TO authenticated
  USING (true);