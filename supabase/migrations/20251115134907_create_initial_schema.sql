/*
  # Création du schéma initial - Gestion Stock Pro

  ## Description
  Migration initiale pour l'application de gestion de stock en français.
  Création de toutes les tables nécessaires avec leurs relations.

  ## Tables créées
  
  ### 1. profiles
  - Profils utilisateurs étendus liés à auth.users
  - Champs: id, email, nom_complet, role, telephone, actif, dates
  - Rôles: admin, gestionnaire, consultant
  
  ### 2. categories
  - Catégories de produits
  - Champs: id, nom, description, dates
  
  ### 3. products
  - Produits en stock
  - Champs: code, nom, catégorie, prix, stocks (actuel/min/max), description
  
  ### 4. stock_movements
  - Historique des mouvements de stock
  - Champs: type (approvisionnement/vente/ajustement), quantité, avant/après, commentaire
  
  ### 5. customers
  - Clients de l'entreprise
  - Champs: nom, email, téléphone, adresse, solde_du
  
  ### 6. sales
  - Ventes effectuées
  - Champs: numéro facture, client, total, montant_paye, statut
  
  ### 7. sale_items
  - Détails des produits vendus
  - Champs: vente_id, produit, quantité, prix_unitaire
  
  ### 8. payments
  - Paiements reçus
  - Champs: vente_id, montant, méthode (espèces/carte/virement/orange_money)
  
  ### 9. company_settings
  - Paramètres de l'entreprise
  - Champs: nom, adresse, contacts, logo, SIRET, paramètres alertes
  
  ## Sécurité
  - RLS activé sur toutes les tables
  - Politiques d'accès par rôle
  - Admin: accès total
  - Gestionnaire: lecture/écriture (sauf settings)
  - Consultant: lecture seule
*/

-- Extension pour UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Table profiles (profils utilisateurs étendus)
CREATE TABLE IF NOT EXISTS profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text UNIQUE NOT NULL,
  nom_complet text NOT NULL,
  role text NOT NULL DEFAULT 'gestionnaire' CHECK (role IN ('admin', 'gestionnaire', 'consultant')),
  telephone text,
  actif boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Les utilisateurs peuvent voir tous les profils"
  ON profiles FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Les admins peuvent tout gérer sur les profils"
  ON profiles FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'admin'
    )
  );

-- Table categories
CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  nom text UNIQUE NOT NULL,
  description text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE categories ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Tous peuvent voir les catégories"
  ON categories FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admin et gestionnaire peuvent gérer les catégories"
  ON categories FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- Table products
CREATE TABLE IF NOT EXISTS products (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  code text UNIQUE NOT NULL,
  nom text NOT NULL,
  category_id uuid REFERENCES categories(id) ON DELETE SET NULL,
  prix_vente numeric(12,2) NOT NULL CHECK (prix_vente >= 0),
  stock_actuel integer NOT NULL DEFAULT 0 CHECK (stock_actuel >= 0),
  stock_minimum integer NOT NULL DEFAULT 0 CHECK (stock_minimum >= 0),
  stock_maximum integer NOT NULL DEFAULT 100 CHECK (stock_maximum >= stock_minimum),
  description text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE products ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Tous peuvent voir les produits"
  ON products FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admin et gestionnaire peuvent gérer les produits"
  ON products FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- Table stock_movements
CREATE TABLE IF NOT EXISTS stock_movements (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id uuid NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  type text NOT NULL CHECK (type IN ('approvisionnement', 'vente', 'ajustement')),
  quantite integer NOT NULL,
  stock_avant integer NOT NULL,
  stock_apres integer NOT NULL,
  commentaire text,
  user_id uuid REFERENCES profiles(id),
  created_at timestamptz DEFAULT now()
);

ALTER TABLE stock_movements ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Tous peuvent voir les mouvements de stock"
  ON stock_movements FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admin et gestionnaire peuvent créer des mouvements"
  ON stock_movements FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- Table customers
CREATE TABLE IF NOT EXISTS customers (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  nom text NOT NULL,
  email text,
  telephone text,
  adresse text,
  solde_du numeric(12,2) DEFAULT 0 CHECK (solde_du >= 0),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE customers ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Tous peuvent voir les clients"
  ON customers FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admin et gestionnaire peuvent gérer les clients"
  ON customers FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- Table sales
CREATE TABLE IF NOT EXISTS sales (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  numero_facture text UNIQUE NOT NULL,
  customer_id uuid REFERENCES customers(id) ON DELETE SET NULL,
  total numeric(12,2) NOT NULL CHECK (total >= 0),
  montant_paye numeric(12,2) DEFAULT 0 CHECK (montant_paye >= 0),
  statut text NOT NULL DEFAULT 'impayee' CHECK (statut IN ('payee', 'partielle', 'impayee')),
  user_id uuid REFERENCES profiles(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE sales ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Tous peuvent voir les ventes"
  ON sales FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admin et gestionnaire peuvent gérer les ventes"
  ON sales FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- Table sale_items
CREATE TABLE IF NOT EXISTS sale_items (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  sale_id uuid NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
  product_id uuid NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
  quantite integer NOT NULL CHECK (quantite > 0),
  prix_unitaire numeric(12,2) NOT NULL CHECK (prix_unitaire >= 0),
  created_at timestamptz DEFAULT now()
);

ALTER TABLE sale_items ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Tous peuvent voir les articles de vente"
  ON sale_items FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admin et gestionnaire peuvent gérer les articles de vente"
  ON sale_items FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- Table payments
CREATE TABLE IF NOT EXISTS payments (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  sale_id uuid NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
  montant numeric(12,2) NOT NULL CHECK (montant > 0),
  methode text NOT NULL CHECK (methode IN ('especes', 'carte', 'virement', 'orange_money')),
  user_id uuid REFERENCES profiles(id),
  created_at timestamptz DEFAULT now()
);

ALTER TABLE payments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Tous peuvent voir les paiements"
  ON payments FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admin et gestionnaire peuvent gérer les paiements"
  ON payments FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() AND profiles.role IN ('admin', 'gestionnaire')
    )
  );

-- Table company_settings
CREATE TABLE IF NOT EXISTS company_settings (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  nom_entreprise text NOT NULL,
  adresse text,
  telephone text,
  email text,
  siret text,
  logo_url text,
  alerte_stock_active boolean DEFAULT true,
  alerte_son boolean DEFAULT false,
  bloquer_vente_stock_zero boolean DEFAULT true,
  prochain_numero_facture integer DEFAULT 1,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE company_settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Tous peuvent voir les paramètres entreprise"
  ON company_settings FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Seuls les admins peuvent modifier les paramètres"
  ON company_settings FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'admin'
    )
  );

-- Insertion des paramètres par défaut
INSERT INTO company_settings (nom_entreprise, adresse, telephone) 
VALUES ('Gestion Stock Pro', 'Conakry, Guinée', '+224 XXX XXX XXX')
ON CONFLICT DO NOTHING;

-- Indexes pour optimiser les performances
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_stock ON products(stock_actuel);
CREATE INDEX IF NOT EXISTS idx_stock_movements_product ON stock_movements(product_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_date ON stock_movements(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_sales_customer ON sales(customer_id);
CREATE INDEX IF NOT EXISTS idx_sales_date ON sales(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_sales_statut ON sales(statut);
CREATE INDEX IF NOT EXISTS idx_sale_items_sale ON sale_items(sale_id);
CREATE INDEX IF NOT EXISTS idx_payments_sale ON payments(sale_id);
