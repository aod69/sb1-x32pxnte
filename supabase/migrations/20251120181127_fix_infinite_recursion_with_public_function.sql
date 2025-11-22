/*
  # Correction de la récursion infinie dans les policies profiles

  ## Solution
  Créer une fonction SECURITY DEFINER dans le schéma public qui bypass RLS
  pour obtenir le rôle de l'utilisateur connecté sans créer de récursion
*/

-- ============================================================================
-- 1. CRÉER UNE FONCTION SÉCURISÉE POUR OBTENIR LE RÔLE SANS RÉCURSION
-- ============================================================================

CREATE OR REPLACE FUNCTION public.current_user_role()
RETURNS text
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT role
  FROM profiles
  WHERE id = auth.uid()
  LIMIT 1;
$$;

-- Grant execute
GRANT EXECUTE ON FUNCTION public.current_user_role() TO authenticated;
GRANT EXECUTE ON FUNCTION public.current_user_role() TO anon;

-- ============================================================================
-- 2. RECRÉER LES POLICIES PROFILES SANS RÉCURSION
-- ============================================================================

DROP POLICY IF EXISTS "Utilisateurs voient leur profil" ON profiles;
DROP POLICY IF EXISTS "Admin gère tous les profils SELECT" ON profiles;
DROP POLICY IF EXISTS "Admin gère tous les profils INSERT" ON profiles;
DROP POLICY IF EXISTS "Admin gère tous les profils UPDATE" ON profiles;
DROP POLICY IF EXISTS "Admin gère tous les profils DELETE" ON profiles;
DROP POLICY IF EXISTS "Voir son profil" ON profiles;
DROP POLICY IF EXISTS "Admin voit tous profils" ON profiles;
DROP POLICY IF EXISTS "Admin crée profils" ON profiles;
DROP POLICY IF EXISTS "Admin modifie profils" ON profiles;
DROP POLICY IF EXISTS "Admin supprime profils" ON profiles;

CREATE POLICY "Voir son profil"
  ON profiles FOR SELECT
  TO authenticated
  USING (id = auth.uid());

CREATE POLICY "Admin voit tous profils"
  ON profiles FOR SELECT
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin'));

CREATE POLICY "Admin crée profils"
  ON profiles FOR INSERT
  TO authenticated
  WITH CHECK (current_user_role() IN ('admin', 'super_admin'));

CREATE POLICY "Admin modifie profils"
  ON profiles FOR UPDATE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin'))
  WITH CHECK (current_user_role() IN ('admin', 'super_admin'));

CREATE POLICY "Admin supprime profils"
  ON profiles FOR DELETE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin'));

-- ============================================================================
-- 3. METTRE À JOUR LES AUTRES TABLES
-- ============================================================================

-- COMPANY_SETTINGS
DROP POLICY IF EXISTS "Admin peut modifier paramètres" ON company_settings;
DROP POLICY IF EXISTS "Admin crée paramètres" ON company_settings;
DROP POLICY IF EXISTS "Admin supprime paramètres" ON company_settings;
DROP POLICY IF EXISTS "Admin modifie paramètres" ON company_settings;

CREATE POLICY "Admin modifie paramètres"
  ON company_settings FOR UPDATE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin'))
  WITH CHECK (current_user_role() IN ('admin', 'super_admin'));

CREATE POLICY "Admin crée paramètres"
  ON company_settings FOR INSERT
  TO authenticated
  WITH CHECK (current_user_role() IN ('admin', 'super_admin'));

CREATE POLICY "Admin supprime paramètres"
  ON company_settings FOR DELETE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin'));

-- USER_INVITATIONS
DROP POLICY IF EXISTS "Admin crée invitations" ON user_invitations;
DROP POLICY IF EXISTS "Admin voit invitations" ON user_invitations;
DROP POLICY IF EXISTS "Admin met à jour invitations" ON user_invitations;
DROP POLICY IF EXISTS "Admin modifie invitations" ON user_invitations;

CREATE POLICY "Admin crée invitations"
  ON user_invitations FOR INSERT
  TO authenticated
  WITH CHECK (current_user_role() IN ('admin', 'super_admin'));

CREATE POLICY "Admin voit invitations"
  ON user_invitations FOR SELECT
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin'));

CREATE POLICY "Admin modifie invitations"
  ON user_invitations FOR UPDATE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin'))
  WITH CHECK (current_user_role() IN ('admin', 'super_admin'));

-- AUDIT_LOG
DROP POLICY IF EXISTS "Utilisateurs voient audit" ON audit_log;
DROP POLICY IF EXISTS "Tous voient audit" ON audit_log;

