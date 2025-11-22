# 🚀 GUIDE COMPLET D'INSTALLATION - Gestion Stock Pro

## 📋 Table des matières
1. [Méthode Recommandée : Copier depuis l'archive](#méthode-1-archive)
2. [Méthode Alternative : Création manuelle](#méthode-2-manuelle)
3. [Configuration et Installation](#configuration)
4. [Pousser vers GitHub](#github)

---

## 🎯 Méthode 1 : Utiliser l'archive (RECOMMANDÉ) {#méthode-1-archive}

### Prérequis
- Installer **7-Zip** : https://www.7-zip.org/download.html
- Avoir **Node.js** installé : https://nodejs.org/ (version LTS)
- Avoir **Git** installé : https://git-scm.com/download/win

### Étapes

**1. Télécharger l'archive**
- L'archive se trouve à : `/tmp/gestion-stock-pro-final.tar.gz`
- Téléchargez-la sur votre machine Windows
- Placez-la sur votre Bureau

**2. Extraire l'archive**
- Faites **clic droit** sur `gestion-stock-pro-final.tar.gz`
- Choisissez **7-Zip → Extraire ici**
- Vous obtenez un dossier `project`
- **Renommez** `project` en `gestion-stock-pro`
- **Déplacez** ce dossier vers `C:\Users\aodsa\Desktop\`

**3. Continuer vers [Configuration](#configuration)**

---

## 📝 Méthode 2 : Création manuelle {#méthode-2-manuelle}

Si vous ne pouvez pas télécharger l'archive, suivez ces étapes.

### Partie A : Créer la structure

**1. Ouvrir PowerShell**
- Clic droit sur le bouton Démarrer
- Choisir **"Windows PowerShell"** ou **"Terminal"**

**2. Créer les dossiers**

Copiez-collez ces commandes ligne par ligne :

```powershell
cd C:\Users\aodsa\Desktop
mkdir gestion-stock-pro
cd gestion-stock-pro
mkdir src
mkdir src\components
mkdir src\contexts
mkdir src\hooks
mkdir src\lib
mkdir src\types
mkdir supabase
mkdir supabase\migrations
mkdir supabase\functions
mkdir supabase\functions\create-user
```

### Partie B : Créer les fichiers

Pour **CHAQUE fichier** que je vous ai fourni dans mes messages précédents :

1. **Ouvrez Bloc-notes** (Notepad)
2. **Copiez le contenu** du fichier depuis mes messages
3. **Collez** dans Bloc-notes
4. Cliquez **"Fichier" → "Enregistrer sous"**
5. Naviguez vers le bon dossier (ex: `C:\Users\aodsa\Desktop\gestion-stock-pro\src\`)
6. Entrez le nom exact du fichier (ex: `App.tsx`)
7. **IMPORTANT** : Dans "Type", choisissez **"Tous les fichiers (*.*)"**
8. Cliquez **"Enregistrer"**

### Liste des fichiers à créer (dans l'ordre) :

#### Racine du projet (`C:\Users\aodsa\Desktop\gestion-stock-pro\`)
- [ ] `.gitignore`
- [ ] `package.json`
- [ ] `index.html`
- [ ] `vite.config.ts`
- [ ] `tailwind.config.js`
- [ ] `postcss.config.js`
- [ ] `tsconfig.json`
- [ ] `tsconfig.app.json`
- [ ] `tsconfig.node.json`
- [ ] `eslint.config.js`

#### Dossier `src\`
- [ ] `main.tsx`
- [ ] `App.tsx`
- [ ] `index.css`
- [ ] `vite-env.d.ts`

#### Dossier `src\lib\`
- [ ] `supabase.ts`

#### Dossier `src\types\`
- [ ] `index.ts` (version COMPLÈTE avec Profile)

#### Dossier `src\contexts\`
- [ ] `AuthContext.tsx`

#### Dossier `src\hooks\`
- [ ] `usePermissions.ts`

#### Dossier `src\components\`
- [ ] `Login.tsx`
- [ ] `Layout.tsx`
- [ ] `Dashboard.tsx`
- [ ] `Products.tsx`
- [ ] `Stock.tsx`
- [ ] `Sales.tsx`
- [ ] `Customers.tsx`
- [ ] `Analytics.tsx`
- [ ] `Settings.tsx`
- [ ] `UserManagement.tsx`
- [ ] `ResetPassword.tsx`

#### Dossier `supabase\migrations\`
- [ ] `20251115134907_create_initial_schema.sql`
- [ ] `20251115190503_fix_rls_policies.sql`
- [ ] `20251115190723_fix_security_issues_v2.sql`
- [ ] `20251115192550_remove_unused_indexes.sql`
- [ ] `20251116103433_fix_security_and_performance_issues.sql`
- [ ] `20251116105510_simplify_gestionnaire_permissions.sql`
- [ ] `20251116130425_fix_security_issues_cleanup.sql`

#### Dossier `supabase\functions\create-user\`
- [ ] `index.ts`

---

## ⚙️ Configuration et Installation {#configuration}

### 1. Créer le fichier `.env`

**IMPORTANT** : Ce fichier contient vos clés secrètes Supabase.

1. Ouvrez Bloc-notes
2. Copiez ce contenu :
   ```
   VITE_SUPABASE_URL=https://votre-projet.supabase.co
   VITE_SUPABASE_ANON_KEY=votre_clé_anonyme_ici
   ```
3. **REMPLACEZ** les valeurs par vos vraies clés Supabase
4. Enregistrez sous : `C:\Users\aodsa\Desktop\gestion-stock-pro\.env`
5. Type : **"Tous les fichiers (*.*)"**

**Où trouver vos clés Supabase ?**
1. Allez sur https://supabase.com
2. Connectez-vous
3. Sélectionnez votre projet
4. Allez dans **Settings → API**
5. Copiez :
   - **Project URL** → `VITE_SUPABASE_URL`
   - **anon public** key → `VITE_SUPABASE_ANON_KEY`

### 2. Installer les dépendances

Ouvrez PowerShell dans le dossier du projet :

```powershell
cd C:\Users\aodsa\Desktop\gestion-stock-pro
npm install
```

⏳ **Attendez** que l'installation se termine (peut prendre 2-5 minutes).

### 3. Tester le build

```powershell
npm run build
```

✅ Si le build réussit, vous verrez un message de succès !
❌ Si erreurs, lisez le message et corrigez les fichiers concernés.

---

## 📤 Pousser vers GitHub {#github}

### 1. Initialiser Git

```powershell
cd C:\Users\aodsa\Desktop\gestion-stock-pro
git init
```

### 2. Configurer Git (première fois uniquement)

```powershell
git config user.name "aodSaid"
git config user.email "votre@email.com"
```

### 3. Ajouter tous les fichiers

```powershell
git add .
```

### 4. Créer le premier commit

```powershell
git commit -m "Initial commit: Gestion Stock Pro"
```

### 5. Changer la branche par défaut

```powershell
git branch -M main
```

### 6. Ajouter le dépôt distant

```powershell
git remote add origin https://github.com/aodSaid/gestion-stock-pro.git
```

### 7. Pousser vers GitHub

```powershell
git push -u origin main
```

**Si Git demande vos identifiants :**
- **Username** : `aodSaid`
- **Password** : Utilisez un **Personal Access Token** (PAT)

**Comment créer un PAT ?**
1. Allez sur https://github.com/settings/tokens
2. Cliquez **"Generate new token (classic)"**
3. Donnez un nom : `gestion-stock-pro`
4. Cochez **"repo"**
5. Cliquez **"Generate token"**
6. **COPIEZ** le token (vous ne le verrez qu'une fois !)
7. Utilisez ce token comme mot de passe dans Git

---

## ✅ Vérification finale

Votre projet devrait maintenant être sur GitHub ! Vérifiez :

1. Allez sur https://github.com/aodSaid/gestion-stock-pro
2. Vous devriez voir tous vos fichiers
3. Le fichier `.env` ne doit **PAS** apparaître (il est dans `.gitignore`)

---

## 🎉 Bravo !

Votre projet **Gestion Stock Pro** est maintenant :
- ✅ Créé sur votre machine
- ✅ Configuré avec Supabase
- ✅ Poussé sur GitHub
- ✅ Prêt à être déployé !

### Prochaines étapes :

1. **Déployer sur Vercel ou Netlify** pour le rendre accessible en ligne
2. **Appliquer les migrations** dans Supabase
3. **Déployer la fonction Edge** `create-user`
4. **Tester l'application** !

---

## ❓ Problèmes fréquents

### Erreur : "npm not found"
→ Installez Node.js : https://nodejs.org/

### Erreur : "git not found"
→ Installez Git : https://git-scm.com/download/win

### Erreur lors du build
→ Vérifiez que tous les fichiers sont bien créés avec le bon nom et dans le bon dossier

### Erreur "Permission denied" sur GitHub
→ Utilisez un Personal Access Token au lieu du mot de passe

### Les fichiers `.tsx` ou `.ts` ne se sauvent pas correctement
→ Vérifiez que vous avez bien choisi "Tous les fichiers (*.*)" dans Bloc-notes

---

## 📞 Besoin d'aide ?

Si vous rencontrez un problème :
1. Lisez attentivement le message d'erreur
2. Vérifiez la liste de contrôle ci-dessus
3. Assurez-vous que tous les fichiers sont bien créés
4. Vérifiez l'encodage des fichiers (UTF-8)

**Bonne chance ! 🚀**
