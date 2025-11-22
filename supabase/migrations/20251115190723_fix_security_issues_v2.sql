/*
  # Correction des problèmes de sécurité et de performance

  ## Problèmes résolus
  
  ### 1. Index manquants sur les clés étrangères
  - Ajout d'index sur payments.user_id
  - Ajout d'index sur sale_items.product_id
  - Ajout d'index sur sales.user_id
  - Ajout d'index sur stock_movements.user_id
  
  ### 2. Optimisation RLS - Auth Function Evaluation
  - Correction de la politique RLS sur profiles pour utiliser (SELECT auth.uid())
  
  ### 3. Politiques RLS multiples permissives
  - Consolidation des politiques SELECT pour éviter les doublons
  - Une seule politique par action par rôle
  
  ### 4. Fonction avec search_path mutable
  - Correction de la fonction get_user_role avec search_path sécurisé
  
  ## Notes
  - Les index "inutilisés" sont conservés car ils seront utilisés en production
  - La protection contre les mots de passe compromis doit être activée via le dashboard Supabase
*/

-- Créer les index manquants sur les clés étrangères
CREATE INDEX IF NOT EXISTS idx_payments_user ON payments(user_id);
CREATE INDEX IF NOT EXISTS idx_sale_items_product ON sale_items(product_id);
CREATE INDEX IF NOT EXISTS idx_sales_user ON sales(user_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_user ON stock_movements(user_id);

-- PROFILES: Supprimer les politiques en double et optimiser
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir leur propre profil" ON profiles;
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir tous les profils" ON profiles;
DROP POLICY IF EXISTS "Les admins peuvent modifier les profils" ON profiles;

-- Politique SELECT optimisée avec (SELECT auth.uid())
CREATE POLICY "Les utilisateurs peuvent voir leur profil et les autres si autorisés"
  ON profiles FOR SELECT
  TO authenticated
  USING (
    id = (SELECT auth.uid()) OR 
    get_user_role() IN ('admin', 'gestionnaire', 'consultant')
  );

CREATE POLICY "Les admins peuvent modifier les profils"
  ON profiles FOR INSERT
  TO authenticated
  WITH CHECK (get_user_role() = 'admin');

CREATE POLICY "Les admins peuvent mettre à jour les profils"
  ON profiles FOR UPDATE
  TO authenticated
  USING (get_user_role() = 'admin')
  WITH CHECK (get_user_role() = 'admin');

CREATE POLICY "Les admins peuvent supprimer les profils"
  ON profiles FOR DELETE
  TO authenticated
  USING (get_user_role() = 'admin');

-- CATEGORIES: Consolidation des politiques
DROP POLICY IF EXISTS "Tous peuvent voir les catégories" ON categories;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les catégories" ON categories;

CREATE POLICY "Lecture des catégories"
  ON categories FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Gestion des catégories"
  ON categories FOR INSERT
  TO authenticated
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Modification des catégories"
  ON categories FOR UPDATE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Suppression des catégories"
  ON categories FOR DELETE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'));

-- PRODUCTS: Consolidation des politiques
DROP POLICY IF EXISTS "Tous peuvent voir les produits" ON products;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les produits" ON products;

CREATE POLICY "Lecture des produits"
  ON products FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Création des produits"
  ON products FOR INSERT
  TO authenticated
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Modification des produits"
  ON products FOR UPDATE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Suppression des produits"
  ON products FOR DELETE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'));

-- STOCK_MOVEMENTS: Consolidation
DROP POLICY IF EXISTS "Tous peuvent voir les mouvements de stock" ON stock_movements;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent créer des mouvements" ON stock_movements;

CREATE POLICY "Lecture des mouvements de stock"
  ON stock_movements FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Création des mouvements de stock"
  ON stock_movements FOR INSERT
  TO authenticated
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

-- CUSTOMERS: Consolidation des politiques
DROP POLICY IF EXISTS "Tous peuvent voir les clients" ON customers;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les clients" ON customers;

CREATE POLICY "Lecture des clients"
  ON customers FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Création des clients"
  ON customers FOR INSERT
  TO authenticated
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Modification des clients"
  ON customers FOR UPDATE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Suppression des clients"
  ON customers FOR DELETE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'));

-- SALES: Consolidation des politiques
DROP POLICY IF EXISTS "Tous peuvent voir les ventes" ON sales;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les ventes" ON sales;

CREATE POLICY "Lecture des ventes"
  ON sales FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Création des ventes"
  ON sales FOR INSERT
  TO authenticated
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Modification des ventes"
  ON sales FOR UPDATE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Suppression des ventes"
  ON sales FOR DELETE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'));

-- SALE_ITEMS: Consolidation des politiques
DROP POLICY IF EXISTS "Tous peuvent voir les articles de vente" ON sale_items;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les articles de vente" ON sale_items;

CREATE POLICY "Lecture des articles de vente"
  ON sale_items FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Création des articles de vente"
  ON sale_items FOR INSERT
  TO authenticated
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Modification des articles de vente"
  ON sale_items FOR UPDATE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Suppression des articles de vente"
  ON sale_items FOR DELETE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'));

-- PAYMENTS: Consolidation des politiques
DROP POLICY IF EXISTS "Tous peuvent voir les paiements" ON payments;
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les paiements" ON payments;

CREATE POLICY "Lecture des paiements"
  ON payments FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Création des paiements"
  ON payments FOR INSERT
  TO authenticated
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Modification des paiements"
  ON payments FOR UPDATE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

CREATE POLICY "Suppression des paiements"
  ON payments FOR DELETE
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'));

-- COMPANY_SETTINGS: Consolidation des politiques
DROP POLICY IF EXISTS "Tous peuvent voir les paramètres entreprise" ON company_settings;
DROP POLICY IF EXISTS "Seuls les admins peuvent modifier les paramètres" ON company_settings;

CREATE POLICY "Lecture des paramètres"
  ON company_settings FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Modification des paramètres"
  ON company_settings FOR INSERT
  TO authenticated
  WITH CHECK (get_user_role() = 'admin');

CREATE POLICY "Mise à jour des paramètres"
  ON company_settings FOR UPDATE
  TO authenticated
  USING (get_user_role() = 'admin')
  WITH CHECK (get_user_role() = 'admin');

CREATE POLICY "Suppression des paramètres"
  ON company_settings FOR DELETE
  TO authenticated
  USING (get_user_role() = 'admin');

-- Recréer la fonction get_user_role avec un search_path sécurisé
CREATE OR REPLACE FUNCTION get_user_role()
RETURNS text AS $$
  SELECT role FROM profiles WHERE id = auth.uid();
$$ LANGUAGE sql SECURITY DEFINER STABLE SET search_path = public, pg_temp;
