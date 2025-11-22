/*
  # Création d'une fonction atomique pour générer les numéros de facture

  ## Problème
  Plusieurs ventes créées simultanément peuvent obtenir le même numéro de facture,
  causant une violation de la contrainte unique `sales_numero_facture_key`.

  ## Solution
  Créer une fonction PostgreSQL qui génère et réserve atomiquement le prochain
  numéro de facture, empêchant les doublons même en cas de requêtes concurrentes.

  ## Fonctionnalités
  1. Fonction `get_next_invoice_number()` qui retourne le prochain numéro formaté
  2. Incrémente automatiquement le compteur dans `company_settings`
  3. Utilise un verrou (FOR UPDATE) pour garantir l'atomicité
  4. Retourne le numéro au format "F001", "F002", etc.
*/

-- ============================================================================
-- FONCTION ATOMIQUE POUR GÉNÉRER LE NUMÉRO DE FACTURE
-- ============================================================================

CREATE OR REPLACE FUNCTION public.get_next_invoice_number()
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  next_num INTEGER;
  formatted_num TEXT;
  settings_id UUID;
BEGIN
  -- Verrouiller la ligne pour éviter les accès concurrents
  SELECT id, prochain_numero_facture
  INTO settings_id, next_num
  FROM company_settings
  LIMIT 1
  FOR UPDATE;
  
  -- Si aucun paramètre n'existe, en créer un
  IF settings_id IS NULL THEN
    INSERT INTO company_settings (
      nom_entreprise,
      prochain_numero_facture
    ) VALUES (
      'Mon Entreprise',
      2
    )
    RETURNING id, 1 INTO settings_id, next_num;
  ELSE
    -- Incrémenter le compteur
    UPDATE company_settings
    SET prochain_numero_facture = prochain_numero_facture + 1
    WHERE id = settings_id;
  END IF;
  
  -- Formater le numéro (F001, F002, etc.)
  formatted_num := 'F' || LPAD(next_num::TEXT, 3, '0');
  
  RETURN formatted_num;
END;
$$;

-- Grant execute à authenticated
GRANT EXECUTE ON FUNCTION public.get_next_invoice_number() TO authenticated;

-- ============================================================================
-- COMMENTAIRE POUR DOCUMENTATION
-- ============================================================================

COMMENT ON FUNCTION public.get_next_invoice_number() IS 
'Génère atomiquement le prochain numéro de facture unique. 
Utilise un verrou FOR UPDATE pour éviter les doublons en cas de requêtes concurrentes.
Retourne un numéro formaté (ex: F001, F002, etc.).';