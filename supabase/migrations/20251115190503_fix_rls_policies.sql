/*
  # Correction des politiques RLS

  ## Problème
  Les politiques RLS actuelles créent une dépendance circulaire car elles interrogent
  la table profiles pour vérifier les rôles, mais les utilisateurs ne peuvent pas
  lire leur propre profil sans ces vérifications.

  ## Solution
  1. Ajouter une politique permettant aux utilisateurs de lire leur propre profil
  2. Simplifier les autres politiques pour éviter les dépendances circulaires
  3. Utiliser une fonction helper pour vérifier les rôles efficacement

  ## Changements
  - Création d'une fonction get_user_role() pour obtenir le rôle de l'utilisateur actuel
  - Mise à jour de toutes les politiques pour utiliser cette fonction
  - Ajout d'une politique pour que les utilisateurs puissent lire leur propre profil
*/

-- Supprimer les anciennes politiques
DROP POLICY IF EXISTS "Les utilisateurs peuvent voir tous les profils" ON profiles;
DROP POLICY IF EXISTS "Les admins peuvent tout gérer sur les profils" ON profiles;

-- Créer une fonction pour obtenir le rôle de l'utilisateur connecté
CREATE OR REPLACE FUNCTION get_user_role()
RETURNS text AS $$
  SELECT role FROM profiles WHERE id = auth.uid();
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- Nouvelle politique pour que chaque utilisateur puisse lire son propre profil
CREATE POLICY "Les utilisateurs peuvent voir leur propre profil"
  ON profiles FOR SELECT
  TO authenticated
  USING (id = auth.uid());

-- Politique pour que les utilisateurs authentifiés voient tous les profils
CREATE POLICY "Les utilisateurs peuvent voir tous les profils"
  ON profiles FOR SELECT
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire', 'consultant'));

-- Politique pour que les admins puissent tout gérer
CREATE POLICY "Les admins peuvent modifier les profils"
  ON profiles FOR ALL
  TO authenticated
  USING (get_user_role() = 'admin')
  WITH CHECK (get_user_role() = 'admin');

-- Mettre à jour les autres politiques pour utiliser la fonction
DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les catégories" ON categories;
CREATE POLICY "Admin et gestionnaire peuvent gérer les catégories"
  ON categories FOR ALL
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les produits" ON products;
CREATE POLICY "Admin et gestionnaire peuvent gérer les produits"
  ON products FOR ALL
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

DROP POLICY IF EXISTS "Admin et gestionnaire peuvent créer des mouvements" ON stock_movements;
CREATE POLICY "Admin et gestionnaire peuvent créer des mouvements"
  ON stock_movements FOR INSERT
  TO authenticated
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les clients" ON customers;
CREATE POLICY "Admin et gestionnaire peuvent gérer les clients"
  ON customers FOR ALL
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les ventes" ON sales;
CREATE POLICY "Admin et gestionnaire peuvent gérer les ventes"
  ON sales FOR ALL
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les articles de vente" ON sale_items;
CREATE POLICY "Admin et gestionnaire peuvent gérer les articles de vente"
  ON sale_items FOR ALL
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

DROP POLICY IF EXISTS "Admin et gestionnaire peuvent gérer les paiements" ON payments;
CREATE POLICY "Admin et gestionnaire peuvent gérer les paiements"
  ON payments FOR ALL
  TO authenticated
  USING (get_user_role() IN ('admin', 'gestionnaire'))
  WITH CHECK (get_user_role() IN ('admin', 'gestionnaire'));

DROP POLICY IF EXISTS "Seuls les admins peuvent modifier les paramètres" ON company_settings;
CREATE POLICY "Seuls les admins peuvent modifier les paramètres"
  ON company_settings FOR ALL
  TO authenticated
  USING (get_user_role() = 'admin')
  WITH CHECK (get_user_role() = 'admin');
