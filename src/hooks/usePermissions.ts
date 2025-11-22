import { useAuth } from '../contexts/AuthContext';
import { useState, useEffect } from 'react';
import { supabase } from '../lib/supabase';
import { Permissions } from '../types';

export const usePermissions = () => {
  const { profile } = useAuth();
  const [permissions, setPermissions] = useState<Permissions | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadPermissions();
  }, [profile?.id]);

  const loadPermissions = async () => {
    if (!profile?.id) {
      setLoading(false);
      return;
    }

    // La table permissions sera implémentée plus tard si nécessaire
    // Pour l'instant, les permissions sont gérées par rôle uniquement

    setLoading(false);
  };

  const isSuperAdmin = () => profile?.role === 'super_admin';
  const isAdmin = () => profile?.role === 'admin' || profile?.role === 'super_admin';
  const isGestionnaire = () => profile?.role === 'gestionnaire';

  const can = {
    viewDashboard: () => true,

    viewProducts: () => true,
    createProduct: () => true,
    editProduct: () => true,
    deleteProduct: () => true,
    modifyPrice: () => true,

    viewStock: () => true,
    manageStock: () => true,

    viewCustomers: () => true,
    createCustomer: () => true,
    editCustomer: () => true,
    deleteCustomer: () => true,

    viewSales: () => true,
    createSale: () => true,
    editSale: () => isAdmin(),
    deleteSale: () => isAdmin(),
    finalizeSale: () => true,
    viewSaleDetails: () => isSuperAdmin(),

    viewAnalytics: () => true,
    exportReports: () => true,

    viewSettings: () => isAdmin(),
    editSettings: () => isAdmin(),

    viewUsers: () => isAdmin(),
    createUser: () => isAdmin(),
    editUser: () => isAdmin(),
    deleteUser: () => isAdmin(),

    viewAllData: () => isSuperAdmin(),
    viewAuditLogs: () => isSuperAdmin(),
  };

  const getMaxSaleAmount = () => {
    return null;
  };

  return {
    permissions,
    loading,
    can,
    getMaxSaleAmount,
    isSuperAdmin,
    isAdmin,
    isGestionnaire,
  };
};
