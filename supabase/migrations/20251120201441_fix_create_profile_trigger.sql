/*
  # Correction du trigger de création de profil
  
  ## Problème
  Le trigger create_profile_for_user essaie d'insérer dans la table permissions
  qui n'existe pas, ce qui fait échouer la création du profil.
  
  ## Solution
  Supprimer la partie qui insère dans permissions et simplifier le trigger.
*/

-- Recréer la fonction sans la partie permissions
CREATE OR REPLACE FUNCTION create_profile_for_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'pg_temp'
AS $$
DECLARE
  user_count integer;
  new_role text;
BEGIN
  -- Compter les profils existants
  SELECT COUNT(*) INTO user_count FROM profiles;
  
  -- Le premier utilisateur est super_admin, les autres sont gestionnaire
  IF user_count = 0 THEN
    new_role := 'super_admin';
  ELSE
    new_role := 'gestionnaire';
  END IF;
  
  -- Insérer le profil
  INSERT INTO profiles (id, email, role, is_active, full_name)
  VALUES (
    NEW.id, 
    NEW.email, 
    new_role, 
    true, 
    COALESCE(NEW.raw_user_meta_data->>'full_name', '')
  )
  ON CONFLICT (id) DO NOTHING;
  
  RETURN NEW;
EXCEPTION
  WHEN OTHERS THEN
    -- Log l'erreur mais ne pas bloquer la création de l'utilisateur
    RAISE WARNING 'Erreur creation profil: %', SQLERRM;
    RETURN NEW;
END;
$$;