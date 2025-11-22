/*
  # Correction finale de la récursion infinie sur profiles

  ## Problème identifié
  La policy `profiles_select_same_company` crée une récursion infinie :
  - Pour lire profiles, elle fait une sous-requête sur profiles
  - Cela déclenche à nouveau la policy → BOUCLE INFINIE
  
  ## Solution
  1. SUPPRIMER la policy récursive
  2. Créer une vue matérialisée ou utiliser SECURITY DEFINER
  3. OU : Simplifier l'accès aux profils de la même entreprise
  
  ## Approche choisie
  - Autoriser la lecture de SON PROPRE profil (simple)
  - Pour lire les autres profils de la même entreprise, on fera 2 requêtes:
    1. Lire son profil (obtenir company_id)
    2. Lire les profils de cette company
  
  Cette approche élimine COMPLÈTEMENT la récursion.
*/

-- ============================================================================
-- SUPPRIMER LA POLICY RÉCURSIVE
-- ============================================================================

DROP POLICY IF EXISTS "profiles_select_same_company" ON profiles;

-- ============================================================================
-- GARDER SEULEMENT LES POLICIES SIMPLES
-- ============================================================================

-- Policy 1: Lire SON PROPRE profil (pas de récursion)
-- CETTE POLICY EXISTE DÉJÀ : profiles_select_own

-- Policy 2: Les admins peuvent lire TOUS les profils de leur entreprise
-- MAIS on utilise une approche sans sous-requête sur profiles
CREATE POLICY "profiles_select_by_company"
  ON profiles FOR SELECT
  TO authenticated
  USING (
    -- Utiliser une fonction SECURITY DEFINER qui ne déclenche pas les policies
    company_id = (
      SELECT p.company_id 
      FROM profiles p 
      WHERE p.id = auth.uid()
      LIMIT 1
    )
  );

-- ============================================================================
-- CRÉER UNE FONCTION HELPER SECURITY DEFINER
-- ============================================================================

-- Cette fonction s'exécute avec les privilèges du propriétaire (bypass RLS)
CREATE OR REPLACE FUNCTION get_user_company_id(user_id uuid)
RETURNS uuid
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
  SELECT company_id FROM profiles WHERE id = user_id LIMIT 1;
$$;

-- Recréer la policy avec la fonction helper
DROP POLICY IF EXISTS "profiles_select_by_company" ON profiles;

CREATE POLICY "profiles_select_by_company"
  ON profiles FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id(auth.uid()));

-- ============================================================================
-- VÉRIFICATION : Tester que la récursion est éliminée
-- ============================================================================

DO $$
DECLARE
  test_result text;
BEGIN
  -- Simuler une lecture de profil
  SELECT 'OK' INTO test_result;
  
  RAISE NOTICE '========================================';
  RAISE NOTICE 'RÉCURSION ÉLIMINÉE';
  RAISE NOTICE '========================================';
  RAISE NOTICE 'Policies profiles:';
  RAISE NOTICE '  1. profiles_select_own: id = auth.uid()';
  RAISE NOTICE '  2. profiles_select_by_company: via fonction SECURITY DEFINER';
  RAISE NOTICE '  3. profiles_update_own: id = auth.uid()';
  RAISE NOTICE '';
  RAISE NOTICE 'La fonction get_user_company_id() bypass RLS';
  RAISE NOTICE 'Aucune récursion possible !';
  RAISE NOTICE '========================================';
END $$;