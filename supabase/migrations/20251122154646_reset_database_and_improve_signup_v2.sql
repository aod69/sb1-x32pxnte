/*
  # Réinitialisation complète et amélioration du système d'inscription

  ## Objectif
  1. Supprimer toutes les données existantes
  2. Améliorer l'inscription : créer automatiquement une entreprise
  3. L'utilisateur qui s'inscrit devient admin propriétaire de son entreprise
*/

-- ============================================================================
-- 1. SUPPRIMER TOUTES LES DONNÉES EXISTANTES
-- ============================================================================

-- Supprimer dans l'ordre inverse des dépendances
TRUNCATE TABLE audit_logs CASCADE;
TRUNCATE TABLE audit_log CASCADE;
TRUNCATE TABLE user_invitations CASCADE;
TRUNCATE TABLE payments CASCADE;
TRUNCATE TABLE sale_items CASCADE;
TRUNCATE TABLE sales CASCADE;
TRUNCATE TABLE stock_movements CASCADE;
TRUNCATE TABLE products CASCADE;
TRUNCATE TABLE categories CASCADE;
TRUNCATE TABLE customers CASCADE;
TRUNCATE TABLE profiles CASCADE;
TRUNCATE TABLE companies CASCADE;

-- Supprimer tous les utilisateurs auth
DO $$
DECLARE
  user_record RECORD;
BEGIN
  FOR user_record IN SELECT id FROM auth.users LOOP
    BEGIN
      DELETE FROM auth.users WHERE id = user_record.id;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE WARNING 'Impossible de supprimer l''utilisateur %: %', user_record.id, SQLERRM;
    END;
  END LOOP;
END $$;

-- ============================================================================
-- 2. AMÉLIORER LE TRIGGER handle_new_user
-- ============================================================================

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS handle_new_user CASCADE;

CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  new_company_id uuid;
  company_name text;
  user_full_name text;
BEGIN
  -- Récupérer les données depuis les métadonnées
  company_name := NEW.raw_user_meta_data->>'company_name';
  user_full_name := NEW.raw_user_meta_data->>'full_name';
  
  -- Valeurs par défaut si non fournies
  IF company_name IS NULL OR company_name = '' THEN
    company_name := 'Entreprise de ' || COALESCE(user_full_name, split_part(NEW.email, '@', 1));
  END IF;
  
  IF user_full_name IS NULL OR user_full_name = '' THEN
    user_full_name := split_part(NEW.email, '@', 1);
  END IF;
  
  -- Créer l'entreprise
  INSERT INTO companies (
    nom_entreprise,
    email,
    slug,
    created_by,
    is_active
  ) VALUES (
    company_name,
    NEW.email,
    lower(replace(regexp_replace(company_name, '[^a-zA-Z0-9 ]', '', 'g'), ' ', '-')) || '-' || substring(gen_random_uuid()::text, 1, 8),
    NEW.id,
    true
  )
  RETURNING id INTO new_company_id;
  
  -- Créer le profil admin propriétaire
  INSERT INTO profiles (
    id,
    email,
    full_name,
    role,
    company_id,
    is_company_owner,
    is_active,
    created_by
  ) VALUES (
    NEW.id,
    NEW.email,
    user_full_name,
    'admin',
    new_company_id,
    true,
    true,
    NEW.id
  );
  
  -- Log de création
  INSERT INTO audit_log (
    user_email,
    action,
    table_name,
    record_id,
    old_data,
    company_id
  ) VALUES (
    NEW.email,
    'CREATE',
    'company_and_admin',
    new_company_id::text,
    jsonb_build_object(
      'company_name', company_name,
      'admin_email', NEW.email,
      'admin_name', user_full_name,
      'created_at', NOW()
    ),
    new_company_id
  );
  
  RETURN NEW;
EXCEPTION
  WHEN OTHERS THEN
    RAISE WARNING 'Erreur lors de la création entreprise/profil pour %: %', NEW.email, SQLERRM;
    RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION handle_new_user();

COMMENT ON FUNCTION handle_new_user IS 
  'Crée automatiquement une entreprise et un profil admin propriétaire lors de l''inscription';

-- ============================================================================
-- 3. FONCTIONS UTILITAIRES
-- ============================================================================

CREATE OR REPLACE FUNCTION has_super_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1 FROM profiles WHERE role = 'super_admin' LIMIT 1
  );
$$;

COMMENT ON FUNCTION has_super_admin IS 
  'Vérifie si au moins un super admin existe dans le système';

-- ============================================================================
-- 4. VÉRIFICATION FINALE
-- ============================================================================

DO $$
DECLARE
  companies_count int;
  profiles_count int;
  auth_users_count int;
BEGIN
  SELECT COUNT(*) INTO companies_count FROM companies;
  SELECT COUNT(*) INTO profiles_count FROM profiles;
  SELECT COUNT(*) INTO auth_users_count FROM auth.users;
  
  RAISE NOTICE '=== BASE DE DONNÉES RÉINITIALISÉE ===';
  RAISE NOTICE 'Companies: %', companies_count;
  RAISE NOTICE 'Profiles: %', profiles_count;
  RAISE NOTICE 'Auth Users: %', auth_users_count;
  RAISE NOTICE '====================================';
END $$;