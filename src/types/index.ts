export interface Company {
  id: string;
  nom_entreprise: string;
  slug: string;
  adresse?: string;
  telephone?: string;
  email?: string;
  siret?: string;
  logo_url?: string;
  is_active: boolean;
  subscription_plan: 'trial' | 'standard' | 'premium' | 'enterprise';
  subscription_expires_at?: string;
  max_users: number;
  settings: {
    alerte_stock_active: boolean;
    alerte_son: boolean;
    bloquer_vente_stock_zero: boolean;
    prochain_numero_facture: number;
  };
  created_by?: string;
  created_at: string;
  updated_at: string;
}

export interface Category {
  id: string;
  company_id: string;
  nom: string;
  description?: string;
  created_at: string;
  updated_at: string;
}

export interface Product {
  id: string;
  company_id: string;
  code: string;
  nom: string;
  category_id?: string;
  prix_vente: number;
  stock_actuel: number;
  stock_minimum: number;
  stock_maximum: number;
  description?: string;
  created_at: string;
  updated_at: string;
  created_by?: string;
  categories?: Category;
  profiles?: {
    full_name: string;
  };
}

export interface StockMovement {
  id: string;
  company_id: string;
  product_id: string;
  type: 'approvisionnement' | 'vente' | 'ajustement';
  quantite: number;
  stock_avant: number;
  stock_apres: number;
  commentaire?: string;
  user_id?: string;
  created_at: string;
  products?: Product;
  profiles?: {
    full_name: string;
  };
}

export interface Customer {
  id: string;
  company_id: string;
  nom: string;
  email?: string;
  telephone?: string;
  adresse?: string;
  solde_du: number;
  created_at: string;
  updated_at: string;
  created_by?: string;
  profiles?: {
    full_name: string;
  };
}

export interface Sale {
  id: string;
  company_id: string;
  numero_facture: string;
  customer_id?: string;
  total: number;
  montant_paye: number;
  statut: 'payee' | 'partielle' | 'impayee';
  user_id?: string;
  created_by?: string;
  created_at: string;
  updated_at: string;
  customers?: Customer;
  profiles?: {
    full_name: string;
  };
}

export interface SaleItem {
  id: string;
  company_id: string;
  sale_id: string;
  product_id: string;
  quantite: number;
  prix_unitaire: number;
  created_at: string;
  products?: Product;
}

export interface Payment {
  id: string;
  company_id: string;
  sale_id: string;
  montant: number;
  methode: 'especes' | 'carte' | 'virement' | 'orange_money';
  user_id?: string;
  created_at: string;
  profiles?: {
    full_name: string;
  };
}

export interface CompanySettings {
  id: string;
  nom_entreprise: string;
  adresse?: string;
  telephone?: string;
  email?: string;
  siret?: string;
  logo_url?: string;
  alerte_stock_active: boolean;
  alerte_son: boolean;
  bloquer_vente_stock_zero: boolean;
  prochain_numero_facture: number;
  created_at: string;
  updated_at: string;
}

export type StockStatus = 'rupture' | 'critique' | 'faible' | 'bon';

export const getStockStatus = (product: Product): StockStatus => {
  if (product.stock_actuel === 0) return 'rupture';
  if (product.stock_actuel < product.stock_minimum * 0.5) return 'critique';
  if (product.stock_actuel < product.stock_minimum) return 'faible';
  return 'bon';
};

export const getStockColor = (status: StockStatus): string => {
  const colors = {
    rupture: 'text-red-600 bg-red-50',
    critique: 'text-orange-600 bg-orange-50',
    faible: 'text-yellow-600 bg-yellow-50',
    bon: 'text-green-600 bg-green-50',
  };
  return colors[status];
};

export const getStockBadgeColor = (status: StockStatus): string => {
  const colors = {
    rupture: 'bg-red-500',
    critique: 'bg-orange-500',
    faible: 'bg-yellow-500',
    bon: 'bg-green-500',
  };
  return colors[status];
};

export const formatCurrency = (amount: number): string => {
  return new Intl.NumberFormat('fr-GN', {
    style: 'decimal',
    minimumFractionDigits: 0,
    maximumFractionDigits: 0,
  }).format(amount) + ' GNF';
};

export const formatDate = (date: string): string => {
  return new Intl.DateTimeFormat('fr-FR', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  }).format(new Date(date));
};

export const formatDateShort = (date: string): string => {
  return new Intl.DateTimeFormat('fr-FR', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
  }).format(new Date(date));
};
