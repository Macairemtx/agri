# Guide d'Hébergement Mutualisé - AgriKonbit

Ce guide vous explique comment héberger votre projet AgriKonbit sur un hébergeur mutualisé.

## ⚠️ Important : Limitations des Hébergeurs Mutualisés

Les hébergeurs mutualisés classiques ont des limitations :
- ❌ Pas de support Node.js natif (sauf certains hébergeurs spécialisés)
- ❌ Pas d'accès SSH complet
- ❌ Limitations sur les ports et processus
- ✅ Support MySQL/PostgreSQL généralement disponible
- ✅ Support PHP généralement disponible

## 🎯 Options d'Hébergement

### Option 1 : Hébergeurs Mutualisés avec Support Node.js (Recommandé)

#### A. cPanel avec Node.js Selector
**Hébergeurs compatibles :** Hostinger, A2 Hosting, SiteGround, HostGator

**Avantages :**
- Interface cPanel familière
- Support Node.js intégré
- Base de données MySQL incluse
- Support client généralement bon

**Étapes :**

1. **Préparer le projet localement :**
   ```bash
   # Construire le frontend
   cd client
   npm install
   npm run build
   ```

2. **Créer les fichiers de configuration pour l'hébergeur :**

   Créez un fichier `.htaccess` à la racine du projet :
   ```apache
   # Redirection vers le serveur Node.js
   RewriteEngine On
   RewriteRule ^api/(.*)$ http://localhost:3001/api/$1 [P,L]
   
   # Servir les fichiers statiques du build React
   RewriteCond %{REQUEST_FILENAME} !-f
   RewriteCond %{REQUEST_FILENAME} !-d
   RewriteRule . /index.html [L]
   ```

3. **Structure des fichiers sur l'hébergeur :**
   ```
   public_html/
   ├── index.html (depuis client/build/index.html)
   ├── static/ (depuis client/build/static)
   ├── .htaccess
   ├── server/ (dossier backend)
   │   ├── index.js
   │   ├── package.json
   │   └── ...
   └── nodejs/ (si support Node.js)
   ```

