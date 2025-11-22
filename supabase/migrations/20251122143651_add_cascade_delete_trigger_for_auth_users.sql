/*
  # Ajout d'un trigger pour supprimer le profil quand l'utilisateur auth est supprimé
  
  ## Problème résolu
  Quand un utilisateur est supprimé dans auth.users, son profil reste dans la table profiles.
  Cela permet à l'utilisateur de se réinscrire et de retrouver son ancien rôle.
  
  ## Solution
  Créer un trigger qui supprime automatiquement le profil lorsque l'utilisateur 
  est supprimé dans auth.users.
  
  ## Sécurité
  Ce trigger garantit la cohérence entre auth.users et profiles.
*/

-- ============================================================================
-- Fonction pour gérer la suppression d'utilisateur auth
-- ============================================================================

CREATE OR REPLACE FUNCTION handle_auth_user_deleted()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
BEGIN
  -- Supprimer le profil correspondant
  DELETE FROM public.profiles
  WHERE id = OLD.id;
  
  -- Logger la suppression
  INSERT INTO public.audit_log (user_email, action, table_name, record_id, old_data)
  VALUES (
    OLD.email,
    'DELETE',
    'profiles',
    OLD.id::text,
    jsonb_build_object(
      'email', OLD.email,
      'deleted_at', NOW()
    )
  )
  ON CONFLICT DO NOTHING;
  
  RETURN OLD;
END;
$$;

-- ============================================================================
-- Créer le trigger sur auth.users
-- ============================================================================

DROP TRIGGER IF EXISTS on_auth_user_deleted ON auth.users;

CREATE TRIGGER on_auth_user_deleted
  AFTER DELETE ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION handle_auth_user_deleted();

-- ============================================================================
-- Résumé
-- ============================================================================

/*
✅ TRIGGER DE SUPPRESSION CASCADE CRÉÉ

Comportement :
1. Admin supprime l'utilisateur depuis l'interface
2. La fonction delete-user appelle supabase.auth.admin.deleteUser()
3. L'utilisateur est supprimé de auth.users
4. ⚡ Le trigger on_auth_user_deleted s'exécute automatiquement
5. Le profil est supprimé de la table profiles
6. Un log d'audit est créé

Résultat :
🗑️ Suppression complète et cohérente
🔒 Impossible de se réinscrire avec l'ancien rôle
📊 Audit trail maintenu
⚡ Automatique et fiable
*/
