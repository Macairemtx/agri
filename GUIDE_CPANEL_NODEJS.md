# Guide Déploiement sur cPanel avec Node.js

Ce guide vous explique comment déployer AgriKonbit sur un hébergeur mutualisé avec cPanel et support Node.js.

## 📋 Prérequis

- Hébergeur avec cPanel et Node.js Selector activé
- Accès FTP/SFTP ou File Manager
- Accès à phpMyAdmin pour la base de données
- Domaine configuré

## 🚀 Étapes de Déploiement

### Étape 1 : Préparer le Projet Localement

1. **Construire le frontend :**
   ```bash
   cd client
   npm install
   npm run build
   ```

2. **Vérifier que tout fonctionne :**
   ```bash
   # Testez localement
   npm start
   ```

### Étape 2 : Exporter la Base de Données

1. **Exporter depuis votre environnement local :**
   ```bash
   mysqldump -u root -p agrikonbit > agrikonbit_backup.sql
   ```

2. **Notez les informations de connexion** que vous obtiendrez de votre hébergeur

### Étape 3 : Uploader les Fichiers

**Structure recommandée sur l'hébergeur :**

```
public_html/
├── index.html (depuis client/build/index.html)
├── static/ (depuis client/build/static)
├── .htaccess
└── server/ (dossier backend)
    ├── index.js
    ├── package.json
    ├── .env
    ├── config/
    ├── routes/
    ├── middleware/
    └── ...
```

**Méthode 1 : Via File Manager (cPanel)**
1. Connectez-vous à cPanel
2. Ouvrez "File Manager"
3. Naviguez vers `public_html`
4. Uploadez les fichiers

**Méthode 2 : Via FTP/SFTP**
1. Utilisez FileZilla ou un client FTP similaire
2. Connectez-vous avec vos identifiants FTP
3. Uploadez les fichiers dans `public_html`

### Étape 4 : Configurer Node.js dans cPanel

1. **Accédez à Node.js Selector :**
   - Dans cPanel, cherchez "Node.js Selector" ou "Setup Node.js App"
   - Cliquez dessus

2. **Créer une nouvelle application :**
   - Cliquez sur "Create Application"
   - **Node.js Version :** Choisissez la dernière version LTS (18.x ou 20.x)
   - **Application Mode :** Production
   - **Application Root :** `public_html/server`
   - **Application URL :** `/api` (ou laissez vide pour utiliser un sous-domaine)
   - **Application Startup File :** `index.js`
   - Cliquez sur "Create"

3. **Noter les informations importantes :**
   - Le port assigné (ex: 3001, 3002, etc.)
   - L'URL de l'application Node.js

### Étape 5 : Configurer les Variables d'Environnement

1. **Dans Node.js Selector :**
   - Cliquez sur votre application
   - Allez dans l'onglet "Environment Variables" ou "Variables"
   - Ajoutez toutes les variables nécessaires :

   ```
   NODE_ENV=production
   PORT=3001 (ou le port fourni par cPanel)
   DB_HOST=localhost (ou l'host fourni par l'hébergeur)
   DB_PORT=3306
   DB_NAME=votre_nom_db
   DB_USER=votre_user_db
   DB_PASSWORD=votre_password_db
   JWT_SECRET=votre-secret-jwt-tres-securise
   JWT_EXPIRES_IN=7d
   FRONTEND_URL=https://votre-domaine.com
   STRIPE_SECRET_KEY=sk_live_...
   STRIPE_PUBLISHABLE_KEY=pk_live_...
   PAYPAL_CLIENT_ID=...
   PAYPAL_CLIENT_SECRET=...
   AWS_ACCESS_KEY_ID=...
   AWS_SECRET_ACCESS_KEY=...
   AWS_REGION=us-east-1
   S3_BUCKET=agrikonbit-uploads
   SMTP_HOST=smtp.gmail.com
   SMTP_PORT=587
   SMTP_USER=votre-email@gmail.com
   SMTP_PASS=votre-app-password
   ```

2. **Ou créez un fichier `.env` dans `server/` :**
   - Via File Manager, créez `public_html/server/.env`
   - Ajoutez toutes les variables ci-dessus

### Étape 6 : Installer les Dépendances Node.js

1. **Dans Node.js Selector :**
   - Cliquez sur votre application
   - Allez dans l'onglet "NPM Install"
   - Cliquez sur "Run NPM Install"
   - Attendez que l'installation se termine

2. **Ou via SSH (si disponible) :**
   ```bash
   cd ~/public_html/server
   npm install --production
   ```

### Étape 7 : Importer la Base de Données

1. **Via phpMyAdmin :**
   - Dans cPanel, ouvrez "phpMyAdmin"
   - Sélectionnez votre base de données
   - Cliquez sur l'onglet "Importer"
   - Choisissez le fichier `agrikonbit_backup.sql`
   - Cliquez sur "Exécuter"

