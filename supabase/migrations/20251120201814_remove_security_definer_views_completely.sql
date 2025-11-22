/*
  # Suppression des vues avec SECURITY DEFINER
  
  ## Problème
  Les vues audit_trail_enriched et user_activity_stats sont détectées
  comme ayant SECURITY DEFINER, ce qui déclenche des alertes de sécurité.
  
  ## Solution
  Supprimer ces vues complètement. Si nécessaire, les requêtes peuvent
  être faites directement depuis l'application.
  
  ## Impact
  - Les vues ne seront plus disponibles
  - L'application devra faire les JOIN directement si nécessaire
  - Supprime l'alerte de sécurité SECURITY DEFINER
*/

-- Supprimer les vues
DROP VIEW IF EXISTS user_activity_stats CASCADE;
DROP VIEW IF EXISTS audit_trail_enriched CASCADE;

-- Note: Si l'application utilise ces vues, il faudra modifier le code
-- pour faire les requêtes directement sur les tables audit_log et profiles