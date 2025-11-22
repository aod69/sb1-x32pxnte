# 🚀 Guide complet : Créer le projet sur Windows

## Méthode 1 : Script PowerShell Automatique (RECOMMANDÉ)

### Étape 1 : Créer le script

1. Ouvrez **Bloc-notes** (Notepad)
2. Copiez-collez le contenu du fichier `setup-project.ps1` (fourni ci-dessous)
3. Enregistrez sous : `C:\Users\aodsa\Desktop\setup-project.ps1`
4. **Important** : Dans la fenêtre "Enregistrer sous", changez "Type" à **"Tous les fichiers (*.*)"**

### Étape 2 : Exécuter le script

1. Faites **clic droit** sur le bouton Démarrer de Windows
2. Choisissez **"Windows PowerShell (Admin)"** ou **"Terminal (Admin)"**
3. Tapez cette commande pour autoriser l'exécution :
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
   ```
4. Puis exécutez le script :
   ```powershell
   cd C:\Users\aodsa\Desktop
   .\setup-project.ps1
   ```

Le script va créer automatiquement TOUTE la structure du projet avec tous les fichiers !

---

## Méthode 2 : Création manuelle (Étape par étape)

### Étape 1 : Créer la structure des dossiers

Ouvrez **PowerShell** et tapez :

```powershell
cd C:\Users\aodsa\Desktop
mkdir gestion-stock-pro
cd gestion-stock-pro
mkdir src, src\components, src\contexts, src\hooks, src\lib, src\types
mkdir supabase, supabase\migrations, supabase\functions, supabase\functions\create-user
```

### Étape 2 : Créer les fichiers un par un

Pour chaque fichier, utilisez **Bloc-notes** :

1. Ouvrez Bloc-notes
2. Copiez le contenu du fichier depuis mes messages précédents
3. **"Fichier" → "Enregistrer sous"**
4. Choisissez le bon dossier
5. Nommez le fichier correctement (ex: `package.json`)
6. **IMPORTANT** : Changez "Type" à **"Tous les fichiers (*.*)"**
7. Cliquez "Enregistrer"

### Ordre recommandé de création :

1. `.gitignore`
2. `package.json`
3. Tous les fichiers de configuration (tsconfig, vite, etc.)
4. `index.html`
5. Dossier `src/` : tous les fichiers
6. Dossier `supabase/` : migrations et functions

---

## Méthode 3 : Utiliser l'archive

Si vous avez téléchargé `gestion-stock-pro-final.tar.gz` :

1. Installez **7-Zip** : https://www.7-zip.org/
2. Clic droit sur le fichier → **7-Zip** → **Extraire ici**
3. Vous obtenez un dossier `project`
4. Renommez-le en `gestion-stock-pro`
5. Déplacez-le vers `C:\Users\aodsa\Desktop\`

---

## ✅ Vérification

Après avoir créé tous les fichiers, votre structure devrait ressembler à :

```
gestion-stock-pro/
├── .env (À CRÉER avec vos clés Supabase)
├── .gitignore
├── package.json
├── index.html
├── vite.config.ts
├── tailwind.config.js
├── postcss.config.js
├── tsconfig.json
├── tsconfig.app.json
├── tsconfig.node.json
├── eslint.config.js
├── src/
│   ├── main.tsx
│   ├── App.tsx
│   ├── index.css
│   ├── vite-env.d.ts
│   ├── lib/
│   │   └── supabase.ts
│   ├── types/
│   │   └── index.ts
│   ├── contexts/
│   │   └── AuthContext.tsx
│   ├── hooks/
│   │   └── usePermissions.ts
│   └── components/
│       ├── Login.tsx
│       ├── Layout.tsx
│       ├── Dashboard.tsx
│       ├── Products.tsx
│       ├── Stock.tsx
│       ├── Sales.tsx
│       ├── Customers.tsx
│       ├── Analytics.tsx
│       ├── Settings.tsx
│       ├── UserManagement.tsx
│       └── ResetPassword.tsx
└── supabase/
    ├── migrations/
    │   ├── 20251115134907_create_initial_schema.sql
    │   ├── 20251115190503_fix_rls_policies.sql
    │   ├── 20251115190723_fix_security_issues_v2.sql
    │   ├── 20251115192550_remove_unused_indexes.sql
    │   ├── 20251116103433_fix_security_and_performance_issues.sql
    │   ├── 20251116105510_simplify_gestionnaire_permissions.sql
    │   └── 20251116130425_fix_security_issues_cleanup.sql
    └── functions/
        └── create-user/
            └── index.ts
```

---

## 🔧 Après la création des fichiers

1. **Créer le fichier `.env`** :
   ```
   VITE_SUPABASE_URL=https://votre-projet.supabase.co
   VITE_SUPABASE_ANON_KEY=votre-clé-anonyme
   ```

2. **Installer les dépendances** :
   ```powershell
   npm install
   ```

3. **Tester le build** :
   ```powershell
   npm run build
   ```

4. **Initialiser Git et pousser** :
   ```powershell
   git init
   git add .
   git commit -m "Initial commit: Gestion Stock Pro"
   git branch -M main
   git remote add origin https://github.com/aodSaid/gestion-stock-pro.git
   git push -u origin main
   ```

---

## ❓ Besoin d'aide ?

- Si un fichier ne fonctionne pas, vérifiez l'encodage (UTF-8)
- Si npm install échoue, essayez `npm install --legacy-peer-deps`
- Pour toute erreur, lisez attentivement le message d'erreur
