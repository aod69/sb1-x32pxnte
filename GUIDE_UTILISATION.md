# Guide d'utilisation - Gestion Stock Pro

## Bienvenue dans votre application de gestion de stock !

Votre application **Gestion Stock Pro** est maintenant prête à être utilisée. Cette application professionnelle vous permet de gérer vos stocks, ventes, clients et factures en français.

---

## 🎯 Fonctionnalités principales

### ✅ Gestion des produits
- Ajout, modification et suppression de produits
- Catégorisation des produits
- Gestion des stocks (actuel, minimum, maximum)
- Approvisionnement direct et rapide
- Alertes de stock automatiques avec indicateurs colorés

### ✅ Suivi des stocks
- Vue d'ensemble des stocks en temps réel
- Alertes visuelles (rupture, critique, faible, bon)
- Historique complet des mouvements de stock
- Filtres et recherche avancée

### ✅ Gestion des clients
- Base de données clients complète
- Suivi des soldes dus (débiteurs)
- Historique des achats par client

### ✅ Ventes et factures
- Création de ventes multi-produits
- **Paiements partiels** entièrement gérés
- Génération de factures PDF professionnelles
- Plusieurs méthodes de paiement (Espèces, Carte, Virement, Orange Money)
- Suivi du statut de paiement (Payée, Partielle, Impayée)
- Diminution automatique du stock après vente

### ✅ Analyses et statistiques
- Tableau de bord avec indicateurs clés
- Top clients par chiffre d'affaires
- Top produits les plus vendus
- Liste des clients débiteurs avec priorités

### ✅ Paramètres
- Configuration de l'entreprise
- Gestion des utilisateurs (Admin uniquement)
- Paramètres des alertes de stock

---

## 👥 Rôles utilisateurs

### 1. **Admin** (Administrateur)
- Accès complet à toutes les fonctionnalités
- Gestion des utilisateurs
- Modification des paramètres
- Création/modification/suppression de données

### 2. **Gestionnaire**
- Accès à toutes les fonctionnalités métier
- Gestion des produits, stocks, clients, ventes
- Pas d'accès aux paramètres système

### 3. **Consultant** (Lecture seule)
- Consultation des statistiques et rapports
- Pas de modification possible

---

## 🚀 Première connexion

### Créer votre compte administrateur

Pour créer votre premier compte admin, vous devez utiliser l'interface Supabase :

1. **Aller dans Supabase Dashboard**
   - Ouvrez https://supabase.com/dashboard
   - Connectez-vous avec votre compte

2. **Créer un utilisateur dans Authentication**
   - Allez dans "Authentication" > "Users"
   - Cliquez sur "Add user"
   - Entrez votre email et mot de passe
   - Cliquez sur "Create user"

3. **Ajouter le profil dans la base de données**
   - Allez dans "SQL Editor"
   - Exécutez cette requête (remplacez les valeurs) :

```sql
INSERT INTO profiles (id, email, nom_complet, role, actif)
VALUES (
  'VOTRE_USER_ID_ICI',  -- ID de l'utilisateur créé à l'étape 2
  'votre@email.com',
  'Votre Nom Complet',
  'admin',
  true
);
```

4. **Connexion**
   - Retournez sur votre application
   - Connectez-vous avec l'email et le mot de passe créés

---

## 📊 Données de démonstration

Des données de démonstration ont déjà été ajoutées :
- 5 produits dans différentes catégories
- 3 clients
- 3 catégories

Vous pouvez les utiliser pour tester l'application ou les supprimer.

---

## 💡 Guide pas à pas

### 1. Ajouter des produits

1. Cliquez sur "Produits" dans le menu
2. Cliquez sur "Nouveau produit"
3. Remplissez les informations :
   - Code (unique)
   - Nom
   - Catégorie (optionnel)
   - Prix de vente (en GNF)
   - Stock actuel, minimum et maximum
   - Description (optionnel)
4. Cliquez sur "Créer"

### 2. Approvisionner le stock

Deux méthodes :

**Méthode A : Depuis la liste des produits**
1. Cliquez sur l'icône "↑" à côté d'un produit
2. Entrez la quantité à ajouter
3. Ajoutez un commentaire (optionnel)
4. Cliquez sur "Approvisionner"

**Méthode B : Lors de la création/modification**
1. Modifiez directement le "Stock actuel"

### 3. Ajouter un client

1. Cliquez sur "Clients" dans le menu
2. Cliquez sur "Nouveau client"
3. Remplissez au minimum le nom
4. Ajoutez les coordonnées (optionnel)
5. Cliquez sur "Créer"

### 4. Créer une vente

1. Cliquez sur "Ventes" dans le menu
2. Cliquez sur "Nouvelle vente"
3. Sélectionnez un client (optionnel)
4. Cliquez sur "Ajouter un produit"
5. Pour chaque produit :
   - Sélectionnez le produit
   - Entrez la quantité
   - Le prix se remplit automatiquement (modifiable)