4. **Configuration dans cPanel :**
   - Allez dans "Node.js Selector"
   - Créez une nouvelle application Node.js
   - Point d'entrée : `server/index.js`
   - Mode : Production
   - Port : 3001 (ou celui fourni par l'hébergeur)

5. **Variables d'environnement :**
   - Configurez les variables d'environnement dans l'interface Node.js Selector
   - Ou créez un fichier `.env` dans le dossier `server/`

---

### Option 2 : Hébergeurs PaaS (Platform as a Service)

#### A. Render.com (Gratuit avec limitations)

**Avantages :**
- Gratuit pour commencer
- Support Node.js natif
- Base de données PostgreSQL gratuite
- Déploiement automatique depuis GitHub

**Étapes :**

1. **Préparer le projet :**
   - Créez un compte sur [Render.com](https://render.com)
   - Connectez votre repository GitHub

2. **Créer un fichier `render.yaml` à la racine :**
   ```yaml
   services:
     - type: web
       name: agrikonbit-backend
       env: node
       plan: free
       buildCommand: cd server && npm install
       startCommand: cd server && npm start
       envVars:
         - key: NODE_ENV
           value: production
         - key: PORT
           value: 10000
         - key: DB_HOST
           fromDatabase:
             name: agrikonbit-db
             property: host
         - key: DB_NAME
           fromDatabase:
             name: agrikonbit-db
             property: database
         - key: DB_USER
           fromDatabase:
             name: agrikonbit-db
             property: user
         - key: DB_PASSWORD
           fromDatabase:
             name: agrikonbit-db
             property: password
   
     - type: web
       name: agrikonbit-frontend
       env: static
       buildCommand: cd client && npm install && npm run build
       staticPublishPath: ./client/build
   
   databases:
     - name: agrikonbit-db
       plan: free
       databaseName: agrikonbit
       user: agrikonbit_user
   ```

3. **Déployer :**
   - Push votre code sur GitHub
   - Render détectera automatiquement le fichier `render.yaml`
   - Configurez les variables d'environnement dans le dashboard

#### B. Railway.app

**Avantages :**
- Très simple à utiliser
- Support MySQL natif
- Déploiement en quelques clics

**Étapes :**

1. Créez un compte sur [Railway.app](https://railway.app)
2. Créez un nouveau projet depuis GitHub
3. Ajoutez un service MySQL
4. Ajoutez un service Web pour le backend
5. Ajoutez un service Web statique pour le frontend

#### C. Heroku (Payant maintenant, mais très fiable)

**Étapes :**

1. Installez Heroku CLI
2. Créez un `Procfile` à la racine :
   ```
   web: cd server && npm start
   ```
3. Déployez :
   ```bash
   heroku create agrikonbit-backend
   heroku addons:create heroku-postgresql:hobby-dev
   git push heroku main
   ```

---

### Option 3 : VPS (Virtual Private Server)

Si vous avez besoin de plus de contrôle, un VPS est la meilleure option.

**Hébergeurs VPS populaires :**
- DigitalOcean (à partir de 4$/mois)
- Linode (à partir de 5$/mois)
- Vultr (à partir de 2.50$/mois)
- OVH (à partir de 3€/mois)

**Configuration recommandée :**
- 1-2 GB RAM
- 1 vCPU
- 20-40 GB SSD
- Ubuntu 22.04 LTS

**Guide de déploiement VPS :** Voir `GUIDE_DEPLOIEMENT_VPS.md` (à créer si nécessaire)

---

## 📋 Checklist de Préparation

Avant de déployer, assurez-vous d'avoir :

- [ ] Construit le frontend (`npm run build` dans `client/`)
- [ ] Configuré toutes les variables d'environnement
- [ ] Testé la connexion à la base de données
- [ ] Migré la base de données
- [ ] Configuré les services externes (Stripe, PayPal, AWS S3, etc.)
- [ ] Mis à jour les URLs dans les fichiers de configuration
- [ ] Configuré le domaine et SSL/HTTPS

---

## 🔧 Configuration des Variables d'Environnement

Créez un fichier `.env` dans le dossier `server/` avec :

```env
# Server
PORT=3001
NODE_ENV=production

# Database (fourni par l'hébergeur)
DB_HOST=votre-host-db
DB_PORT=3306
DB_NAME=votre-nom-db
DB_USER=votre-user-db
DB_PASSWORD=votre-password-db

# JWT
JWT_SECRET=votre-secret-jwt-tres-securise
JWT_EXPIRES_IN=7d

# Frontend URL (votre domaine)
FRONTEND_URL=https://votre-domaine.com

# Services externes (à configurer)
STRIPE_SECRET_KEY=sk_live_...
STRIPE_PUBLISHABLE_KEY=pk_live_...
PAYPAL_CLIENT_ID=...
PAYPAL_CLIENT_SECRET=...
AWS_ACCESS_KEY_ID=...
AWS_SECRET_ACCESS_KEY=...
# etc.
```

---

## 🗄️ Migration de la Base de Données

1. **Exporter la base de données locale :**
   ```bash
   mysqldump -u root -p agrikonbit > agrikonbit_backup.sql
   ```

2. **Importer sur l'hébergeur :**
   - Via phpMyAdmin (si disponible)
   - Via MySQL CLI :
     ```bash
     mysql -h host -u user -p database_name < agrikonbit_backup.sql
     ```

3. **Exécuter les migrations :**
   ```bash
   cd server
   npm run migrate
   ```

---

## 🌐 Configuration du Domaine

1. **Pointage DNS :**
   - Créez un enregistrement A pointant vers l'IP de l'hébergeur
   - Ou créez un enregistrement CNAME si l'hébergeur le permet

2. **SSL/HTTPS :**
   - La plupart des hébergeurs modernes offrent Let's Encrypt gratuitement
   - Activez-le dans le panneau de contrôle

3. **Mise à jour des URLs :**
   - Mettez à jour `FRONTEND_URL` dans `.env`
   - Mettez à jour les callbacks OAuth (Google, etc.)

---

## 🚀 Scripts de Déploiement

### Script pour Build et Préparation

Créez un fichier `deploy-prepare.sh` :

```bash
#!/bin/bash

echo "🔨 Building frontend..."
cd client
npm install
npm run build
cd ..

echo "✅ Build completed!"
echo "📦 Ready to deploy"
```

### Script pour VPS (avec PM2)

```bash
#!/bin/bash

# Installer PM2
npm install -g pm2

# Démarrer le serveur
cd server
pm2 start index.js --name agrikonbit-backend
pm2 save
pm2 startup
```

---

## 🔍 Vérification Post-Déploiement

1. **Tester l'API :**
   ```bash
   curl https://votre-domaine.com/api/health
   ```

2. **Tester le frontend :**
   - Visitez votre domaine
   - Vérifiez que les pages se chargent
   - Testez la connexion

3. **Vérifier les logs :**
   - Consultez les logs de l'hébergeur
   - Vérifiez les erreurs dans la console du navigateur

---

## 🆘 Dépannage

### Problème : Le serveur ne démarre pas
- Vérifiez les logs de l'hébergeur
- Vérifiez que le port est correctement configuré
- Vérifiez les variables d'environnement

### Problème : Erreurs de connexion à la base de données
- Vérifiez les credentials
- Vérifiez que l'hébergeur autorise les connexions externes
- Vérifiez le firewall

### Problème : Les fichiers statiques ne se chargent pas
- Vérifiez que le build React est dans le bon dossier
- Vérifiez la configuration `.htaccess` (pour Apache)
- Vérifiez les permissions des fichiers

---

## 📚 Ressources Utiles

- [Documentation Render](https://render.com/docs)
- [Documentation Railway](https://docs.railway.app)
- [Documentation Heroku](https://devcenter.heroku.com)
- [Guide Node.js sur cPanel](https://docs.cpanel.net/knowledge-base/web-services/guide-to-the-node-js-selector/)

---

## 💡 Recommandation Finale

Pour un projet comme AgriKonbit, je recommande :

1. **Pour commencer (gratuit) :** Render.com ou Railway.app
2. **Pour la production (budget limité) :** VPS DigitalOcean ou OVH
3. **Pour la simplicité :** Hébergeur mutualisé avec support Node.js (Hostinger, A2 Hosting)

Choisissez selon votre budget, vos compétences techniques et vos besoins de performance.

