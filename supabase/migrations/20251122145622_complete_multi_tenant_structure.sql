/*
  # Compléter la structure multi-tenant

  ## Description
  Ajout de company_id à toutes les tables et mise à jour des contraintes

  ## Changements
  1. Ajout company_id à toutes les tables métier
  2. Migration des données existantes vers l'entreprise par défaut
  3. Ajout des contraintes et index
  4. Ajout is_company_owner dans profiles
*/

-- Obtenir l'ID de l'entreprise par défaut
DO $$
DECLARE
  default_company_id uuid;
BEGIN
  SELECT id INTO default_company_id FROM companies LIMIT 1;
  
  -- 1. PROFILES - Ajouter is_company_owner si manquant
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'profiles' AND column_name = 'is_company_owner'
  ) THEN
    ALTER TABLE profiles ADD COLUMN is_company_owner boolean NOT NULL DEFAULT false;
  END IF;
  
  -- Mettre à jour les rôles pour inclure super_admin
  ALTER TABLE profiles DROP CONSTRAINT IF EXISTS profiles_role_check;
  ALTER TABLE profiles ADD CONSTRAINT profiles_role_check 
    CHECK (role IN ('super_admin', 'admin', 'gestionnaire'));
  
  -- S'assurer que tous les profils ont un company_id
  UPDATE profiles SET company_id = default_company_id WHERE company_id IS NULL;
  
  -- Marquer le premier admin comme propriétaire
  UPDATE profiles 
  SET is_company_owner = true
  WHERE role = 'admin' 
  AND company_id = default_company_id
  AND id = (SELECT id FROM profiles WHERE role = 'admin' ORDER BY created_at ASC LIMIT 1);
  
  -- Contrainte et index
  ALTER TABLE profiles DROP CONSTRAINT IF EXISTS profiles_company_id_fkey;
  ALTER TABLE profiles ADD CONSTRAINT profiles_company_id_fkey 
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
  
  ALTER TABLE profiles ALTER COLUMN company_id SET NOT NULL;
  
  CREATE INDEX IF NOT EXISTS idx_profiles_company ON profiles(company_id);
  CREATE INDEX IF NOT EXISTS idx_profiles_company_role ON profiles(company_id, role);
  
  -- 2. CATEGORIES
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'categories' AND column_name = 'company_id'
  ) THEN
    ALTER TABLE categories ADD COLUMN company_id uuid;
    UPDATE categories SET company_id = default_company_id;
    
    ALTER TABLE categories ADD CONSTRAINT categories_company_id_fkey 
      FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
    ALTER TABLE categories ALTER COLUMN company_id SET NOT NULL;
    
    -- Unicité par entreprise
    ALTER TABLE categories DROP CONSTRAINT IF EXISTS categories_nom_key;
    ALTER TABLE categories ADD CONSTRAINT categories_company_nom_unique UNIQUE (company_id, nom);
    
    CREATE INDEX idx_categories_company ON categories(company_id);
  END IF;
  
  -- 3. PRODUCTS
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'products' AND column_name = 'company_id'
  ) THEN
    ALTER TABLE products ADD COLUMN company_id uuid;
    UPDATE products SET company_id = default_company_id;
    
    ALTER TABLE products ADD CONSTRAINT products_company_id_fkey 
      FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
    ALTER TABLE products ALTER COLUMN company_id SET NOT NULL;
    
    -- Unicité par entreprise
    ALTER TABLE products DROP CONSTRAINT IF EXISTS products_code_key;
    ALTER TABLE products ADD CONSTRAINT products_company_code_unique UNIQUE (company_id, code);
    
    CREATE INDEX idx_products_company ON products(company_id);
    CREATE INDEX idx_products_company_stock ON products(company_id, stock_actuel);
  END IF;
  
  -- 4. CUSTOMERS
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'customers' AND column_name = 'company_id'
  ) THEN
    ALTER TABLE customers ADD COLUMN company_id uuid;
    UPDATE customers SET company_id = default_company_id;
    
    ALTER TABLE customers ADD CONSTRAINT customers_company_id_fkey 
      FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
    ALTER TABLE customers ALTER COLUMN company_id SET NOT NULL;
    
    CREATE INDEX idx_customers_company ON customers(company_id);
  END IF;
  
  -- 5. SALES
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'sales' AND column_name = 'company_id'
  ) THEN
    ALTER TABLE sales ADD COLUMN company_id uuid;
    UPDATE sales SET company_id = default_company_id;
    
    ALTER TABLE sales ADD CONSTRAINT sales_company_id_fkey 
      FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
    ALTER TABLE sales ALTER COLUMN company_id SET NOT NULL;
    
    -- Unicité par entreprise
    ALTER TABLE sales DROP CONSTRAINT IF EXISTS sales_numero_facture_key;
    ALTER TABLE sales ADD CONSTRAINT sales_company_numero_facture_unique UNIQUE (company_id, numero_facture);
    
    CREATE INDEX idx_sales_company ON sales(company_id);
    CREATE INDEX idx_sales_company_date ON sales(company_id, created_at DESC);
  END IF;
  
  -- 6. SALE_ITEMS
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'sale_items' AND column_name = 'company_id'
  ) THEN
    ALTER TABLE sale_items ADD COLUMN company_id uuid;
    
    -- Propager company_id depuis sales
    UPDATE sale_items si SET company_id = s.company_id
    FROM sales s WHERE si.sale_id = s.id;
    
    ALTER TABLE sale_items ADD CONSTRAINT sale_items_company_id_fkey 
      FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
    ALTER TABLE sale_items ALTER COLUMN company_id SET NOT NULL;
    
    CREATE INDEX idx_sale_items_company ON sale_items(company_id);
  END IF;
  
  -- 7. STOCK_MOVEMENTS
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'stock_movements' AND column_name = 'company_id'
  ) THEN
    ALTER TABLE stock_movements ADD COLUMN company_id uuid;
    UPDATE stock_movements SET company_id = default_company_id;
    
    ALTER TABLE stock_movements ADD CONSTRAINT stock_movements_company_id_fkey 
      FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
    ALTER TABLE stock_movements ALTER COLUMN company_id SET NOT NULL;
    
    CREATE INDEX idx_stock_movements_company ON stock_movements(company_id);
  END IF;
  
  -- 8. PAYMENTS
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'payments' AND column_name = 'company_id'
  ) THEN
    ALTER TABLE payments ADD COLUMN company_id uuid;
    UPDATE payments SET company_id = default_company_id;
    
    ALTER TABLE payments ADD CONSTRAINT payments_company_id_fkey 
      FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
    ALTER TABLE payments ALTER COLUMN company_id SET NOT NULL;
    
    CREATE INDEX idx_payments_company ON payments(company_id);
  END IF;
  
  -- 9. AUDIT_LOG
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'audit_log') THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'audit_log' AND column_name = 'company_id'
    ) THEN
      ALTER TABLE audit_log ADD COLUMN company_id uuid;
      UPDATE audit_log SET company_id = default_company_id;
      
      ALTER TABLE audit_log ADD CONSTRAINT audit_log_company_id_fkey 
        FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
      ALTER TABLE audit_log ALTER COLUMN company_id SET NOT NULL;
      
      CREATE INDEX idx_audit_log_company ON audit_log(company_id);
    END IF;
  END IF;
  
  -- 10. AUDIT_LOGS
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'audit_logs') THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'audit_logs' AND column_name = 'company_id'
    ) THEN
      ALTER TABLE audit_logs ADD COLUMN company_id uuid;
      UPDATE audit_logs SET company_id = default_company_id;
      
      ALTER TABLE audit_logs ADD CONSTRAINT audit_logs_company_id_fkey 
        FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
      ALTER TABLE audit_logs ALTER COLUMN company_id SET NOT NULL;
      
      CREATE INDEX idx_audit_logs_company ON audit_logs(company_id);
    END IF;
  END IF;
  
  -- 11. USER_INVITATIONS
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'user_invitations') THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_name = 'user_invitations' AND column_name = 'company_id'
    ) THEN
      ALTER TABLE user_invitations ADD COLUMN company_id uuid;
      UPDATE user_invitations SET company_id = default_company_id;
      
      ALTER TABLE user_invitations ADD CONSTRAINT user_invitations_company_id_fkey 
        FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
      ALTER TABLE user_invitations ALTER COLUMN company_id SET NOT NULL;
      
      CREATE INDEX idx_user_invitations_company ON user_invitations(company_id);
    END IF;
  END IF;
  
  RAISE NOTICE 'Migration multi-tenant complétée avec succès';
END $$;

-- Fonction helper pour obtenir le company_id de l'utilisateur courant
CREATE OR REPLACE FUNCTION get_user_company_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
  SELECT company_id FROM profiles WHERE id = auth.uid() LIMIT 1;
$$;

-- Commentaires
COMMENT ON TABLE companies IS 'Table centrale pour la gestion multi-entreprise';
COMMENT ON COLUMN profiles.company_id IS 'Entreprise à laquelle appartient l''utilisateur';
COMMENT ON COLUMN profiles.is_company_owner IS 'Propriétaire de l''entreprise (droits maximaux)';

-- Statistiques
ANALYZE companies;
ANALYZE profiles;
ANALYZE categories;
ANALYZE products;
ANALYZE customers;
ANALYZE sales;
ANALYZE sale_items;
ANALYZE stock_movements;
ANALYZE payments;