6. Vérifiez le total
7. Cliquez sur "Créer la vente"

**Important :** Le stock est automatiquement diminué !

### 5. Gérer les paiements partiels

1. Dans "Ventes", trouvez une vente impayée ou partielle
2. Cliquez sur l'icône "$" (Ajouter paiement)
3. Entrez le montant à payer
4. Choisissez la méthode de paiement
5. Cliquez sur "Enregistrer le paiement"

Le statut se met à jour automatiquement :
- **Impayée** : Aucun paiement
- **Partielle** : Paiement incomplet
- **Payée** : Montant total réglé

### 6. Télécharger une facture PDF

1. Dans "Ventes", trouvez la vente
2. Cliquez sur l'icône "↓" (Télécharger)
3. La facture PDF se télécharge automatiquement

La facture contient :
- Informations de l'entreprise
- Numéro de facture
- Date
- Client
- Liste des produits
- Totaux et statut de paiement

---

## 🔔 Système d'alertes de stock

### Indicateurs colorés

- 🔴 **Rupture** : Stock = 0
- 🟠 **Critique** : Stock < 50% du minimum
- 🟡 **Faible** : Stock < minimum
- 🟢 **Bon** : Stock ≥ minimum

### Où voir les alertes ?

1. **Tableau de bord** : Badge "Alertes stock" + liste des produits critiques
2. **Suivi Stock** : Section dédiée avec filtres
3. **Liste des produits** : Colonne "Statut" avec indicateur

---

## ⚙️ Configuration

### Paramètres de l'entreprise (Admin uniquement)

1. Allez dans "Paramètres"
2. Section "Informations de l'entreprise"
3. Modifiez :
   - Nom de l'entreprise
   - Adresse, téléphone, email
   - SIRET
4. Cliquez sur "Enregistrer"

### Paramètres des alertes

- **Activer les alertes de stock** : Active/désactive le système d'alertes
- **Alertes sonores** : Notifications sonores (à venir)
- **Bloquer vente si stock insuffisant** : Empêche la vente si stock < quantité

### Gestion des utilisateurs (Admin uniquement)

1. Allez dans "Paramètres"
2. Section "Gestion des utilisateurs"
3. Vous pouvez :
   - Voir tous les utilisateurs
   - Activer/désactiver un utilisateur
   - Voir les rôles

**Important :** Vous ne pouvez pas modifier votre propre compte.

---

## 📱 Utilisation mobile

L'application est 100% responsive :
- Menu hamburger sur mobile
- Tableaux scrollables horizontalement
- Tous les formulaires adaptés au tactile

---

## 🔒 Sécurité

- Authentification sécurisée via Supabase
- Permissions par rôle (RLS)
- Sessions protégées
- Mot de passe hashé

---

## 💾 Sauvegarde et export

### Export des données

Vous pouvez exporter :
- Liste des clients (CSV)
- Factures (PDF)
- Historique des mouvements

---

## ❓ Questions fréquentes

### Comment modifier le prix d'un produit ?
1. Allez dans "Produits"
2. Cliquez sur l'icône "✏️" du produit
3. Modifiez le prix
4. Cliquez sur "Mettre à jour"

### Que se passe-t-il si je vends plus que le stock disponible ?
L'application bloque la vente et affiche une alerte "Stock insuffisant".

### Comment ajouter un paiement à une ancienne vente ?
1. Allez dans "Ventes"
2. Trouvez la vente
3. Cliquez sur "$" (si reste à payer > 0)
4. Ajoutez le paiement

### Puis-je supprimer une vente ?
Non, pour des raisons de traçabilité. Les ventes sont enregistrées définitivement.

### Comment voir l'historique des ventes d'un client ?
Actuellement dans le module "Clients", vous voyez le solde dû. Pour l'historique complet, allez dans "Analyses".

---

## 🛠️ Support technique

### Base de données : Supabase
- Dashboard : https://supabase.com/dashboard
- Projet ID : gusyvqumegoyeagrqqin

### Technologies utilisées
- Frontend : React + TypeScript
- UI : Tailwind CSS
- Base de données : Supabase (PostgreSQL)
- PDF : jsPDF
- Hébergement : Inclus avec Supabase

---

## 📈 Prochaines améliorations possibles

- Export Excel des rapports
- Notifications email
- Gestion des fournisseurs
- Bons de commande
- Inventaire physique
- Dashboard avec graphiques avancés
- Mode hors ligne

---

## 🎓 Besoin d'aide ?

Si vous avez besoin d'aide pour :
- Ajouter des fonctionnalités
- Personnaliser l'interface
- Résoudre un problème

N'hésitez pas à me contacter !

---

**Gestion Stock Pro** - Version 1.0
Développé avec ❤️ pour les commerçants francophones
