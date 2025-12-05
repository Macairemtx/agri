# 🚀 Déploiement Rapide - Guide Express

## Choix de l'Hébergeur

### ✅ Option 1 : Render.com (Gratuit, Recommandé pour débuter)

1. **Créer un compte** sur [render.com](https://render.com)
2. **Connecter GitHub** et sélectionner votre repo
3. **Créer 3 services :**
   - **Web Service** (Backend) : Point vers `server/`, commande `npm start`
   - **Static Site** (Frontend) : Point vers `client/build`
   - **PostgreSQL Database** (Gratuit)
4. **Configurer les variables d'environnement** dans chaque service
5. **Déployer !**

**Temps estimé :** 15-20 minutes

---

### ✅ Option 2 : Railway.app (Très Simple)

1. **Créer un compte** sur [railway.app](https://railway.app)
2. **Nouveau projet** depuis GitHub
3. **Ajouter MySQL** (Add Service > Database > MySQL)
4. **Ajouter Web Service** pour le backend
5. **Ajouter Static Site** pour le frontend
6. **Configurer les variables d'environnement**

**Temps estimé :** 10-15 minutes

---

### ✅ Option 3 : Hébergeur Mutualisé avec cPanel

**Hébergeurs compatibles :** Hostinger, A2 Hosting, SiteGround

1. **Construire le frontend :**
   ```bash
   cd client && npm install && npm run build
   ```

2. **Uploader les fichiers** via FTP/File Manager :
   - `client/build/*` → `public_html/`
   - `server/*` → `public_html/server/`

3. **Dans cPanel :**
   - Créer une application Node.js
   - Point d'entrée : `server/index.js`
   - Installer les dépendances
   - Configurer les variables d'environnement

4. **Importer la base de données** via phpMyAdmin

**Temps estimé :** 30-45 minutes

**📚 Guide détaillé :** Voir `GUIDE_CPANEL_NODEJS.md`

---

## 📋 Checklist Avant Déploiement

- [ ] Frontend construit (`cd client && npm run build`)
- [ ] Variables d'environnement préparées
- [ ] Base de données exportée
- [ ] Services externes configurés (Stripe, PayPal, AWS S3)
- [ ] Domaine prêt (si applicable)

---

## 🔧 Variables d'Environnement Essentielles

```env
NODE_ENV=production
PORT=3001 (ou celui fourni par l'hébergeur)
DB_HOST=...
DB_NAME=...
DB_USER=...
DB_PASSWORD=...
JWT_SECRET=...
FRONTEND_URL=https://votre-domaine.com
```

**Toutes les autres variables :** Voir `server/env.example`

---

## 🗄️ Migration Base de Données

1. **Exporter :**
   ```bash
   mysqldump -u root -p agrikonbit > backup.sql
   ```

2. **Importer :**
   - Via phpMyAdmin (hébergeur mutualisé)
   - Via CLI ou interface de l'hébergeur PaaS

3. **Exécuter les migrations :**
   ```bash
   cd server && npm run migrate
   ```

---

## ✅ Vérification Post-Déploiement

1. **API Health Check :**
   ```
   https://votre-domaine.com/api/health
   ```

2. **Frontend :**
   ```
   https://votre-domaine.com
   ```

3. **Test de connexion :**
   - Créer un compte
   - Se connecter
   - Vérifier la console du navigateur

---

## 🆘 Problèmes Courants

### ❌ Erreur 502 Bad Gateway
→ Vérifier que le serveur Node.js est démarré

### ❌ Erreur de connexion DB
→ Vérifier les credentials et que l'host autorise les connexions

### ❌ Fichiers statiques ne se chargent pas
→ Vérifier que le build React est bien uploadé

### ❌ Variables d'environnement non chargées
→ Vérifier le format et les espaces dans le fichier .env

---

## 📚 Guides Complets

- **Hébergement général :** `GUIDE_HEBERGEMENT_MUTUALISE.md`
- **cPanel spécifique :** `GUIDE_CPANEL_NODEJS.md`
- **Fichiers de config :** `render.yaml`, `Procfile`, `.htaccess`

---

## 💡 Recommandation

**Pour commencer rapidement :** Railway.app ou Render.com
**Pour la production avec budget :** VPS (DigitalOcean, OVH)
**Pour la simplicité :** Hébergeur mutualisé avec cPanel + Node.js

Bon déploiement ! 🎉

