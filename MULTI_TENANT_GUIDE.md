# Guide Multi-Entreprise (Multi-Tenant)

## Vue d'ensemble

Le système est maintenant configuré pour supporter plusieurs entreprises indépendantes avec une isolation complète des données.

## Architecture

### Modèle : Row-Level Multi-Tenancy
- Chaque entreprise a son propre `company_id`
- Les données sont isolées par RLS (Row Level Security)
- Partage des mêmes tables pour toutes les entreprises
- Performance optimale avec indexes composites

## Structure des données

### Table `companies`
Table centrale qui définit chaque entreprise :

```sql
- id (uuid)
- nom_entreprise (text)
- slug (text, unique)
- adresse, telephone, email, siret, logo_url
- settings (jsonb) :
  - alerte_stock_active
  - alerte_son
  - bloquer_vente_stock_zero
  - prochain_numero_facture
- subscription_plan : trial | standard | premium | enterprise
- max_users, max_products
- is_active, created_at, updated_at
```

### Tables avec `company_id`
Toutes les tables métier ont maintenant un champ `company_id` :
- profiles
- categories
- products
- customers
- sales
- sale_items
- payments
- stock_movements
- audit_log / audit_logs
- user_invitations

## Rôles et Permissions

### Super Admin
- Peut voir et gérer toutes les entreprises
- Peut créer de nouvelles entreprises
- Accès multi-tenant complet

### Propriétaire d'entreprise (is_company_owner = true)
- Accès complet à son entreprise
- Peut modifier les paramètres de l'entreprise
- Peut gérer les utilisateurs de son entreprise

### Admin
- Accès complet à son entreprise
- Peut modifier les paramètres de l'entreprise
- Peut gérer les utilisateurs de son entreprise

### Gestionnaire
- Accès lecture/écriture aux données de son entreprise
- Ne peut pas modifier les paramètres d'entreprise
- Ne peut pas gérer les utilisateurs

## Comment créer une nouvelle entreprise

### 1. Via SQL (Super Admin uniquement)

```sql
-- Créer une nouvelle entreprise
INSERT INTO companies (
  nom_entreprise,
  slug,
  adresse,
  telephone,
  email,
  subscription_plan,
  settings
) VALUES (
  'Ma Nouvelle Entreprise',
  'ma-nouvelle-entreprise',
  'Adresse...',
  '+224 XXX XXX XXX',
  'contact@entreprise.com',
  'standard',
  '{
    "alerte_stock_active": true,
    "alerte_son": false,
    "bloquer_vente_stock_zero": true,
    "prochain_numero_facture": 1
  }'::jsonb
)
RETURNING id;

-- Créer un utilisateur propriétaire pour cette entreprise
-- (Supposons que l'ID de l'entreprise créée est 'xxx-xxx-xxx')
-- L'utilisateur doit d'abord s'inscrire via l'interface
-- Ensuite, mettre à jour son profil :

UPDATE profiles
SET
  company_id = 'xxx-xxx-xxx',
  role = 'admin',
  is_company_owner = true
WHERE email = 'admin@entreprise.com';
```

### 2. Workflow d'inscription automatique (Recommandé)

Pour permettre aux nouvelles entreprises de s'inscrire :

1. Créer un formulaire d'inscription entreprise
2. À l'inscription :
   - Créer l'entreprise dans `companies`
   - Créer l'utilisateur dans `auth.users`
   - Créer le profil dans `profiles` avec :
     - `company_id` = ID de l'entreprise créée
     - `role` = 'admin'
     - `is_company_owner` = true

## Isolation des données

### RLS Policies

Toutes les tables utilisent des policies RLS pour assurer l'isolation :

```sql
-- Exemple pour la table products
CREATE POLICY "Users can view company products"
  ON products FOR SELECT
  TO authenticated
  USING (company_id = get_user_company_id());
```

La fonction `get_user_company_id()` retourne le `company_id` de l'utilisateur authentifié.

### Frontend

Le hook `useCompany()` facilite la gestion du `company_id` :

```typescript
import { useCompany } from '../hooks/useCompany';

const { companyId, withCompanyId } = useCompany();

// Ajouter automatiquement le company_id
const newProduct = withCompanyId({
  nom: 'Produit',
  prix: 100,
  // ...
});

await supabase.from('products').insert(newProduct);
```

## Migration des données existantes

Toutes les données existantes ont été migrées vers l'entreprise par défaut :
- **Entreprise** : EDAO BUSINESS
- **ID** : 91330a32-6383-406c-a382-34dd1110fddc

Aucune donnée n'a été perdue lors de la migration.

## Vérification de l'isolation

Pour tester que l'isolation fonctionne :

```sql
-- Se connecter avec un utilisateur de l'entreprise A
SELECT * FROM products; -- Ne voit que les produits de l'entreprise A

-- Se connecter avec un utilisateur de l'entreprise B
SELECT * FROM products; -- Ne voit que les produits de l'entreprise B

-- Super admin voit tout (si policy configurée)
```

## Contraintes et Validations

### Unicité par entreprise
Certains champs sont uniques par entreprise (pas globalement) :

- `categories.nom` : unique par (company_id, nom)
- `products.code` : unique par (company_id, code)
- `sales.numero_facture` : unique par (company_id, numero_facture)

Cela permet à chaque entreprise d'avoir ses propres codes produits, numéros de facture, etc.

## Limites et Quotas

Chaque entreprise peut avoir des limites configurées :

- `max_users` : Nombre maximum d'utilisateurs
- `max_products` : Nombre maximum de produits
- `subscription_plan` : Plan de souscription (trial, standard, premium, enterprise)

Ces limites peuvent être appliquées dans le code frontend ou via des triggers SQL.

## Maintenance

### Supprimer une entreprise

```sql
-- ATTENTION : Cela supprimera TOUTES les données de l'entreprise
-- (utilisateurs, produits, ventes, etc.) via CASCADE

DELETE FROM companies WHERE id = 'xxx-xxx-xxx';
```

### Désactiver une entreprise

```sql
-- Préférez désactiver plutôt que supprimer
UPDATE companies
SET is_active = false
WHERE id = 'xxx-xxx-xxx';

-- Puis ajoutez une policy pour bloquer l'accès aux entreprises inactives
```

## Support et Questions

Pour toute question sur l'architecture multi-tenant, consultez :
- Les migrations : `supabase/migrations/add_multi_tenant_*`
- Les RLS policies : `update_rls_policies_for_multi_tenant`
- Le code TypeScript : `src/types/index.ts`, `src/hooks/useCompany.ts`