CREATE POLICY "Voir audit"
  ON audit_log FOR SELECT
  TO authenticated
  USING (current_user_role() IS NOT NULL);

-- CATEGORIES
DROP POLICY IF EXISTS "Création catégories" ON categories;
DROP POLICY IF EXISTS "Modification catégories" ON categories;
DROP POLICY IF EXISTS "Suppression catégories" ON categories;
DROP POLICY IF EXISTS "Créer catégories" ON categories;
DROP POLICY IF EXISTS "Modifier catégories" ON categories;
DROP POLICY IF EXISTS "Supprimer catégories" ON categories;

CREATE POLICY "Créer catégories"
  ON categories FOR INSERT
  TO authenticated
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Modifier catégories"
  ON categories FOR UPDATE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'))
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Supprimer catégories"
  ON categories FOR DELETE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

-- PRODUCTS
DROP POLICY IF EXISTS "Création produits" ON products;
DROP POLICY IF EXISTS "Modification produits" ON products;
DROP POLICY IF EXISTS "Suppression produits" ON products;
DROP POLICY IF EXISTS "Créer produits" ON products;
DROP POLICY IF EXISTS "Modifier produits" ON products;
DROP POLICY IF EXISTS "Supprimer produits" ON products;

CREATE POLICY "Créer produits"
  ON products FOR INSERT
  TO authenticated
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Modifier produits"
  ON products FOR UPDATE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'))
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Supprimer produits"
  ON products FOR DELETE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

-- STOCK_MOVEMENTS
DROP POLICY IF EXISTS "Création mouvements stock" ON stock_movements;
DROP POLICY IF EXISTS "Créer mouvements stock" ON stock_movements;

CREATE POLICY "Créer mouvements stock"
  ON stock_movements FOR INSERT
  TO authenticated
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

-- CUSTOMERS
DROP POLICY IF EXISTS "Création clients" ON customers;
DROP POLICY IF EXISTS "Modification clients" ON customers;
DROP POLICY IF EXISTS "Suppression clients" ON customers;
DROP POLICY IF EXISTS "Créer clients" ON customers;
DROP POLICY IF EXISTS "Modifier clients" ON customers;
DROP POLICY IF EXISTS "Supprimer clients" ON customers;

CREATE POLICY "Créer clients"
  ON customers FOR INSERT
  TO authenticated
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Modifier clients"
  ON customers FOR UPDATE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'))
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Supprimer clients"
  ON customers FOR DELETE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

-- SALES
DROP POLICY IF EXISTS "Création ventes" ON sales;
DROP POLICY IF EXISTS "Modification ventes" ON sales;
DROP POLICY IF EXISTS "Suppression ventes" ON sales;
DROP POLICY IF EXISTS "Créer ventes" ON sales;
DROP POLICY IF EXISTS "Modifier ventes" ON sales;
DROP POLICY IF EXISTS "Supprimer ventes" ON sales;

CREATE POLICY "Créer ventes"
  ON sales FOR INSERT
  TO authenticated
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Modifier ventes"
  ON sales FOR UPDATE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'))
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Supprimer ventes"
  ON sales FOR DELETE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

-- SALE_ITEMS
DROP POLICY IF EXISTS "Création articles vente" ON sale_items;
DROP POLICY IF EXISTS "Modification articles vente" ON sale_items;
DROP POLICY IF EXISTS "Suppression articles vente" ON sale_items;
DROP POLICY IF EXISTS "Créer articles vente" ON sale_items;
DROP POLICY IF EXISTS "Modifier articles vente" ON sale_items;
DROP POLICY IF EXISTS "Supprimer articles vente" ON sale_items;

CREATE POLICY "Créer articles vente"
  ON sale_items FOR INSERT
  TO authenticated
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Modifier articles vente"
  ON sale_items FOR UPDATE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'))
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Supprimer articles vente"
  ON sale_items FOR DELETE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

-- PAYMENTS
DROP POLICY IF EXISTS "Création paiements" ON payments;
DROP POLICY IF EXISTS "Modification paiements" ON payments;
DROP POLICY IF EXISTS "Suppression paiements" ON payments;
DROP POLICY IF EXISTS "Créer paiements" ON payments;
DROP POLICY IF EXISTS "Modifier paiements" ON payments;
DROP POLICY IF EXISTS "Supprimer paiements" ON payments;

CREATE POLICY "Créer paiements"
  ON payments FOR INSERT
  TO authenticated
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Modifier paiements"
  ON payments FOR UPDATE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'))
  WITH CHECK (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));

CREATE POLICY "Supprimer paiements"
  ON payments FOR DELETE
  TO authenticated
  USING (current_user_role() IN ('admin', 'super_admin', 'gestionnaire'));