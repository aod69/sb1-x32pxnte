import React, { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import { useAuth } from '../contexts/AuthContext';
import { Save, Building2, Users as UsersIcon, Bell } from 'lucide-react';
import { Company } from '../types';
import { UserManagement } from './UserManagement';

export const Settings: React.FC = () => {
  const { profile } = useAuth();
  const [activeTab, setActiveTab] = useState<'company' | 'users' | 'alerts'>('company');
  const [settings, setSettings] = useState<Company | null>(null);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);

  const [formData, setFormData] = useState({
    nom_entreprise: '',
    adresse: '',
    telephone: '',
    email: '',
    siret: '',
    alerte_stock_active: true,
    alerte_son: false,
    bloquer_vente_stock_zero: true,
  });

  useEffect(() => {
    if (profile?.company_id) {
      loadSettings();
    }
  }, [profile?.company_id]);

  const loadSettings = async () => {
    if (!profile?.company_id) return;

    setLoading(true);
    const { data } = await supabase
      .from('companies')
      .select('*')
      .eq('id', profile.company_id)
      .single();

    if (data) {
      setSettings(data);
      setFormData({
        nom_entreprise: data.nom_entreprise,
        adresse: data.adresse || '',
        telephone: data.telephone || '',
        email: data.email || '',
        siret: data.siret || '',
        alerte_stock_active: data.settings?.alerte_stock_active ?? true,
        alerte_son: data.settings?.alerte_son ?? false,
        bloquer_vente_stock_zero: data.settings?.bloquer_vente_stock_zero ?? true,
      });
    }
    setLoading(false);
  };


  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!settings) return;

    setSaving(true);

    await supabase
      .from('companies')
      .update({
        nom_entreprise: formData.nom_entreprise,
        adresse: formData.adresse,
        telephone: formData.telephone,
        email: formData.email,
        siret: formData.siret,
        settings: {
          alerte_stock_active: formData.alerte_stock_active,
          alerte_son: formData.alerte_son,
          bloquer_vente_stock_zero: formData.bloquer_vente_stock_zero,
          prochain_numero_facture: settings.settings?.prochain_numero_facture || 1,
        },
        updated_at: new Date().toISOString(),
      })
      .eq('id', settings.id);

    setSaving(false);
    loadSettings();
  };


  const isAdmin = profile?.role === 'admin' || profile?.role === 'super_admin';

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-500"></div>
      </div>
    );
  }

  const tabs = [
    { id: 'company' as const, label: 'Entreprise', icon: Building2 },
    { id: 'users' as const, label: 'Utilisateurs', icon: UsersIcon },
    { id: 'alerts' as const, label: 'Alertes', icon: Bell },
  ];

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-2xl font-bold text-gray-900">Paramètres</h2>
        <p className="text-gray-600">Configurez votre application</p>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
        <div className="border-b border-gray-200">
          <nav className="flex -mb-px">
            {tabs.map((tab) => {
              const Icon = tab.icon;
              return (
                <button
                  key={tab.id}
                  onClick={() => setActiveTab(tab.id)}
                  className={`flex-1 flex items-center justify-center gap-2 px-6 py-4 text-sm font-medium transition border-b-2 ${
                    activeTab === tab.id
                      ? 'border-blue-500 text-blue-600'
                      : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                  }`}
                >
                  <Icon className="w-5 h-5" />
                  <span className="hidden sm:inline">{tab.label}</span>
                </button>
              );
            })}
          </nav>
        </div>

        <div className="p-6">
          {activeTab === 'company' && (
            <div>
              <div className="flex items-center gap-2 mb-6">
                <Building2 className="w-5 h-5 text-blue-500" />
                <h3 className="font-semibold text-gray-900">Informations de l'entreprise</h3>
              </div>

        <form onSubmit={handleSave} className="space-y-4">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">Nom de l'entreprise *</label>
              <input
                type="text"
                value={formData.nom_entreprise}
                onChange={(e) => setFormData({ ...formData, nom_entreprise: e.target.value })}
                required
                disabled={!isAdmin}
                className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent disabled:bg-gray-100"
              />
            </div>

            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">SIRET</label>
              <input
                type="text"
                value={formData.siret}
                onChange={(e) => setFormData({ ...formData, siret: e.target.value })}
                disabled={!isAdmin}
                className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent disabled:bg-gray-100"
              />
            </div>

            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">Téléphone</label>
              <input
                type="tel"
                value={formData.telephone}
                onChange={(e) => setFormData({ ...formData, telephone: e.target.value })}
                disabled={!isAdmin}
                className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent disabled:bg-gray-100"
              />
            </div>

            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">Email</label>
              <input
                type="email"
                value={formData.email}
                onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                disabled={!isAdmin}
                className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent disabled:bg-gray-100"
              />
            </div>

            <div className="md:col-span-2">
              <label className="block text-sm font-medium text-gray-700 mb-2">Adresse</label>
              <textarea
                value={formData.adresse}
                onChange={(e) => setFormData({ ...formData, adresse: e.target.value })}
                rows={2}
                disabled={!isAdmin}
                className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent disabled:bg-gray-100"
              />
            </div>
          </div>

              {isAdmin && (
                <div className="flex justify-end pt-4">
                  <button
                    type="submit"
                    disabled={saving}
                    className="flex items-center gap-2 bg-blue-500 hover:bg-blue-600 text-white px-6 py-2 rounded-lg transition disabled:opacity-50"
                  >
                    <Save className="w-5 h-5" />
                    {saving ? 'Enregistrement...' : 'Enregistrer'}
                  </button>
                </div>
              )}
            </form>
            </div>
          )}

          {activeTab === 'users' && (
            <UserManagement />
          )}

          {activeTab === 'alerts' && (
            <div>
              <div className="flex items-center gap-2 mb-6">
                <Bell className="w-5 h-5 text-orange-500" />
                <h3 className="font-semibold text-gray-900">Paramètres des alertes</h3>
              </div>

              <form onSubmit={handleSave} className="space-y-4">
                <div className="space-y-3">
                  <label className="flex items-center gap-3">
                    <input
                      type="checkbox"
                      checked={formData.alerte_stock_active}
                      onChange={(e) => setFormData({ ...formData, alerte_stock_active: e.target.checked })}
                      disabled={!isAdmin}
                      className="w-5 h-5 text-blue-500 border-gray-300 rounded focus:ring-blue-500"
                    />
                    <span className="text-sm text-gray-700">Activer les alertes de stock</span>
                  </label>

                  <label className="flex items-center gap-3">
                    <input
                      type="checkbox"
                      checked={formData.alerte_son}
                      onChange={(e) => setFormData({ ...formData, alerte_son: e.target.checked })}
                      disabled={!isAdmin}
                      className="w-5 h-5 text-blue-500 border-gray-300 rounded focus:ring-blue-500"
                    />
                    <span className="text-sm text-gray-700">Activer les alertes sonores</span>
                  </label>

                  <label className="flex items-center gap-3">
                    <input
                      type="checkbox"
                      checked={formData.bloquer_vente_stock_zero}
                      onChange={(e) => setFormData({ ...formData, bloquer_vente_stock_zero: e.target.checked })}
                      disabled={!isAdmin}
                      className="w-5 h-5 text-blue-500 border-gray-300 rounded focus:ring-blue-500"
                    />
                    <span className="text-sm text-gray-700">Bloquer les ventes si stock insuffisant</span>
                  </label>
                </div>

                {isAdmin && (
                  <div className="flex justify-end pt-4">
                    <button
                      type="submit"
                      disabled={saving}
                      className="flex items-center gap-2 bg-blue-500 hover:bg-blue-600 text-white px-6 py-2 rounded-lg transition disabled:opacity-50"
                    >
                      <Save className="w-5 h-5" />
                      {saving ? 'Enregistrement...' : 'Enregistrer'}
                    </button>
                  </div>
                )}
              </form>
            </div>
          )}
        </div>
      </div>

    </div>
  );
};
