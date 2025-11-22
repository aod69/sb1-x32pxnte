import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Les variables d\'environnement Supabase sont manquantes');
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey);

export type UserRole = 'super_admin' | 'admin' | 'gestionnaire';

export interface Profile {
  id: string;
  company_id: string;
  email: string;
  full_name: string;
  role: UserRole;
  is_company_owner: boolean;
  telephone?: string;
  is_active: boolean;
  created_at: string;
  updated_at: string;
  companies?: {
    nom_entreprise: string;
    slug: string;
  };
}
