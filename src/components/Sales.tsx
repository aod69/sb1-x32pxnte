import React, { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import { useAuth } from '../contexts/AuthContext';
import { usePermissions } from '../hooks/usePermissions';
import {
  Plus,
  Search,
  Eye,
  Download,
  DollarSign,
  ShoppingCart,
  Trash2,
  AlertCircle,
  Calendar,
  X
} from 'lucide-react';
import { Sale, SaleItem, Customer, Product, Payment, formatCurrency, formatDate } from '../types';
import jsPDF from 'jspdf';
import autoTable from 'jspdf-autotable';

export const Sales: React.FC = () => {
  const { profile } = useAuth();
  const { can, getMaxSaleAmount, isSuperAdmin } = usePermissions();
  const [sales, setSales] = useState<Sale[]>([]);
  const [customers, setCustomers] = useState<Customer[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [showNewSale, setShowNewSale] = useState(false);
  const [showPaymentModal, setShowPaymentModal] = useState(false);
  const [selectedSale, setSelectedSale] = useState<Sale | null>(null);
  const [saleItems, setSaleItems] = useState<SaleItem[]>([]);
  const [payments, setPayments] = useState<Payment[]>([]);
  const [dateFilter, setDateFilter] = useState({ start: '', end: '' });
  const [showDateFilter, setShowDateFilter] = useState(false);

  const [newSale, setNewSale] = useState({
    customer_id: '',
    items: [] as Array<{ product_id: string; quantite: number; prix_unitaire: number }>,
  });

  const [paymentData, setPaymentData] = useState({
    montant: '',
    methode: 'especes' as Payment['methode'],
  });

  const [newSalePayment, setNewSalePayment] = useState({
    montant: '',
    methode: 'especes' as Payment['methode'],
    montant_om: '',
    montant_especes: '',
  });

  useEffect(() => {
    loadData();
  }, []);

  const loadData = async () => {
    setLoading(true);
    const [salesRes, customersRes, productsRes] = await Promise.all([
      supabase.from('sales').select('*, customers(nom)').order('created_at', { ascending: false }),
      supabase.from('customers').select('*').order('nom'),
      supabase.from('products').select('*').order('nom'),
    ]);

    if (salesRes.error) {
      console.error('Erreur chargement ventes:', salesRes.error);
    }

    if (salesRes.data) {
      const salesWithProfiles = await Promise.all(
        salesRes.data.map(async (sale) => {
          if (sale.created_by) {
            const { data: profile } = await supabase
              .from('profiles')
              .select('full_name')
              .eq('id', sale.created_by)
              .maybeSingle();
            return { ...sale, profiles: profile };
          }
          return sale;
        })
      );
      setSales(salesWithProfiles);
    }

    if (customersRes.data) setCustomers(customersRes.data);
    if (productsRes.data) setProducts(productsRes.data);
    setLoading(false);
  };

  const loadSaleDetails = async (saleId: string) => {
    const [itemsRes, paymentsRes] = await Promise.all([
      supabase.from('sale_items').select('*, products(nom)').eq('sale_id', saleId),
      supabase.from('payments').select('*').eq('sale_id', saleId).order('created_at'),
    ]);

    if (itemsRes.data) setSaleItems(itemsRes.data);

    if (paymentsRes.data) {
      const paymentsWithProfiles = await Promise.all(
        paymentsRes.data.map(async (payment) => {
          if (payment.user_id) {
            const { data: profile } = await supabase
              .from('profiles')
              .select('full_name')
              .eq('id', payment.user_id)
              .maybeSingle();
            return { ...payment, profiles: profile };
          }
          return payment;
        })
      );
      setPayments(paymentsWithProfiles);
    }
  };

  const getNextInvoiceNumber = async (): Promise<string> => {
    const { data, error } = await supabase.rpc('get_next_invoice_number');
    if (error) {
      console.error('Erreur génération numéro:', error);
      throw error;
    }
    return data as string;
  };

  const addItemToSale = () => {
    setNewSale({
      ...newSale,
      items: [...newSale.items, { product_id: '', quantite: 1, prix_unitaire: 0 }],
    });
  };

  const removeItemFromSale = (index: number) => {
    setNewSale({
      ...newSale,
      items: newSale.items.filter((_, i) => i !== index),
    });
  };

  const updateSaleItem = (index: number, field: string, value: any) => {
    const newItems = [...newSale.items];
    newItems[index] = { ...newItems[index], [field]: value };

    if (field === 'product_id' && value) {
      const product = products.find(p => p.id === value);
      if (product) {
        newItems[index].prix_unitaire = product.prix_vente;
      }
    }

    setNewSale({ ...newSale, items: newItems });
  };

  const calculateTotal = () => {
    return newSale.items.reduce((sum, item) => sum + (item.quantite * item.prix_unitaire), 0);
  };

  const handleCreateSale = async (e: React.FormEvent) => {
    e.preventDefault();

    if (newSale.items.length === 0) {
      alert('Veuillez ajouter au moins un produit');
      return;
    }

    for (const item of newSale.items) {
      const product = products.find(p => p.id === item.product_id);
      if (!product || product.stock_actuel < item.quantite) {
        alert(`Stock insuffisant pour ${product?.nom}`);
        return;
      }
    }

    const total = calculateTotal();
    let numeroFacture: string;

    try {
      numeroFacture = await getNextInvoiceNumber();
    } catch (error) {
      console.error('Erreur génération numéro facture:', error);
      alert('Erreur lors de la génération du numéro de facture. Veuillez réessayer.');
      return;
    }

    if (maxSaleAmount !== null && total > maxSaleAmount) {
      alert(`Montant maximum autorisé : ${formatCurrency(maxSaleAmount)}. Contactez un administrateur pour cette vente.`);
      return;
    }

    let montantPaye = 0;
    if (newSalePayment.methode === 'especes_orange_money') {
      montantPaye = parseFloat(newSalePayment.montant_especes || '0') + parseFloat(newSalePayment.montant_om || '0');
    } else if (newSalePayment.montant) {
      montantPaye = parseFloat(newSalePayment.montant);
    }

    if (montantPaye === 0 || !montantPaye) {
      alert('Veuillez saisir un montant payé');
      return;
    }

    if (montantPaye > total) {
      alert('Le montant payé ne peut pas dépasser le total');
      return;
    }

    const statut = montantPaye === 0 ? 'impayee' : montantPaye >= total ? 'payee' : 'partielle';

    const { data: sale, error: saleError } = await supabase
      .from('sales')
      .insert({
        numero_facture: numeroFacture,
        customer_id: newSale.customer_id || null,
        total,
        montant_paye: montantPaye,
        statut,
        company_id: profile?.company_id,
        user_id: profile?.id,
        created_by: profile?.id,
      })
      .select()
      .single();

    if (saleError || !sale) {
      console.error('Erreur création vente:', saleError);
      alert(`Erreur lors de la création de la vente: ${saleError?.message || 'Erreur inconnue'}`);
      return;
    }

    for (const item of newSale.items) {
      await supabase.from('sale_items').insert({
        sale_id: sale.id,
        product_id: item.product_id,
        quantite: item.quantite,
        prix_unitaire: item.prix_unitaire,
        company_id: profile?.company_id,
      });

      const product = products.find(p => p.id === item.product_id);
      if (product) {
        const newStock = product.stock_actuel - item.quantite;
        await supabase.from('products').update({ stock_actuel: newStock }).eq('id', item.product_id);

        await supabase.from('stock_movements').insert({
          product_id: item.product_id,
          type: 'vente',
          quantite: item.quantite,
          stock_avant: product.stock_actuel,
          stock_apres: newStock,
          commentaire: `Vente ${numeroFacture}`,
          company_id: profile?.company_id,
          user_id: profile?.id,
        });
      }
    }

    if (montantPaye > 0) {
      if (newSalePayment.methode === 'especes_orange_money') {
        if (parseFloat(newSalePayment.montant_especes || '0') > 0) {
          await supabase.from('payments').insert({
            sale_id: sale.id,
            montant: parseFloat(newSalePayment.montant_especes),
            methode: 'especes',
            company_id: profile?.company_id,
            user_id: profile?.id,
          });
        }
        if (parseFloat(newSalePayment.montant_om || '0') > 0) {
          await supabase.from('payments').insert({
            sale_id: sale.id,
            montant: parseFloat(newSalePayment.montant_om),
            methode: 'orange_money',
            company_id: profile?.company_id,
            user_id: profile?.id,
          });
        }
      } else {
        await supabase.from('payments').insert({
          sale_id: sale.id,
          montant: montantPaye,
          methode: newSalePayment.methode,
          company_id: profile?.company_id,
          user_id: profile?.id,
        });
      }

      if (newSale.customer_id && montantPaye < total) {
        const { data: customer } = await supabase
          .from('customers')
          .select('solde_du')
          .eq('id', newSale.customer_id)
          .single();

        if (customer) {
          await supabase
            .from('customers')
            .update({ solde_du: customer.solde_du + (total - montantPaye) })
            .eq('id', newSale.customer_id);
        }
      }
    } else if (newSale.customer_id) {
      const { data: customer } = await supabase
        .from('customers')
        .select('solde_du')
        .eq('id', newSale.customer_id)
        .single();

      if (customer) {
        await supabase
          .from('customers')
          .update({ solde_du: customer.solde_du + total })
          .eq('id', newSale.customer_id);
      }
    }

    setNewSale({ customer_id: '', items: [] });
    setNewSalePayment({ montant: '', methode: 'especes', montant_om: '', montant_especes: '' });
    setShowNewSale(false);
    loadData();
  };

  const handleAddPayment = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedSale) return;

    const montant = parseFloat(paymentData.montant);
    const restant = selectedSale.total - selectedSale.montant_paye;

    if (montant <= 0 || montant > restant) {
      alert('Montant invalide');
      return;
    }

    await supabase.from('payments').insert({
      sale_id: selectedSale.id,
      montant,
      methode: paymentData.methode,
      company_id: profile?.company_id,
      user_id: profile?.id,
    });

    const nouveauMontantPaye = selectedSale.montant_paye + montant;
    const nouveauStatut = nouveauMontantPaye >= selectedSale.total ? 'payee' : 'partielle';

    await supabase
      .from('sales')
      .update({ montant_paye: nouveauMontantPaye, statut: nouveauStatut })
      .eq('id', selectedSale.id);

    if (selectedSale.customer_id) {
      const { data: customer } = await supabase
        .from('customers')
        .select('solde_du')
        .eq('id', selectedSale.customer_id)
        .single();

      if (customer) {
        const nouveauSolde = Math.max(0, customer.solde_du - montant);
        await supabase
          .from('customers')
          .update({ solde_du: nouveauSolde })
          .eq('id', selectedSale.customer_id);
      }
    }

    setPaymentData({ montant: '', methode: 'especes' });
    setShowPaymentModal(false);
    loadData();
  };

  const formatCurrencyPDF = (amount: number): string => {
    return new Intl.NumberFormat('fr-FR', {
      style: 'decimal',
      minimumFractionDigits: 0,
      maximumFractionDigits: 0,
      useGrouping: true,
    }).format(amount).replace(/\s/g, ' ') + ' GNF';
  };

  const generatePDF = async (sale: Sale) => {
    const [itemsRes, companyRes] = await Promise.all([
      supabase.from('sale_items').select('*, products(nom)').eq('sale_id', sale.id),
      supabase.from('companies').select('*').eq('id', sale.company_id).single(),
    ]);

    const items = itemsRes.data || [];
    const company = companyRes.data;
    const settings = company;

    const doc = new jsPDF();
    const pageWidth = doc.internal.pageSize.getWidth();
    const pageHeight = doc.internal.pageSize.getHeight();
    const margin = 15;

    doc.setDrawColor(59, 130, 246);
    doc.setLineWidth(0.5);
    doc.line(margin, 10, pageWidth - margin, 10);

    doc.setFontSize(24);
    doc.setFont('helvetica', 'bold');
    doc.text(company?.nom_entreprise || 'GESTION STOCK PRO', margin, 22);

    doc.setFontSize(9);
    doc.setFont('helvetica', 'normal');
    if (company?.adresse) doc.text(company.adresse, margin, 28);
    if (company?.telephone) doc.text(`Tél: ${company.telephone}`, margin, 33);

    doc.setFontSize(18);
    doc.setFont('helvetica', 'bold');
    doc.setTextColor(59, 130, 246);
    doc.text(`FACTURE ${sale.numero_facture}`, pageWidth - margin, 22, { align: 'right' });

    doc.setFontSize(9);
    doc.setFont('helvetica', 'normal');
    doc.setTextColor(80, 80, 80);
    doc.text(`Date: ${formatDate(sale.created_at)}`, pageWidth - margin, 28, { align: 'right' });

    doc.setDrawColor(200, 200, 200);
    doc.setLineWidth(0.3);
    doc.line(margin, 38, pageWidth - margin, 38);

    doc.setFontSize(10);
    doc.setFont('helvetica', 'bold');
    doc.setTextColor(0, 0, 0);
    doc.text('FACTURÉ À:', margin, 48);

    doc.setFont('helvetica', 'normal');
    doc.setFontSize(10);
    if (sale.customers) {
      doc.text(sale.customers.nom, margin, 55);
    }

    const tableData = items.map(item => [
      item.products?.nom || '',
      { content: item.quantite.toString(), styles: { halign: 'center' } },
      { content: formatCurrencyPDF(item.prix_unitaire), styles: { halign: 'right' } },
      { content: formatCurrencyPDF(item.quantite * item.prix_unitaire), styles: { halign: 'right' } },
    ]);

    autoTable(doc, {
      startY: 68,
      head: [['Produit', 'Qté', 'Prix unitaire', 'Total']],
      body: tableData,
      theme: 'striped',
      headStyles: {
        fillColor: [59, 130, 246],
        textColor: [255, 255, 255],
        fontSize: 10,
        fontStyle: 'bold',
        halign: 'left',
      },
      columnStyles: {
        0: { cellWidth: 80 },
        1: { cellWidth: 25, halign: 'center' },
        2: { cellWidth: 40, halign: 'right' },
        3: { cellWidth: 40, halign: 'right' },
      },
      styles: {
        fontSize: 9,
        cellPadding: 4,
      },
      alternateRowStyles: {
        fillColor: [245, 247, 250],
      },
      margin: { left: margin, right: margin },
    });

    const finalY = (doc as any).lastAutoTable.finalY || 68;

    doc.setDrawColor(200, 200, 200);
    doc.setLineWidth(0.3);
    doc.line(pageWidth - 95, finalY + 8, pageWidth - margin, finalY + 8);

    doc.setFontSize(11);
    doc.setFont('helvetica', 'bold');
    doc.setTextColor(0, 0, 0);
    doc.text('Total:', pageWidth - 95, finalY + 18);
    doc.text(formatCurrencyPDF(sale.total), pageWidth - margin, finalY + 18, { align: 'right' });

    doc.setFont('helvetica', 'normal');
    doc.setFontSize(10);
    doc.setTextColor(60, 60, 60);
    doc.text('Payé:', pageWidth - 95, finalY + 26);
    doc.text(formatCurrencyPDF(sale.montant_paye), pageWidth - margin, finalY + 26, { align: 'right' });

    doc.setFont('helvetica', 'bold');
    doc.setFontSize(11);
    const reste = sale.total - sale.montant_paye;
    if (reste > 0) {
      doc.setTextColor(220, 38, 38);
    } else {
      doc.setTextColor(22, 163, 74);
    }
    doc.text('Reste:', pageWidth - 95, finalY + 34);
    doc.text(formatCurrencyPDF(reste), pageWidth - margin, finalY + 34, { align: 'right' });

    if (sale.statut !== 'payee') {
      doc.setDrawColor(220, 38, 38);
      doc.setLineWidth(0.5);
      doc.line(pageWidth - 95, finalY + 36, pageWidth - margin, finalY + 36);
    }

    const statutText = sale.statut === 'payee' ? 'PAYÉE' : sale.statut === 'partielle' ? 'PAIEMENT PARTIEL' : 'IMPAYÉE';
    const statutColor = sale.statut === 'payee' ? [22, 163, 74] : sale.statut === 'partielle' ? [245, 158, 11] : [220, 38, 38];

    doc.setFontSize(12);
    doc.setFont('helvetica', 'bold');
    doc.setTextColor(statutColor[0], statutColor[1], statutColor[2]);
    doc.text(statutText, pageWidth - margin, finalY + 48, { align: 'right' });

    if (finalY + 60 < pageHeight - 30) {
      doc.setFontSize(9);
      doc.setFont('helvetica', 'italic');
      doc.setTextColor(120, 120, 120);
      const footerText = 'Merci pour votre confiance';
      doc.text(footerText, pageWidth / 2, pageHeight - 25, { align: 'center' });

      doc.setDrawColor(200, 200, 200);
      doc.setLineWidth(0.3);
      doc.line(margin, pageHeight - 20, pageWidth - margin, pageHeight - 20);

      doc.setFontSize(8);
      doc.setFont('helvetica', 'normal');
      doc.setTextColor(100, 100, 100);

      if (settings?.nom_entreprise) {
        doc.text(settings.nom_entreprise, pageWidth / 2, pageHeight - 14, { align: 'center' });
      }

      const contactInfo = [];
      if (settings?.adresse) contactInfo.push(settings.adresse);
      if (settings?.telephone) contactInfo.push(`Tél: ${settings.telephone}`);
      if (settings?.email) contactInfo.push(settings.email);

      if (contactInfo.length > 0) {
        doc.text(contactInfo.join(' | '), pageWidth / 2, pageHeight - 9, { align: 'center' });
      }
    }

    doc.save(`Facture_${sale.numero_facture}.pdf`);
  };

  const openPaymentModal = async (sale: Sale) => {
    setSelectedSale(sale);
    await loadSaleDetails(sale.id);
    setShowPaymentModal(true);
  };

  const filteredSales = sales.filter((sale) => {
    const matchesSearch = sale.numero_facture.toLowerCase().includes(searchTerm.toLowerCase()) ||
      sale.customers?.nom?.toLowerCase().includes(searchTerm.toLowerCase());

    if (!dateFilter.start && !dateFilter.end) {
      return matchesSearch;
    }

    const saleDate = new Date(sale.created_at);
    saleDate.setHours(0, 0, 0, 0);

    let matchesDate = true;

    if (dateFilter.start) {
      const startDate = new Date(dateFilter.start);
      startDate.setHours(0, 0, 0, 0);
      matchesDate = matchesDate && saleDate >= startDate;
    }

    if (dateFilter.end) {
      const endDate = new Date(dateFilter.end);
      endDate.setHours(23, 59, 59, 999);
      matchesDate = matchesDate && saleDate <= endDate;
    }

    return matchesSearch && matchesDate;
  });

  const clearDateFilter = () => {
    setDateFilter({ start: '', end: '' });
  };

  const hasActiveFilter = dateFilter.start || dateFilter.end;

  const maxSaleAmount = getMaxSaleAmount();

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-500"></div>
      </div>
    );
  }

  return (
    <div className="space-y-4 sm:space-y-6">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-3 sm:gap-4">
        <div>
          <h2 className="text-xl sm:text-2xl font-bold text-gray-900">Gestion des ventes</h2>
          <p className="text-sm sm:text-base text-gray-600">{sales.length} vente(s) au total</p>
        </div>
        {can.createSale() && (
          <button
            onClick={() => setShowNewSale(true)}
            className="w-full sm:w-auto flex items-center justify-center gap-2 bg-blue-500 hover:bg-blue-600 active:bg-blue-700 text-white px-4 py-2.5 sm:py-2 rounded-lg transition shadow-sm"
          >
            <Plus className="w-5 h-5" />
            Nouvelle vente
          </button>
        )}
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 sm:gap-4">
        {[
          { label: 'Total ventes', value: formatCurrency(filteredSales.reduce((sum, s) => sum + s.total, 0)), color: 'blue' },
          { label: 'Montant payé', value: formatCurrency(filteredSales.reduce((sum, s) => sum + s.montant_paye, 0)), color: 'green' },
          { label: 'Montant dû', value: formatCurrency(filteredSales.reduce((sum, s) => sum + (s.total - s.montant_paye), 0)), color: 'red' },
        ].map((stat, i) => (
          <div key={i} className="bg-white rounded-lg sm:rounded-xl shadow-sm border border-gray-200 p-4 sm:p-6">
            <h3 className="text-xs sm:text-sm font-medium text-gray-600 mb-1 sm:mb-2">{stat.label}</h3>
            <p className={`text-lg sm:text-2xl font-bold text-${stat.color}-600 truncate`}>{stat.value}</p>
          </div>
        ))}
      </div>

      <div className="bg-white rounded-lg sm:rounded-xl shadow-sm border border-gray-200 p-3 sm:p-4">
        <div className="flex flex-col sm:flex-row gap-3">
          <div className="relative flex-1">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 w-4 h-4 sm:w-5 sm:h-5" />
            <input
              type="text"
              placeholder="Rechercher..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="w-full pl-9 sm:pl-10 pr-4 py-2 text-sm sm:text-base border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
            />
          </div>
          <button
            onClick={() => setShowDateFilter(!showDateFilter)}
            className={`flex items-center justify-center gap-2 px-4 py-2 rounded-lg transition ${
              hasActiveFilter
                ? 'bg-blue-500 text-white hover:bg-blue-600'
                : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
            }`}
          >
            <Calendar className="w-4 h-4 sm:w-5 sm:h-5" />
            <span className="text-sm sm:text-base">Filtrer par date</span>
          </button>
        </div>

        {showDateFilter && (
          <div className="mt-4 p-4 bg-gray-50 rounded-lg border border-gray-200">
            <div className="flex flex-col sm:flex-row gap-3 items-end">
              <div className="flex-1 w-full">
                <label className="block text-sm font-medium text-gray-700 mb-1">Date de début</label>
                <input
                  type="date"
                  value={dateFilter.start}
                  onChange={(e) => setDateFilter({ ...dateFilter, start: e.target.value })}
                  className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent text-sm"
                />
              </div>
              <div className="flex-1 w-full">
                <label className="block text-sm font-medium text-gray-700 mb-1">Date de fin</label>
                <input
                  type="date"
                  value={dateFilter.end}
                  onChange={(e) => setDateFilter({ ...dateFilter, end: e.target.value })}
                  className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent text-sm"
                />
              </div>
              {hasActiveFilter && (
                <button
                  onClick={clearDateFilter}
                  className="w-full sm:w-auto flex items-center justify-center gap-2 px-4 py-2 bg-red-100 text-red-700 hover:bg-red-200 rounded-lg transition text-sm font-medium"
                >
                  <X className="w-4 h-4" />
                  Réinitialiser
                </button>
              )}
            </div>
            {hasActiveFilter && (
              <div className="mt-3 flex items-center gap-2 text-sm text-blue-600">
                <AlertCircle className="w-4 h-4" />
                <span>
                  {filteredSales.length} vente(s) trouvée(s)
                  {dateFilter.start && ` depuis le ${new Date(dateFilter.start).toLocaleDateString('fr-FR')}`}
                  {dateFilter.end && ` jusqu'au ${new Date(dateFilter.end).toLocaleDateString('fr-FR')}`}
                </span>
              </div>
            )}
          </div>
        )}
      </div>

      <div className="hidden md:block bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full">
            <thead className="bg-gray-50 border-b border-gray-200">
              <tr>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Facture</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Client</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Total</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Payé</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Reste</th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Statut</th>
                <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-200">
              {filteredSales.map((sale) => {
                const reste = sale.total - sale.montant_paye;
                return (
                  <tr key={sale.id} className="hover:bg-gray-50">
                    <td className="px-6 py-4">
                      <div>
                        <p className="font-mono font-medium text-gray-900">{sale.numero_facture}</p>
                        <p className="text-xs text-gray-500">{formatDate(sale.created_at)}</p>
                        {sale.profiles?.full_name && (
                          <p className="text-xs text-gray-400">Par: {sale.profiles.full_name}</p>
                        )}
                      </div>
                    </td>
                    <td className="px-6 py-4 text-sm text-gray-900">
                      {sale.customers?.nom || 'Client anonyme'}
                    </td>
                    <td className="px-6 py-4 text-sm font-medium text-gray-900">
                      {formatCurrency(sale.total)}
                    </td>
                    <td className="px-6 py-4 text-sm text-green-600 font-medium">
                      {formatCurrency(sale.montant_paye)}
                    </td>
                    <td className="px-6 py-4 text-sm text-red-600 font-medium">
                      {formatCurrency(reste)}
                    </td>
                    <td className="px-6 py-4">
                      <span className={`px-3 py-1 rounded-full text-xs font-medium ${
                        sale.statut === 'payee' ? 'bg-green-100 text-green-700' :
                        sale.statut === 'partielle' ? 'bg-orange-100 text-orange-700' :
                        'bg-red-100 text-red-700'
                      }`}>
                        {sale.statut === 'payee' ? 'Payée' : sale.statut === 'partielle' ? 'Partielle' : 'Impayée'}
                      </span>
                    </td>
                    <td className="px-6 py-4">
                      <div className="flex items-center justify-end gap-2">
                        <button
                          onClick={() => generatePDF(sale)}
                          className="p-2 text-blue-600 hover:bg-blue-50 rounded-lg transition"
                          title="Télécharger PDF"
                        >
                          <Download className="w-4 h-4" />
                        </button>
                        {can.finalizeSale() && reste > 0 && (
                          <button
                            onClick={() => openPaymentModal(sale)}
                            className="p-2 text-green-600 hover:bg-green-50 rounded-lg transition"
                            title="Ajouter paiement"
                          >
                            <DollarSign className="w-4 h-4" />
                          </button>
                        )}
                      </div>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>

      <div className="md:hidden space-y-3">
        {filteredSales.map((sale) => {
          const reste = sale.total - sale.montant_paye;
          return (
            <div key={sale.id} className="bg-white rounded-lg shadow-sm border border-gray-200 p-4">
              <div className="flex items-start justify-between mb-3">
                <div className="flex-1">
                  <p className="font-mono font-semibold text-gray-900 text-sm">{sale.numero_facture}</p>
                  <p className="text-xs text-gray-500 mt-0.5">{formatDate(sale.created_at)}</p>
                  <p className="text-sm text-gray-600 mt-1">{sale.customers?.nom || 'Client anonyme'}</p>
                  {sale.profiles?.full_name && (
                    <p className="text-xs text-gray-400 mt-0.5">Par: {sale.profiles.full_name}</p>
                  )}
                </div>
                <span className={`px-2.5 py-1 rounded-full text-xs font-medium whitespace-nowrap ${
                  sale.statut === 'payee' ? 'bg-green-100 text-green-700' :
                  sale.statut === 'partielle' ? 'bg-orange-100 text-orange-700' :
                  'bg-red-100 text-red-700'
                }`}>
                  {sale.statut === 'payee' ? 'Payée' : sale.statut === 'partielle' ? 'Partielle' : 'Impayée'}
                </span>
              </div>

              <div className="grid grid-cols-3 gap-3 py-3 border-t border-gray-100">
                <div>
                  <p className="text-xs text-gray-500 mb-0.5">Total</p>
                  <p className="text-sm font-semibold text-gray-900">{formatCurrency(sale.total)}</p>
                </div>
                <div>
                  <p className="text-xs text-gray-500 mb-0.5">Payé</p>
                  <p className="text-sm font-semibold text-green-600">{formatCurrency(sale.montant_paye)}</p>
                </div>
                <div>
                  <p className="text-xs text-gray-500 mb-0.5">Reste</p>
                  <p className="text-sm font-semibold text-red-600">{formatCurrency(reste)}</p>
                </div>
              </div>

              <div className="flex items-center gap-2 pt-3 border-t border-gray-100">
                <button
                  onClick={() => generatePDF(sale)}
                  className="flex-1 flex items-center justify-center gap-2 px-3 py-2 text-sm text-blue-600 bg-blue-50 hover:bg-blue-100 active:bg-blue-200 rounded-lg transition font-medium"
                >
                  <Download className="w-4 h-4" />
                  PDF
                </button>
                {can.finalizeSale() && reste > 0 && (
                  <button
                    onClick={() => openPaymentModal(sale)}
                    className="flex-1 flex items-center justify-center gap-2 px-3 py-2 text-sm text-white bg-green-500 hover:bg-green-600 active:bg-green-700 rounded-lg transition font-medium shadow-sm"
                  >
                    <DollarSign className="w-4 h-4" />
                    Payer
                  </button>
                )}
              </div>
            </div>
          );
        })}
      </div>

      {showNewSale && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-3 sm:p-4 z-50">
          <div className="bg-white rounded-lg sm:rounded-xl shadow-xl max-w-4xl w-full my-4 sm:my-8 max-h-[95vh] flex flex-col">
            <div className="p-4 sm:p-6 border-b border-gray-200 flex-shrink-0">
              <h3 className="text-lg sm:text-xl font-bold text-gray-900">Nouvelle vente</h3>
            </div>

            <form onSubmit={handleCreateSale} className="flex flex-col flex-1 overflow-hidden">
              <div className="p-4 sm:p-6 space-y-6 overflow-y-auto flex-1">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Client (optionnel)</label>
                <select
                  value={newSale.customer_id}
                  onChange={(e) => setNewSale({ ...newSale, customer_id: e.target.value })}
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                >
                  <option value="">Client anonyme</option>
                  {customers.map((c) => (
                    <option key={c.id} value={c.id}>{c.nom}</option>
                  ))}
                </select>
              </div>

              <div>
                <div className="flex justify-between items-center mb-3">
                  <label className="block text-sm font-medium text-gray-700">Produits</label>
                  <button
                    type="button"
                    onClick={addItemToSale}
                    className="flex items-center gap-1 text-sm text-blue-600 hover:text-blue-700"
                  >
                    <Plus className="w-4 h-4" />
                    Ajouter un produit
                  </button>
                </div>

                <div className="space-y-3">
                  {newSale.items.map((item, index) => {
                    const selectedProduct = products.find(p => p.id === item.product_id);
                    return (
                      <div key={index} className="bg-gray-50 rounded-lg p-4 border border-gray-200">
                        <div className="grid grid-cols-12 gap-3 items-end">
                          <div className="col-span-12 sm:col-span-5">
                            <label className="block text-xs font-medium text-gray-600 mb-1">Produit *</label>
                            <select
                              value={item.product_id}
                              onChange={(e) => updateSaleItem(index, 'product_id', e.target.value)}
                              required
                              className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent text-sm"
                            >
                              <option value="">Sélectionner un produit</option>
                              {products.map((p) => (
                                <option key={p.id} value={p.id}>
                                  {p.nom} (Stock: {p.stock_actuel})
                                </option>
                              ))}
                            </select>
                          </div>

                          <div className="col-span-4 sm:col-span-2">
                            <label className="block text-xs font-medium text-gray-600 mb-1">Qté *</label>
                            <input
                              type="number"
                              value={item.quantite}
                              onChange={(e) => updateSaleItem(index, 'quantite', parseInt(e.target.value))}
                              min="1"
                              max={selectedProduct?.stock_actuel || 999}
                              required
                              className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent text-sm"
                            />
                          </div>

                          <div className="col-span-7 sm:col-span-4">
                            <label className="block text-xs font-medium text-gray-600 mb-1">Prix unitaire (GNF) *</label>
                            <input
                              type="number"
                              value={item.prix_unitaire}
                              onChange={(e) => updateSaleItem(index, 'prix_unitaire', parseFloat(e.target.value))}
                              min="0"
                              step="1"
                              required
                              className="no-spinner w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent text-sm"
                            />
                          </div>

                          <div className="col-span-1 flex justify-center">
                            <button
                              type="button"
                              onClick={() => removeItemFromSale(index)}
                              className="p-2 text-red-600 hover:bg-red-100 rounded-lg transition"
                              title="Supprimer"
                            >
                              <Trash2 className="w-4 h-4" />
                            </button>
                          </div>
                        </div>
                        {item.product_id && item.quantite > 0 && item.prix_unitaire > 0 && (
                          <div className="mt-3 pt-3 border-t border-gray-200 flex justify-between items-center">
                            <span className="text-sm text-gray-600">Sous-total:</span>
                            <span className="text-base font-semibold text-blue-600 tabular-nums">
                              {new Intl.NumberFormat('fr-FR').format(item.quantite * item.prix_unitaire)} GNF
                            </span>
                          </div>
                        )}
                      </div>
                    );
                  })}
                </div>
              </div>

              {newSale.items.length > 0 && (
                <div className="space-y-4">
                  <div className="bg-blue-50 rounded-lg p-4 border-2 border-blue-200">
                    <div className="flex justify-between items-center">
                      <span className="text-lg font-medium text-gray-900">Total</span>
                      <span className="text-2xl font-bold text-blue-600 tabular-nums">
                        {new Intl.NumberFormat('fr-FR').format(calculateTotal())} GNF
                      </span>
                    </div>
                  </div>

                  <div className="border-t pt-4">
                    <h4 className="font-medium text-gray-900 mb-3">Paiement <span className="text-red-500">*</span></h4>

                    <div className="space-y-4">
                      <div>
                        <label className="block text-sm font-medium text-gray-700 mb-2">Mode de paiement</label>
                        <select
                          value={newSalePayment.methode}
                          onChange={(e) => setNewSalePayment({ ...newSalePayment, methode: e.target.value as any, montant: '', montant_especes: '', montant_om: '' })}
                          className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                        >
                          <option value="especes">Espèces</option>
                          <option value="orange_money">Orange Money</option>
                          <option value="especes_orange_money">Espèces + Orange Money</option>
                        </select>
                      </div>

                      {newSalePayment.methode === 'especes_orange_money' ? (
                        <div className="grid grid-cols-2 gap-3">
                          <div>
                            <label className="block text-sm font-medium text-gray-700 mb-2">Montant Espèces (GNF) <span className="text-red-500">*</span></label>
                            <input
                              type="number"
                              value={newSalePayment.montant_especes}
                              onChange={(e) => setNewSalePayment({ ...newSalePayment, montant_especes: e.target.value })}
                              min="0"
                              max={calculateTotal()}
                              step="1"
                              placeholder="0"
                              required
                              className="no-spinner w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                            />
                          </div>
                          <div>
                            <label className="block text-sm font-medium text-gray-700 mb-2">Montant Orange Money (GNF) <span className="text-red-500">*</span></label>
                            <input
                              type="number"
                              value={newSalePayment.montant_om}
                              onChange={(e) => setNewSalePayment({ ...newSalePayment, montant_om: e.target.value })}
                              min="0"
                              max={calculateTotal()}
                              step="1"
                              placeholder="0"
                              required
                              className="no-spinner w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                            />
                          </div>
                        </div>
                      ) : (
                        <div>
                          <label className="block text-sm font-medium text-gray-700 mb-2">Montant payé (GNF) <span className="text-red-500">*</span></label>
                          <input
                            type="number"
                            value={newSalePayment.montant}
                            onChange={(e) => setNewSalePayment({ ...newSalePayment, montant: e.target.value })}
                            min="0"
                            max={calculateTotal()}
                            step="1"
                            placeholder="0"
                            required
                            className="no-spinner w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                          />
                        </div>
                      )}

                      {(newSalePayment.montant || newSalePayment.montant_especes || newSalePayment.montant_om) && (
                        <div className="bg-green-50 rounded-lg p-4 space-y-2 border border-green-200">
                          <div className="flex justify-between text-sm">
                            <span className="text-gray-600">Montant payé:</span>
                            <span className="font-medium text-green-600 tabular-nums">
                              {new Intl.NumberFormat('fr-FR').format(
                                newSalePayment.methode === 'especes_orange_money'
                                  ? parseFloat(newSalePayment.montant_especes || '0') + parseFloat(newSalePayment.montant_om || '0')
                                  : parseFloat(newSalePayment.montant || '0')
                              )} GNF
                            </span>
                          </div>
                          <div className="flex justify-between text-sm">
                            <span className="text-gray-600">Reste à payer:</span>
                            <span className="font-bold text-red-600 tabular-nums">
                              {new Intl.NumberFormat('fr-FR').format(
                                calculateTotal() - (
                                  newSalePayment.methode === 'especes_orange_money'
                                    ? parseFloat(newSalePayment.montant_especes || '0') + parseFloat(newSalePayment.montant_om || '0')
                                    : parseFloat(newSalePayment.montant || '0')
                                )
                              )} GNF
                            </span>
                          </div>
                        </div>
                      )}
                    </div>
                  </div>
                </div>
              )}
              </div>

              <div className="p-4 sm:p-6 border-t border-gray-200 bg-gray-50 flex gap-3 flex-shrink-0">
                <button
                  type="button"
                  onClick={() => {
                    setShowNewSale(false);
                    setNewSale({ customer_id: '', items: [] });
                    setNewSalePayment({ montant: '', methode: 'especes', montant_om: '', montant_especes: '' });
                  }}
                  className="flex-1 px-4 py-2 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition"
                >
                  Annuler
                </button>
                <button
                  type="submit"
                  className="flex-1 px-4 py-2 bg-blue-500 hover:bg-blue-600 text-white rounded-lg transition"
                >
                  Créer la vente
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {showPaymentModal && selectedSale && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
          <div className="bg-white rounded-xl shadow-xl max-w-2xl w-full max-h-[90vh] overflow-y-auto">
            <div className="p-6 border-b border-gray-200">
              <h3 className="text-xl font-bold text-gray-900">Ajouter un paiement</h3>
              <p className="text-sm text-gray-600 mt-1">Facture {selectedSale.numero_facture}</p>
            </div>

            <div className="p-6 space-y-4">
              <div className="bg-gray-50 rounded-lg p-4 space-y-2">
                <div className="flex justify-between">
                  <span className="text-gray-600">Total</span>
                  <span className="font-medium">{formatCurrency(selectedSale.total)}</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-600">Déjà payé</span>
                  <span className="font-medium text-green-600">{formatCurrency(selectedSale.montant_paye)}</span>
                </div>
                <div className="flex justify-between pt-2 border-t border-gray-200">
                  <span className="font-semibold text-gray-900">Reste à payer</span>
                  <span className="font-bold text-red-600">{formatCurrency(selectedSale.total - selectedSale.montant_paye)}</span>
                </div>
              </div>

              {payments.length > 0 && (
                <div>
                  <h4 className="font-medium text-gray-900 mb-2">Historique des paiements</h4>
                  <div className="space-y-2">
                    {payments.map((payment) => (
                      <div key={payment.id} className="flex justify-between items-center p-3 bg-gray-50 rounded-lg">
                        <div>
                          <p className="text-sm font-medium capitalize">{payment.methode.replace('_', ' ')}</p>
                          <p className="text-xs text-gray-500">{formatDate(payment.created_at)}</p>
                          {payment.profiles?.full_name && (
                            <p className="text-xs text-gray-400">Par: {payment.profiles.full_name}</p>
                          )}
                        </div>
                        <span className="font-medium text-green-600">{formatCurrency(payment.montant)}</span>
                      </div>
                    ))}
                  </div>
                </div>
              )}

              <form onSubmit={handleAddPayment} className="space-y-4 pt-4 border-t border-gray-200">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">Montant à payer (GNF) *</label>
                  <input
                    type="number"
                    value={paymentData.montant}
                    onChange={(e) => setPaymentData({ ...paymentData, montant: e.target.value })}
                    required
                    min="1"
                    max={selectedSale.total - selectedSale.montant_paye}
                    step="0.01"
                    className="no-spinner w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">Méthode de paiement *</label>
                  <select
                    value={paymentData.methode}
                    onChange={(e) => setPaymentData({ ...paymentData, methode: e.target.value as Payment['methode'] })}
                    required
                    className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                  >
                    <option value="especes">Espèces</option>
                    <option value="orange_money">Orange Money</option>
                    <option value="carte">Carte bancaire</option>
                    <option value="virement">Virement</option>
                  </select>
                </div>

                <div className="flex gap-3">
                  <button
                    type="button"
                    onClick={() => {
                      setShowPaymentModal(false);
                      setSelectedSale(null);
                      setPaymentData({ montant: '', methode: 'especes' });
                    }}
                    className="flex-1 px-4 py-2 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition"
                  >
                    Annuler
                  </button>
                  <button
                    type="submit"
                    className="flex-1 px-4 py-2 bg-green-500 hover:bg-green-600 text-white rounded-lg transition"
                  >
                    Enregistrer le paiement
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