2. **Vérifier les tables :**
   - Assurez-vous que toutes les tables sont présentes
   - Vérifiez les permissions de l'utilisateur de la base de données

### Étape 8 : Configurer .htaccess

1. **Créer/modifier `.htaccess` dans `public_html/` :**
   - Ouvrez File Manager
   - Créez ou modifiez `.htaccess`
   - Ajoutez le contenu suivant (en remplaçant le port par celui de votre app Node.js) :

   ```apache
   RewriteEngine On
   
   # Rediriger les requêtes API vers Node.js
   RewriteCond %{REQUEST_URI} ^/api/(.*)$
   RewriteRule ^api/(.*)$ http://localhost:3001/api/$1 [P,L]
   
   # Servir les fichiers statiques React
   RewriteCond %{REQUEST_FILENAME} !-f
   RewriteCond %{REQUEST_FILENAME} !-d
   RewriteRule . /index.html [L]
   ```

   **Important :** Remplacez `3001` par le port réel de votre application Node.js

### Étape 9 : Démarrer l'Application

1. **Dans Node.js Selector :**
   - Cliquez sur votre application
   - Cliquez sur "Restart App"
   - Vérifiez les logs pour voir si tout démarre correctement

2. **Vérifier les logs :**
   - Dans Node.js Selector, cliquez sur "View Logs"
   - Vérifiez qu'il n'y a pas d'erreurs

### Étape 10 : Tester l'Application

1. **Tester l'API :**
   ```
   https://votre-domaine.com/api/health
   ```
   Devrait retourner : `{"status":"ok"}`

2. **Tester le frontend :**
   ```
   https://votre-domaine.com
   ```
   Le site devrait se charger

3. **Tester la connexion :**
   - Essayez de vous connecter
   - Vérifiez la console du navigateur pour les erreurs

## 🔧 Configuration SSL/HTTPS

1. **Dans cPanel :**
   - Cherchez "SSL/TLS Status" ou "Let's Encrypt"
   - Installez un certificat SSL pour votre domaine
   - Forcez HTTPS (redirection HTTP vers HTTPS)

2. **Mettre à jour les variables d'environnement :**
   - Assurez-vous que `FRONTEND_URL` utilise `https://`

## 🐛 Dépannage

### L'application Node.js ne démarre pas

1. **Vérifier les logs :**
   - Node.js Selector > View Logs
   - Cherchez les erreurs

2. **Vérifier les permissions :**
   - Les fichiers doivent être lisibles
   - Le dossier `server/` doit avoir les bonnes permissions

3. **Vérifier le port :**
   - Assurez-vous que le port dans `.env` correspond à celui de cPanel

### Erreurs de connexion à la base de données

1. **Vérifier les credentials :**
   - Vérifiez que `DB_HOST`, `DB_USER`, `DB_PASSWORD` sont corrects
   - Certains hébergeurs utilisent `localhost` ou une IP spécifique

2. **Vérifier les permissions :**
   - L'utilisateur de la base de données doit avoir tous les droits

### Les fichiers statiques ne se chargent pas

1. **Vérifier le build :**
   - Assurez-vous que `client/build` contient les fichiers
   - Vérifiez que `index.html` est dans `public_html/`

2. **Vérifier .htaccess :**
   - Assurez-vous que les règles de réécriture sont correctes

### Erreur 502 Bad Gateway

1. **Vérifier que Node.js est démarré :**
   - Dans Node.js Selector, vérifiez que l'app est "Running"
   - Redémarrez l'application si nécessaire

2. **Vérifier le proxy :**
   - Vérifiez que `.htaccess` redirige correctement vers le bon port

## 📝 Checklist Finale

- [ ] Frontend construit et uploadé
- [ ] Backend uploadé dans `server/`
- [ ] Application Node.js créée dans cPanel
- [ ] Variables d'environnement configurées
- [ ] Dépendances installées
- [ ] Base de données importée
- [ ] `.htaccess` configuré avec le bon port
- [ ] Application Node.js démarrée
- [ ] SSL/HTTPS configuré
- [ ] Tests effectués (API, frontend, connexion)

## 🔗 Ressources

- [Documentation cPanel Node.js](https://docs.cpanel.net/knowledge-base/web-services/guide-to-the-node-js-selector/)
- Support de votre hébergeur (généralement très réactif pour les problèmes de configuration)

## 💡 Conseils

1. **Sauvegardes régulières :**
   - Sauvegardez régulièrement votre base de données
   - Sauvegardez vos fichiers

2. **Monitoring :**
   - Surveillez les logs régulièrement
   - Configurez des alertes si possible

3. **Performance :**
   - Activez la mise en cache si disponible
   - Optimisez les images avant upload

4. **Sécurité :**
   - Utilisez des mots de passe forts
   - Gardez les dépendances à jour
   - Activez le firewall si disponible

