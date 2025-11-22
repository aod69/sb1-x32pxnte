import React, { useState } from 'react';
import { useAuth } from '../contexts/AuthContext';
import { usePermissions } from '../hooks/usePermissions';
import {
  LayoutDashboard,
  Package,
  Warehouse,
  Users,
  ShoppingCart,
  BarChart3,
  Settings,
  LogOut,
  Menu,
  X
} from 'lucide-react';

interface LayoutProps {
  children: React.ReactNode;
  currentPage: string;
  onNavigate: (page: string) => void;
}

export const Layout: React.FC<LayoutProps> = ({ children, currentPage, onNavigate }) => {
  const { profile, signOut } = useAuth();
  const { can } = usePermissions();
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  const menuItems = [
    { id: 'dashboard', label: 'Tableau de bord', icon: LayoutDashboard, show: can.viewDashboard() },
    { id: 'products', label: 'Produits', icon: Package, show: can.viewProducts() },
    { id: 'stock', label: 'Suivi Stock', icon: Warehouse, show: can.viewStock() },
    { id: 'customers', label: 'Clients', icon: Users, show: can.viewCustomers() },
    { id: 'sales', label: 'Ventes', icon: ShoppingCart, show: can.viewSales() },
    { id: 'analytics', label: 'Analyses', icon: BarChart3, show: can.viewAnalytics() },
    { id: 'settings', label: 'Paramètres', icon: Settings, show: can.viewSettings() },
  ];

  const filteredMenuItems = menuItems.filter(item => item.show);

  const handleSignOut = async () => {
    await signOut();
  };

  return (
    <div className="h-screen bg-gray-50 flex flex-col overflow-hidden">
      <nav className="bg-white shadow-sm border-b border-gray-200 flex-shrink-0 z-50">
        <div className="px-3 sm:px-4 lg:px-6">
          <div className="flex justify-between items-center h-14 sm:h-16">
            <div className="flex items-center gap-2 sm:gap-3">
              <button
                onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
                className="md:hidden p-2 -ml-2 rounded-lg hover:bg-gray-100 transition"
              >
                {mobileMenuOpen ? <X className="w-5 h-5" /> : <Menu className="w-5 h-5" />}
              </button>
              <Package className="w-6 h-6 sm:w-8 sm:h-8 text-blue-500" />
              <h1 className="text-base sm:text-xl font-bold text-gray-900 truncate">Gestion Stock Pro</h1>
            </div>

            <div className="flex items-center gap-2 sm:gap-4">
              <div className="hidden lg:block text-right">
                <p className="text-sm font-medium text-gray-900">{profile?.full_name || profile?.email}</p>
                <p className="text-xs text-gray-500 capitalize">{profile?.role === 'super_admin' ? 'Super Admin' : profile?.role === 'admin' ? 'Administrateur' : 'Gestionnaire'}</p>
              </div>
              <button
                onClick={handleSignOut}
                className="flex items-center gap-2 px-3 py-2 text-sm text-gray-700 hover:bg-gray-100 rounded-lg transition"
              >
                <LogOut className="w-4 h-4" />
                <span className="hidden sm:inline">Déconnexion</span>
              </button>
            </div>
          </div>
        </div>
      </nav>

      <div className="flex flex-1 min-h-0">
        {mobileMenuOpen && (
          <div
            className="fixed inset-0 bg-black bg-opacity-50 z-40 md:hidden top-14 sm:top-16"
            onClick={() => setMobileMenuOpen(false)}
          />
        )}

        <aside className={`
          ${mobileMenuOpen ? 'translate-x-0' : '-translate-x-full'}
          md:translate-x-0
          fixed md:relative top-14 sm:top-16 md:top-0 left-0 z-50
          w-64 h-[calc(100vh-3.5rem)] sm:h-[calc(100vh-4rem)] md:h-full
          bg-white border-r border-gray-200
          transition-transform duration-300 ease-in-out
          overflow-y-auto flex-shrink-0
        `}>
          <div className="md:hidden p-4 border-b border-gray-200 bg-gray-50">
            <p className="text-sm font-medium text-gray-900">{profile?.full_name || profile?.email}</p>
            <p className="text-xs text-gray-500 capitalize">{profile?.role === 'super_admin' ? 'Super Admin' : profile?.role === 'admin' ? 'Administrateur' : 'Gestionnaire'}</p>
          </div>
          <nav className="p-3 sm:p-4 space-y-1">
            {filteredMenuItems.map((item) => {
              const Icon = item.icon;
              const isActive = currentPage === item.id;

              return (
                <button
                  key={item.id}
                  onClick={() => {
                    onNavigate(item.id);
                    setMobileMenuOpen(false);
                  }}
                  className={`
                    w-full flex items-center gap-3 px-3 sm:px-4 py-2.5 sm:py-3 rounded-lg transition
                    ${isActive
                      ? 'bg-blue-50 text-blue-600 font-medium shadow-sm'
                      : 'text-gray-700 hover:bg-gray-100'
                    }
                  `}
                >
                  <Icon className="w-5 h-5 flex-shrink-0" />
                  <span className="text-sm sm:text-base">{item.label}</span>
                </button>
              );
            })}
          </nav>
        </aside>

        <main className="flex-1 overflow-y-auto p-3 sm:p-4 md:p-6 lg:p-8 bg-gray-50">
          <div className="max-w-7xl mx-auto">
            {children}
          </div>
        </main>
      </div>
    </div>
  );
};
