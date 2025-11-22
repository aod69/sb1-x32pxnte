/*
  # Correction complète de la synchronisation auth.users ↔ profiles

  ## Problème
  - Utilisateurs dans auth.users mais pas dans profiles peuvent se connecter
  - Le trigger handle_auth_user_deleted tente d'insérer dans audit_log sans company_id

  ## Solutions
  1. Corriger le trigger handle_auth_user_deleted
  2. Créer fonction sécurisée delete_user_account()
  3. Créer trigger pour supprimer auth.users quand profiles est supprimé
  4. Nettoyer les utilisateurs orphelins
*/

-- ============================================================================
-- 1. CORRIGER LE TRIGGER handle_auth_user_deleted EXISTANT
-- ============================================================================

CREATE OR REPLACE FUNCTION handle_auth_user_deleted()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  user_company_id uuid;
BEGIN
  -- Récupérer le company_id du profil avant qu'il ne soit supprimé
  SELECT company_id INTO user_company_id
  FROM profiles
  WHERE id = OLD.id;
  
  -- Insérer dans audit_log seulement si on a un company_id
  IF user_company_id IS NOT NULL THEN
    INSERT INTO audit_log (
      user_email,
      action,
      table_name,
      record_id,
      old_data,
      company_id
    ) VALUES (
      OLD.email,
      'DELETE',
      'auth.users',
      OLD.id::text,
      jsonb_build_object(
        'email', OLD.email,
        'deleted_at', NOW()
      ),
      user_company_id
    )
    ON CONFLICT DO NOTHING;
  END IF;
  
  RETURN OLD;
EXCEPTION
  WHEN OTHERS THEN
    -- En cas d'erreur, on ne bloque pas la suppression
    RAISE WARNING 'Erreur dans handle_auth_user_deleted: %', SQLERRM;
    RETURN OLD;
END;
$$;

-- ============================================================================
-- 2. TRIGGER POUR SUPPRIMER auth.users QUAND profiles EST SUPPRIMÉ
-- ============================================================================

CREATE OR REPLACE FUNCTION delete_auth_user_on_profile_delete()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  -- Log d'audit avant suppression
  INSERT INTO audit_log (
    user_email,
    action,
    table_name,
    record_id,
    old_data,
    company_id
  ) VALUES (
    OLD.email,
    'DELETE',
    'profiles',
    OLD.id::text,
    row_to_json(OLD)::jsonb,
    OLD.company_id
  )
  ON CONFLICT DO NOTHING;
  
  -- Supprimer l'utilisateur de auth.users
  DELETE FROM auth.users WHERE id = OLD.id;
  
  RETURN OLD;
EXCEPTION
  WHEN OTHERS THEN
    -- En cas d'erreur, on log mais on ne bloque pas
    RAISE WARNING 'Erreur lors de la suppression de auth.users pour %: %', OLD.id, SQLERRM;
    RETURN OLD;
END;
$$;

-- Créer le trigger
DROP TRIGGER IF EXISTS on_profile_delete_cascade_to_auth ON profiles;
CREATE TRIGGER on_profile_delete_cascade_to_auth
  AFTER DELETE ON profiles
  FOR EACH ROW
  EXECUTE FUNCTION delete_auth_user_on_profile_delete();

-- ============================================================================
-- 3. FONCTION SÉCURISÉE POUR SUPPRIMER UN UTILISATEUR
-- ============================================================================

CREATE OR REPLACE FUNCTION delete_user_account(user_id_to_delete uuid)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  current_user_id uuid;
  current_user_role text;
  current_user_company uuid;
  target_user_company uuid;
  target_user_email text;
BEGIN
  current_user_id := auth.uid();
  
  IF current_user_id IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Non authentifié');
  END IF;
  
  SELECT role, company_id INTO current_user_role, current_user_company
  FROM profiles WHERE id = current_user_id;
  
  IF current_user_role NOT IN ('admin', 'super_admin') THEN
    RETURN json_build_object('success', false, 'error', 'Permissions insuffisantes');
  END IF;
  
  IF current_user_id = user_id_to_delete THEN
    RETURN json_build_object('success', false, 'error', 'Auto-suppression interdite');
  END IF;
  
  SELECT company_id, email INTO target_user_company, target_user_email
  FROM profiles WHERE id = user_id_to_delete;
  
  IF target_user_company IS NULL THEN
    RETURN json_build_object('success', false, 'error', 'Utilisateur non trouvé');
  END IF;
  
  IF current_user_role = 'admin' AND current_user_company != target_user_company THEN
    RETURN json_build_object('success', false, 'error', 'Suppression inter-entreprise interdite');
  END IF;
  
  -- Supprimer le profil (le trigger s'occupera de auth.users)
  DELETE FROM profiles WHERE id = user_id_to_delete;
  
  RETURN json_build_object(
    'success', true,
    'message', 'Utilisateur supprimé avec succès',
    'deleted_user_id', user_id_to_delete,
    'deleted_user_email', target_user_email
  );
  
EXCEPTION
  WHEN OTHERS THEN
    RETURN json_build_object('success', false, 'error', SQLERRM);
END;
$$;

GRANT EXECUTE ON FUNCTION delete_user_account(uuid) TO authenticated;

-- ============================================================================
-- 4. FONCTION POUR NETTOYER LES UTILISATEURS ORPHELINS
-- ============================================================================

CREATE OR REPLACE FUNCTION cleanup_orphaned_auth_users()
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  orphaned_count integer;
  orphaned_users_list text[];
BEGIN
  -- Récupérer la liste des utilisateurs orphelins
  SELECT 
    COUNT(*),
    array_agg(au.email)
  INTO orphaned_count, orphaned_users_list
  FROM auth.users au
  LEFT JOIN profiles p ON p.id = au.id
  WHERE p.id IS NULL;
  
  -- Supprimer les utilisateurs orphelins
  -- Le trigger handle_auth_user_deleted ne trouvera pas de profil
  -- donc il ne tentera pas d'insérer dans audit_log
  DELETE FROM auth.users
  WHERE id IN (
    SELECT au.id
    FROM auth.users au
    LEFT JOIN profiles p ON p.id = au.id
    WHERE p.id IS NULL
  );
  
  RETURN json_build_object(
    'success', true,
    'orphaned_users_deleted', COALESCE(orphaned_count, 0),
    'emails', COALESCE(orphaned_users_list, ARRAY[]::text[])
  );
  
EXCEPTION
  WHEN OTHERS THEN
    RETURN json_build_object('success', false, 'error', SQLERRM);
END;
$$;

GRANT EXECUTE ON FUNCTION cleanup_orphaned_auth_users() TO authenticated;

-- ============================================================================
-- 5. VUE POUR MONITORER LES UTILISATEURS ORPHELINS
-- ============================================================================

CREATE OR REPLACE VIEW orphaned_auth_users AS
SELECT 
  au.id,
  au.email,
  au.created_at,
  au.last_sign_in_at,
  au.email_confirmed_at
FROM auth.users au
LEFT JOIN profiles p ON p.id = au.id
WHERE p.id IS NULL;

COMMENT ON VIEW orphaned_auth_users IS 'Utilisateurs dans auth.users sans profil correspondant';

-- ============================================================================
-- 6. NETTOYAGE INITIAL
-- ============================================================================

-- Nettoyer les utilisateurs orphelins existants
DO $$
DECLARE
  cleanup_result json;
BEGIN
  SELECT cleanup_orphaned_auth_users() INTO cleanup_result;
  RAISE NOTICE 'Nettoyage initial: %', cleanup_result;
END $$;