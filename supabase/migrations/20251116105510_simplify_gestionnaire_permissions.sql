/*
  # Simplifier les permissions pour les gestionnaires

  ## Changements
  - Les gestionnaires ont maintenant accès complet à toutes les fonctionnalités
  - Seuls les paramètres restent réservés aux admins
  - Suppression des colonnes de permissions individuelles (can_delete_products, etc.)
  - Suppression de la table permissions (plus nécessaire)
  
  ## Note
  Les gestionnaires peuvent maintenant :
  - Voir et gérer tous les produits (créer, modifier, supprimer, changer prix)
  - Voir et gérer tous les clients
  - Voir et gérer toutes les ventes (créer, finaliser)
  - Voir les analyses et exporter des rapports
  - Gérer le stock
  
  Les admins gardent en plus :
  - Accès aux paramètres
  - Gestion des utilisateurs
*/

-- Supprimer la table permissions (plus nécessaire)
DROP TABLE IF EXISTS permissions CASCADE;

-- Mettre à jour les commentaires des rôles
COMMENT ON COLUMN profiles.role IS 'Role: super_admin (accès total), admin (gestion + paramètres), gestionnaire (gestion complète sauf paramètres)';
