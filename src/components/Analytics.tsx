import React, { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import { usePermissions } from '../hooks/usePermissions';
import { TrendingUp, Users, Package, AlertTriangle, Calendar, Lock } from 'lucide-react';
import { formatCurrency } from '../types';

export const Analytics: React.FC = () => {
  const { can } = usePermissions();
  const [topCustomers, setTopCustomers] = useState<any[]>([]);
  const [topProducts, setTopProducts] = useState<any[]>([]);
  const [debtors, setDebtors] = useState<any[]>([]);
  const [monthlySales, setMonthlySales] = useState<any[]>([]);
  const [customPeriodStart, setCustomPeriodStart] = useState('');
  const [customPeriodEnd, setCustomPeriodEnd] = useState('');
  const [customPeriodTotal, setCustomPeriodTotal] = useState(0);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (can.viewAnalytics()) {
      loadAnalytics();
    } else {
      setLoading(false);
    }
  }, []);

  const loadAnalytics = async () => {
    setLoading(true);

    const [salesRes, customersRes, saleItemsRes] = await Promise.all([
      supabase.from('sales').select('*, customers(nom, solde_du)'),
      supabase.from('customers').select('*').gt('solde_du', 0).order('solde_du', { ascending: false }),
      supabase.from('sale_items').select('*, products(nom)'),
    ]);

    if (salesRes.data) {
      calculateMonthlySales(salesRes.data);
    }

    if (customersRes.data) {
      setDebtors(customersRes.data);
    }

    if (salesRes.data) {
      const customerStats = salesRes.data.reduce((acc: any, sale) => {
        if (sale.customer_id && sale.customers) {
          if (!acc[sale.customer_id]) {
            acc[sale.customer_id] = {
              nom: sale.customers.nom,
              total: 0,
              count: 0,
            };
          }
          acc[sale.customer_id].total += sale.total;
          acc[sale.customer_id].count += 1;
        }
        return acc;
      }, {});

      const topCust = Object.values(customerStats)
        .sort((a: any, b: any) => b.total - a.total)
        .slice(0, 10);

      setTopCustomers(topCust);
    }

    if (saleItemsRes.data) {
      const productStats = saleItemsRes.data.reduce((acc: any, item) => {
        if (item.product_id && item.products) {
          if (!acc[item.product_id]) {
            acc[item.product_id] = {
              nom: item.products.nom,
              quantite: 0,
              total: 0,
            };
          }
          acc[item.product_id].quantite += item.quantite;
          acc[item.product_id].total += item.quantite * item.prix_unitaire;
        }
        return acc;
      }, {});

      const topProd = Object.values(productStats)
        .sort((a: any, b: any) => b.quantite - a.quantite)
        .slice(0, 10);

      setTopProducts(topProd);
    }

    setLoading(false);
  };

  const calculateMonthlySales = (sales: any[]) => {
    const monthNames = ['Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'];
    const currentYear = new Date().getFullYear();

    const monthlyData = monthNames.map((name, index) => {
      const monthSales = sales.filter(sale => {
        const saleDate = new Date(sale.created_at);
        return saleDate.getFullYear() === currentYear && saleDate.getMonth() === index;
      });

      const total = monthSales.reduce((sum, sale) => sum + sale.total, 0);
      const count = monthSales.length;

      return { month: name, total, count, monthIndex: index };
    });

    setMonthlySales(monthlyData);
  };

  const calculateCustomPeriod = async () => {
    if (!customPeriodStart || !customPeriodEnd) {
      alert('Veuillez sélectionner une date de début et de fin');
      return;
    }

    const startDate = new Date(customPeriodStart);
    const endDate = new Date(customPeriodEnd);
    endDate.setHours(23, 59, 59, 999);

    if (startDate > endDate) {
      alert('La date de début doit être antérieure à la date de fin');
      return;
    }

    const { data, error } = await supabase
      .from('sales')
      .select('total')
      .gte('created_at', startDate.toISOString())
      .lte('created_at', endDate.toISOString());

    if (error) {
      console.error('Erreur lors du calcul:', error);
      return;
    }

    const total = data?.reduce((sum, sale) => sum + sale.total, 0) || 0;
    setCustomPeriodTotal(total);
  };

  if (!can.viewAnalytics()) {
    return (
      <div className="text-center py-12">
        <Lock className="w-16 h-16 text-gray-400 mx-auto mb-4" />
        <h3 className="text-lg font-medium text-gray-900 mb-2">Accès restreint</h3>
        <p className="text-gray-600">Les analyses sont réservées aux administrateurs uniquement.</p>
      </div>
    );
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-500"></div>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-2xl font-bold text-gray-900">Analyses & Statistiques</h2>
        <p className="text-gray-600">Analysez les performances de votre entreprise</p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
          <div className="flex items-center gap-2 mb-4">
            <TrendingUp className="w-5 h-5 text-blue-500" />
            <h3 className="font-semibold text-gray-900">Top 10 Clients (CA)</h3>
          </div>

          {topCustomers.length === 0 ? (
            <p className="text-gray-500 text-center py-8">Aucune donnée disponible</p>
          ) : (
            <div className="space-y-3">
              {topCustomers.map((customer: any, index: number) => (
                <div key={index} className="flex items-center justify-between gap-2 p-3 bg-gray-50 rounded-lg">
                  <div className="flex items-center gap-2 min-w-0 flex-1">
                    <div className="w-8 h-8 flex-shrink-0 bg-blue-100 rounded-full flex items-center justify-center">
                      <span className="text-sm font-bold text-blue-600">{index + 1}</span>
                    </div>
                    <div className="min-w-0 flex-1">
                      <p className="font-medium text-gray-900 truncate text-sm">{customer.nom}</p>
                      <p className="text-xs text-gray-500">{customer.count} vente(s)</p>
                    </div>
                  </div>
                  <span className="font-bold text-blue-600 text-sm flex-shrink-0 text-right">{formatCurrency(customer.total)}</span>
                </div>
              ))}
            </div>
          )}
        </div>

        <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
          <div className="flex items-center gap-2 mb-4">
            <Package className="w-5 h-5 text-green-500" />
            <h3 className="font-semibold text-gray-900">Top 10 Produits (Quantité)</h3>
          </div>

          {topProducts.length === 0 ? (
            <p className="text-gray-500 text-center py-8">Aucune donnée disponible</p>
          ) : (
            <div className="space-y-3">
              {topProducts.map((product: any, index: number) => (
                <div key={index} className="flex items-center justify-between gap-2 p-3 bg-gray-50 rounded-lg">
                  <div className="flex items-center gap-2 min-w-0 flex-1">
                    <div className="w-8 h-8 flex-shrink-0 bg-green-100 rounded-full flex items-center justify-center">
                      <span className="text-sm font-bold text-green-600">{index + 1}</span>
                    </div>
                    <div className="min-w-0 flex-1">
                      <p className="font-medium text-gray-900 truncate text-sm">{product.nom}</p>
                      <p className="text-xs text-gray-500">{formatCurrency(product.total)}</p>
                    </div>
                  </div>
                  <span className="font-bold text-green-600 text-sm flex-shrink-0 text-right whitespace-nowrap">{product.quantite} unités</span>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
        <div className="flex items-center gap-2 mb-4">
          <Calendar className="w-5 h-5 text-blue-500" />
          <h3 className="font-semibold text-gray-900">Ventes mensuelles {new Date().getFullYear()}</h3>
        </div>

        {monthlySales.length === 0 ? (
          <p className="text-gray-500 text-center py-8">Aucune donnée disponible</p>
        ) : (
          <div className="overflow-x-auto -mx-6 px-6">
            <table className="w-full min-w-[500px]">
              <thead className="bg-gray-50 border-b border-gray-200">
                <tr>
                  <th className="px-3 sm:px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Mois</th>
                  <th className="px-3 sm:px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase">Nb ventes</th>
                  <th className="px-3 sm:px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase">Montant total</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200">
                {monthlySales.map((month) => (
                  <tr key={month.month} className="hover:bg-gray-50">
                    <td className="px-3 sm:px-6 py-3">
                      <p className="font-medium text-gray-900 text-sm">{month.month}</p>
                    </td>
                    <td className="px-3 sm:px-6 py-3 text-right text-sm text-gray-600">
                      {month.count}
                    </td>
                    <td className="px-3 sm:px-6 py-3 text-right">
                      <span className={`font-bold text-sm ${month.total > 0 ? 'text-green-600' : 'text-gray-400'}`}>
                        {formatCurrency(month.total)}
                      </span>
                    </td>
                  </tr>
                ))}
                <tr className="bg-blue-50 font-bold">
                  <td className="px-3 sm:px-6 py-3 text-gray-900 text-sm">TOTAL ANNUEL</td>
                  <td className="px-3 sm:px-6 py-3 text-right text-blue-600 text-sm">
                    {monthlySales.reduce((sum, m) => sum + m.count, 0)}
                  </td>
                  <td className="px-3 sm:px-6 py-3 text-right text-blue-600 text-sm">
                    {formatCurrency(monthlySales.reduce((sum, m) => sum + m.total, 0))}
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        )}
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
        <div className="flex items-center gap-2 mb-4">
          <Calendar className="w-5 h-5 text-green-500" />
          <h3 className="font-semibold text-gray-900">Ventes par période personnalisée</h3>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-6">
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">Date de début</label>
            <input
              type="date"
              value={customPeriodStart}
              onChange={(e) => setCustomPeriodStart(e.target.value)}
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">Date de fin</label>
            <input
              type="date"
              value={customPeriodEnd}
              onChange={(e) => setCustomPeriodEnd(e.target.value)}
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
            />
          </div>

          <div className="flex items-end">
            <button
              onClick={calculateCustomPeriod}
              className="w-full px-6 py-2 bg-green-500 text-white rounded-lg hover:bg-green-600 transition font-medium"
            >
              Calculer
            </button>
          </div>
        </div>

        {customPeriodTotal > 0 && (
          <div className="bg-green-50 border border-green-200 rounded-lg p-4 sm:p-6 text-center">
            <p className="text-xs sm:text-sm text-gray-600 mb-2">
              Ventes du {new Date(customPeriodStart).toLocaleDateString('fr-FR')} au {new Date(customPeriodEnd).toLocaleDateString('fr-FR')}
            </p>
            <p className="text-2xl sm:text-3xl font-bold text-green-600 break-words">{formatCurrency(customPeriodTotal)}</p>
          </div>
        )}
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
        <div className="flex items-center gap-2 mb-4">
          <AlertTriangle className="w-5 h-5 text-red-500" />
          <h3 className="font-semibold text-gray-900">Clients débiteurs</h3>
        </div>

        {debtors.length === 0 ? (
          <div className="text-center py-8">
            <p className="text-gray-500">Aucun client débiteur</p>
            <p className="text-sm text-gray-400 mt-1">Tous les clients sont à jour</p>
          </div>
        ) : (
          <div className="overflow-x-auto -mx-6 px-6">
            <table className="w-full min-w-[600px]">
              <thead className="bg-gray-50 border-b border-gray-200">
                <tr>
                  <th className="px-3 sm:px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Client</th>
                  <th className="px-3 sm:px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Contact</th>
                  <th className="px-3 sm:px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase">Solde dû</th>
                  <th className="px-3 sm:px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Priorité</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200">
                {debtors.map((debtor) => {
                  const priority = debtor.solde_du > 1000000 ? 'Élevée' : debtor.solde_du > 500000 ? 'Moyenne' : 'Faible';
                  const priorityColor = debtor.solde_du > 1000000 ? 'text-red-600 bg-red-50' : debtor.solde_du > 500000 ? 'text-orange-600 bg-orange-50' : 'text-yellow-600 bg-yellow-50';

                  return (
                    <tr key={debtor.id} className="hover:bg-gray-50">
                      <td className="px-3 sm:px-6 py-3">
                        <p className="font-medium text-gray-900 text-sm">{debtor.nom}</p>
                      </td>
                      <td className="px-3 sm:px-6 py-3 text-sm text-gray-600">
                        {debtor.telephone || debtor.email || '-'}
                      </td>
                      <td className="px-3 sm:px-6 py-3 text-right">
                        <span className="font-bold text-red-600 text-sm">{formatCurrency(debtor.solde_du)}</span>
                      </td>
                      <td className="px-3 sm:px-6 py-3">
                        <span className={`px-2 sm:px-3 py-1 rounded-full text-xs font-medium ${priorityColor}`}>
                          {priority}
                        </span>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
};
