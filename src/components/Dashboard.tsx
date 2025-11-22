import React, { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import {
  TrendingUp,
  Package,
  AlertCircle,
  Users,
  ArrowUp,
  ArrowDown,
  Activity
} from 'lucide-react';
import { formatCurrency, formatDate, getStockStatus } from '../types';

interface DashboardStats {
  ventesJour: number;
  ventesSemaine: number;
  ventesMois: number;
  totalProduits: number;
  alertesStock: number;
  totalClients: number;
  variationSemaine: number;
  variationMois: number;
}

interface RecentActivity {
  type: string;
  description: string;
  montant?: number;
  date: string;
}

export const Dashboard: React.FC = () => {
  const [stats, setStats] = useState<DashboardStats>({
    ventesJour: 0,
    ventesSemaine: 0,
    ventesMois: 0,
    totalProduits: 0,
    alertesStock: 0,
    totalClients: 0,
    variationSemaine: 0,
    variationMois: 0,
  });
  const [recentActivity, setRecentActivity] = useState<RecentActivity[]>([]);
  const [criticalProducts, setCriticalProducts] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadDashboardData();
  }, []);

  const loadDashboardData = async () => {
    setLoading(true);

    const now = new Date();
    const startOfDay = new Date(now.getFullYear(), now.getMonth(), now.getDate()).toISOString();

    const startOfWeek = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000).toISOString();
    const startOfMonth = new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000).toISOString();

    const startOfPrevWeek = new Date(now.getTime() - 14 * 24 * 60 * 60 * 1000).toISOString();
    const endOfPrevWeek = startOfWeek;

    const startOfPrevMonth = new Date(now.getTime() - 60 * 24 * 60 * 60 * 1000).toISOString();
    const endOfPrevMonth = startOfMonth;

    const [
      salesDay,
      salesWeek,
      salesMonth,
      salesPrevWeek,
      salesPrevMonth,
      products,
      customers,
      movements
    ] = await Promise.all([
      supabase.from('sales').select('total').gte('created_at', startOfDay),
      supabase.from('sales').select('total').gte('created_at', startOfWeek),
      supabase.from('sales').select('total').gte('created_at', startOfMonth),
      supabase.from('sales').select('total').gte('created_at', startOfPrevWeek).lt('created_at', endOfPrevWeek),
      supabase.from('sales').select('total').gte('created_at', startOfPrevMonth).lt('created_at', endOfPrevMonth),
      supabase.from('products').select('*, categories(nom)'),
      supabase.from('customers').select('id'),
      supabase.from('stock_movements').select('*, products(nom), profiles(full_name)').order('created_at', { ascending: false }).limit(5)
    ]);

    const ventesJour = salesDay.data?.reduce((sum, s) => sum + Number(s.total), 0) || 0;
    const ventesSemaine = salesWeek.data?.reduce((sum, s) => sum + Number(s.total), 0) || 0;
    const ventesMois = salesMonth.data?.reduce((sum, s) => sum + Number(s.total), 0) || 0;
    const ventesPrevWeek = salesPrevWeek.data?.reduce((sum, s) => sum + Number(s.total), 0) || 0;
    const ventesPrevMonth = salesPrevMonth.data?.reduce((sum, s) => sum + Number(s.total), 0) || 0;

    const productsData = products.data || [];
    const alertProducts = productsData.filter(p => {
      const status = getStockStatus(p);
      return status === 'rupture' || status === 'critique';
    });

    setCriticalProducts(alertProducts.slice(0, 5));

    const calculateVariation = (current: number, previous: number): number => {
      if (previous === 0) {
        return current > 0 ? 100 : 0;
      }
      return ((current - previous) / previous) * 100;
    };

    setStats({
      ventesJour,
      ventesSemaine,
      ventesMois,
      totalProduits: productsData.length,
      alertesStock: alertProducts.length,
      totalClients: customers.data?.length || 0,
      variationSemaine: calculateVariation(ventesSemaine, ventesPrevWeek),
      variationMois: calculateVariation(ventesMois, ventesPrevMonth),
    });

    const activities: RecentActivity[] = (movements.data || []).map(m => ({
      type: m.type,
      description: `${m.type === 'approvisionnement' ? 'Appro.' : m.type === 'vente' ? 'Vente' : 'Ajust.'} - ${m.products?.nom} (${m.quantite})`,
      date: m.created_at,
    }));

    setRecentActivity(activities);
    setLoading(false);
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-500"></div>
      </div>
    );
  }

  return (
    <div className="space-y-4 sm:space-y-6">
      <div>
        <h2 className="text-xl sm:text-2xl font-bold text-gray-900">Tableau de bord</h2>
        <p className="text-sm sm:text-base text-gray-600">Vue d'ensemble de votre activité</p>
      </div>

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
        <div className="bg-white rounded-lg sm:rounded-xl shadow-sm border border-gray-200 p-3 sm:p-5">
          <div className="flex items-center justify-between mb-2">
            <div className="p-1.5 sm:p-2 bg-blue-50 rounded-lg">
              <TrendingUp className="w-4 h-4 sm:w-6 sm:h-6 text-blue-500" />
            </div>
            <span className="text-xs text-gray-500">Aujourd'hui</span>
          </div>
          <p className="text-base sm:text-2xl font-bold text-gray-900 truncate">{formatCurrency(stats.ventesJour)}</p>
          <p className="text-xs sm:text-sm text-gray-600 mt-1">Ventes du jour</p>
        </div>

        <div className="bg-white rounded-lg sm:rounded-xl shadow-sm border border-gray-200 p-3 sm:p-5">
          <div className="flex items-center justify-between mb-2">
            <div className="p-1.5 sm:p-2 bg-green-50 rounded-lg">
              <TrendingUp className="w-4 h-4 sm:w-6 sm:h-6 text-green-500" />
            </div>
            {stats.variationSemaine !== 0 && Math.abs(stats.variationSemaine) < 1000 && (
              <div className={`flex items-center gap-0.5 text-xs ${stats.variationSemaine >= 0 ? 'text-green-600' : 'text-red-600'}`}>
                {stats.variationSemaine >= 0 ? <ArrowUp className="w-3 h-3" /> : <ArrowDown className="w-3 h-3" />}
                {Math.abs(stats.variationSemaine).toFixed(0)}%
              </div>
            )}
          </div>
          <p className="text-base sm:text-2xl font-bold text-gray-900 truncate">{formatCurrency(stats.ventesSemaine)}</p>
          <p className="text-xs sm:text-sm text-gray-600 mt-1">7 jours</p>
        </div>

        <div className="bg-white rounded-lg sm:rounded-xl shadow-sm border border-gray-200 p-3 sm:p-5">
          <div className="flex items-center justify-between mb-2">
            <div className="p-1.5 sm:p-2 bg-purple-50 rounded-lg">
              <TrendingUp className="w-4 h-4 sm:w-6 sm:h-6 text-purple-500" />
            </div>
            {stats.variationMois !== 0 && Math.abs(stats.variationMois) < 1000 && (
              <div className={`flex items-center gap-0.5 text-xs ${stats.variationMois >= 0 ? 'text-green-600' : 'text-red-600'}`}>
                {stats.variationMois >= 0 ? <ArrowUp className="w-3 h-3" /> : <ArrowDown className="w-3 h-3" />}
                {Math.abs(stats.variationMois).toFixed(0)}%
              </div>
            )}
          </div>
          <p className="text-base sm:text-2xl font-bold text-gray-900 truncate">{formatCurrency(stats.ventesMois)}</p>
          <p className="text-xs sm:text-sm text-gray-600 mt-1">30 jours</p>
        </div>

        <div className="bg-white rounded-lg sm:rounded-xl shadow-sm border border-gray-200 p-3 sm:p-5">
          <div className="flex items-center justify-between mb-2">
            <div className="p-1.5 sm:p-2 bg-orange-50 rounded-lg">
              <AlertCircle className="w-4 h-4 sm:w-6 sm:h-6 text-orange-500" />
            </div>
            {stats.alertesStock > 0 && (
              <span className="bg-red-500 text-white text-xs px-1.5 py-0.5 rounded-full">
                {stats.alertesStock}
              </span>
            )}
          </div>
          <p className="text-base sm:text-2xl font-bold text-gray-900">{stats.alertesStock}</p>
          <p className="text-xs sm:text-sm text-gray-600 mt-1">Alertes stock</p>
        </div>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 sm:gap-4 lg:gap-6">
        <div className="bg-white rounded-lg sm:rounded-xl shadow-sm border border-gray-200 p-4 sm:p-6">
          <div className="flex items-center gap-2 mb-3 sm:mb-4">
            <Package className="w-4 h-4 sm:w-5 sm:h-5 text-blue-500" />
            <h3 className="text-sm sm:text-base font-semibold text-gray-900">Produits</h3>
          </div>
          <p className="text-2xl sm:text-3xl font-bold text-gray-900">{stats.totalProduits}</p>
        </div>

        <div className="bg-white rounded-lg sm:rounded-xl shadow-sm border border-gray-200 p-4 sm:p-6">
          <div className="flex items-center gap-2 mb-3 sm:mb-4">
            <Users className="w-4 h-4 sm:w-5 sm:h-5 text-green-500" />
            <h3 className="text-sm sm:text-base font-semibold text-gray-900">Clients</h3>
          </div>
          <p className="text-2xl sm:text-3xl font-bold text-gray-900">{stats.totalClients}</p>
        </div>

        <div className="bg-white rounded-lg sm:rounded-xl shadow-sm border border-gray-200 p-4 sm:p-6">
          <div className="flex items-center gap-2 mb-3 sm:mb-4">
            <Activity className="w-4 h-4 sm:w-5 sm:h-5 text-purple-500" />
            <h3 className="text-sm sm:text-base font-semibold text-gray-900">Activités</h3>
          </div>
          <p className="text-2xl sm:text-3xl font-bold text-gray-900">{recentActivity.length}</p>
        </div>
      </div>

      {criticalProducts.length > 0 && (
        <div className="bg-white rounded-lg sm:rounded-xl shadow-sm border border-gray-200 p-4 sm:p-6">
          <div className="flex items-center gap-2 mb-4">
            <AlertCircle className="w-4 h-4 sm:w-5 sm:h-5 text-red-500" />
            <h3 className="text-sm sm:text-base font-semibold text-gray-900">Produits en alerte</h3>
          </div>
          <div className="space-y-2 sm:space-y-3">
            {criticalProducts.map((product) => {
              const status = getStockStatus(product);
              return (
                <div key={product.id} className="flex items-center justify-between p-3 bg-gray-50 rounded-lg">
                  <div className="flex-1 min-w-0 mr-2">
                    <p className="text-sm sm:text-base font-medium text-gray-900 truncate">{product.nom}</p>
                    <p className="text-xs sm:text-sm text-gray-600">Stock: {product.stock_actuel}</p>
                  </div>
                  <span className={`px-2 sm:px-3 py-1 rounded-full text-xs font-medium whitespace-nowrap ${
                    status === 'rupture' ? 'bg-red-100 text-red-700' : 'bg-orange-100 text-orange-700'
                  }`}>
                    {status === 'rupture' ? 'Rupture' : 'Critique'}
                  </span>
                </div>
              );
            })}
          </div>
        </div>
      )}

      <div className="bg-white rounded-lg sm:rounded-xl shadow-sm border border-gray-200 p-4 sm:p-6">
        <h3 className="text-sm sm:text-base font-semibold text-gray-900 mb-3 sm:mb-4">Activité récente</h3>
        <div className="space-y-2 sm:space-y-3">
          {recentActivity.map((activity, index) => (
            <div key={index} className="flex items-center justify-between py-2 sm:py-3 border-b border-gray-100 last:border-0">
              <div className="flex-1 min-w-0 mr-2">
                <p className="text-xs sm:text-sm font-medium text-gray-900 truncate">{activity.description}</p>
                <p className="text-xs text-gray-500">{formatDate(activity.date)}</p>
              </div>
              <span className={`px-2 py-1 rounded text-xs font-medium whitespace-nowrap ${
                activity.type === 'approvisionnement' ? 'bg-green-100 text-green-700' :
                activity.type === 'vente' ? 'bg-blue-100 text-blue-700' :
                'bg-gray-100 text-gray-700'
              }`}>
                {activity.type}
              </span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};
