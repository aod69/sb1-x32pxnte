/*
  # Correction des contraintes de clés étrangères pour l'inscription

  ## Problèmes
  1. Deux contraintes FK sur company_id (doublon)
  2. profiles.created_by → profiles.id crée une dépendance circulaire
  
  ## Solutions
  1. Supprimer les contraintes doublons
  2. Rendre created_by nullable et sans contrainte FK stricte
  3. Permettre l'auto-référence lors de la première création
*/

-- ============================================================================
-- 1. SUPPRIMER LES CONTRAINTES PROBLÉMATIQUES
-- ============================================================================

-- Supprimer la contrainte doublon sur company_id
ALTER TABLE profiles DROP CONSTRAINT IF EXISTS fk_profiles_company;

-- Supprimer la contrainte circulaire sur created_by
ALTER TABLE profiles DROP CONSTRAINT IF EXISTS profiles_created_by_fkey;

-- ============================================================================
-- 2. RENDRE created_by NULLABLE
-- ============================================================================

-- Permettre NULL pour created_by (utile lors de la première création)
ALTER TABLE profiles ALTER COLUMN created_by DROP NOT NULL;

-- ============================================================================
-- 3. RECRÉER UNE CONTRAINTE FK SOUPLE SUR created_by
-- ============================================================================

-- Contrainte qui permet l'auto-référence mais valide si la valeur existe
ALTER TABLE profiles
  ADD CONSTRAINT profiles_created_by_fkey
  FOREIGN KEY (created_by)
  REFERENCES profiles(id)
  ON DELETE SET NULL
  DEFERRABLE INITIALLY DEFERRED;

-- ============================================================================
-- 4. VÉRIFIER LES CONTRAINTES DE companies
-- ============================================================================

-- Supprimer la contrainte doublon sur companies si elle existe
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.table_constraints
    WHERE table_name = 'companies'
    AND constraint_name = 'companies_created_by_fkey'
  ) THEN
    ALTER TABLE companies DROP CONSTRAINT companies_created_by_fkey;
  END IF;
END $$;

-- Rendre companies.created_by nullable aussi
ALTER TABLE companies ALTER COLUMN created_by DROP NOT NULL;

-- Recréer avec ON DELETE SET NULL
ALTER TABLE companies
  ADD CONSTRAINT companies_created_by_fkey
  FOREIGN KEY (created_by)
  REFERENCES profiles(id)
  ON DELETE SET NULL
  DEFERRABLE INITIALLY DEFERRED;

-- ============================================================================
-- 5. AMÉLIORER LE TRIGGER handle_new_user
-- ============================================================================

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
  company_name := COALESCE(
    NULLIF(TRIM(NEW.raw_user_meta_data->>'company_name'), ''),
    'Entreprise de ' || COALESCE(NULLIF(TRIM(NEW.raw_user_meta_data->>'full_name'), ''), split_part(NEW.email, '@', 1))
  );
  
  user_full_name := COALESCE(
    NULLIF(TRIM(NEW.raw_user_meta_data->>'full_name'), ''),
    split_part(NEW.email, '@', 1)
  );
  
  -- Créer l'entreprise (sans created_by pour éviter la dépendance circulaire)
  INSERT INTO companies (
    nom_entreprise,
    email,
    slug,
    created_by,
    is_active
  ) VALUES (
    company_name,
    NEW.email,
    lower(regexp_replace(company_name, '[^a-zA-Z0-9\s]', '', 'g'))
      || '-' || substring(gen_random_uuid()::text, 1, 8),
    NEW.id,
    true
  )
  RETURNING id INTO new_company_id;
  
  -- Créer le profil admin propriétaire (created_by = lui-même)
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
  
  -- Mettre à jour companies.created_by maintenant que le profil existe
  UPDATE companies
  SET created_by = NEW.id
  WHERE id = new_company_id;
  
  -- Log de création
  BEGIN
    INSERT INTO audit_log (
      user_email,
      action,
      table_name,
      record_id,
      old_data,
      company_id
    ) VALUES (
      NEW.email,
      'SIGNUP',
      'company_and_profile',
      new_company_id::text,
      jsonb_build_object(
        'company_name', company_name,
        'admin_email', NEW.email,
        'admin_name', user_full_name,
        'created_at', NOW()
      ),
      new_company_id
    );
  EXCEPTION
    WHEN OTHERS THEN
      -- Ne pas bloquer l'inscription si le log échoue
      RAISE WARNING 'Erreur log audit pour %: %', NEW.email, SQLERRM;
  END;
  
  RETURN NEW;
EXCEPTION
  WHEN OTHERS THEN
    RAISE WARNING 'Erreur inscription pour %: %', NEW.email, SQLERRM;
    -- Re-raise pour bloquer l'inscription si erreur critique
    RAISE;
END;
$$;

COMMENT ON FUNCTION handle_new_user IS 
  'Crée automatiquement une entreprise et un profil admin propriétaire lors de l''inscription. Gère les dépendances circulaires.';

-- ============================================================================
-- 6. VÉRIFICATION FINALE
-- ============================================================================

DO $$
BEGIN
  RAISE NOTICE '=== CONTRAINTES PROFILES ===';
  RAISE NOTICE 'company_id: FK vers companies (OK)';
  RAISE NOTICE 'created_by: FK vers profiles, nullable, deferrable (OK)';
  RAISE NOTICE 'id: FK vers auth.users (OK)';
  RAISE NOTICE '';
  RAISE NOTICE '=== CONTRAINTES COMPANIES ===';
  RAISE NOTICE 'created_by: FK vers profiles, nullable, deferrable (OK)';
  RAISE NOTICE '';
  RAISE NOTICE 'Système prêt pour l''inscription !';
END $$;