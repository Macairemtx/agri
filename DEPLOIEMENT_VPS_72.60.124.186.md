# 🚀 Guide de déploiement AgriKonbit sur VPS

**Serveur:** `root@72.60.124.186`  
**Date:** $(date)

---

## 📋 Prérequis

- Accès SSH au serveur `root@72.60.124.186`
- Le projet AgriKonbit sur votre machine locale
- Un terminal avec accès SSH

---

## ⚡ Méthode rapide (Recommandée)

### Étape 1: Uploader le script d'installation

Depuis votre machine locale, dans le dossier du projet:

```bash
# Uploader le script d'installation
scp deploy-vps.sh root@72.60.124.186:/root/

# Se connecter au serveur
ssh root@72.60.124.186
```

### Étape 2: Exécuter le script d'installation

Sur le serveur:

```bash
# Rendre le script exécutable
chmod +x /root/deploy-vps.sh

# Exécuter le script
/root/deploy-vps.sh
```

Le script va:
- ✅ Installer Node.js 18.x, MySQL, Nginx, PM2
- ✅ Créer la base de données
- ✅ Configurer Nginx
- ✅ Préparer l'environnement

### Étape 3: Uploader le projet

**Option A: Utiliser rsync (Recommandé - exclut node_modules)**

Depuis votre machine locale:

```bash
rsync -avz --exclude 'node_modules' \
           --exclude '.git' \
           --exclude 'client/node_modules' \
           --exclude 'server/node_modules' \
           --exclude 'contracts/node_modules' \
           --exclude '*.log' \
           ./ root@72.60.124.186:/var/www/agrikonbit/
```

**Option B: Utiliser scp**

```bash
scp -r . root@72.60.124.186:/var/www/agrikonbit/
```

**Option C: Utiliser git (si le projet est sur GitHub)**

Sur le serveur:

```bash
cd /var/www
git clone VOTRE_REPO_URL agrikonbit
cd agrikonbit
```

### Étape 4: Finaliser l'installation

Sur le serveur:

```bash
cd /var/www/agrikonbit

# Installer les dépendances
npm install
cd server && npm install && cd ..
cd client && npm install && cd ..

# Vérifier/créer le fichier .env
cd server
nano .env  # Éditer avec vos valeurs
```

**Configuration minimale du .env:**

```env
PORT=5000
NODE_ENV=production

DB_HOST=localhost
DB_PORT=3306
DB_NAME=agrikonbit
DB_USER=agrikonbit
DB_PASSWORD=VOTRE_MOT_DE_PASSE

JWT_SECRET=VOTRE_SECRET_JWT_LONG_ET_SECURISE
JWT_EXPIRES_IN=7d

FRONTEND_URL=http://72.60.124.186
```

### Étape 5: Exécuter les migrations et build

```bash
cd /var/www/agrikonbit

# Migrations
cd server
npm run migrate
cd ..

# Build du frontend
cd client
npm run build
cd ..
```

### Étape 6: Démarrer l'application

```bash
cd /var/www/agrikonbit

# Démarrer avec PM2
pm2 start ecosystem.config.js
pm2 save
pm2 startup  # Suivre les instructions

# Vérifier le statut
pm2 status
pm2 logs agrikonbit-api
```

---

## 🔧 Méthode manuelle (Si le script ne fonctionne pas)

### 1. Connexion au serveur

```bash
ssh root@72.60.124.186
```

### 2. Mise à jour du système

**Pour Ubuntu/Debian:**
```bash
apt update && apt upgrade -y
apt install -y curl wget git build-essential
```

**Pour CentOS/RHEL:**
```bash
yum update -y
yum install -y curl wget git gcc gcc-c++ make
```

### 3. Installation de Node.js 18.x

**Ubuntu/Debian:**
```bash
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt install -y nodejs
```

**CentOS/RHEL:**
```bash
curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
yum install -y nodejs
```

### 4. Installation de PM2

```bash
npm install -g pm2
```

### 5. Installation de MySQL

**Ubuntu/Debian:**
```bash
apt install -y mysql-server
systemctl start mysql
systemctl enable mysql
```

**CentOS/RHEL:**
```bash
yum install -y mariadb-server
systemctl start mariadb
systemctl enable mariadb
```

### 6. Configuration de la base de données

```bash
mysql -u root -p << EOF
CREATE DATABASE IF NOT EXISTS agrikonbit CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'agrikonbit'@'localhost' IDENTIFIED BY 'VOTRE_MOT_DE_PASSE_SECURISE';
GRANT ALL PRIVILEGES ON agrikonbit.* TO 'agrikonbit'@'localhost';
FLUSH PRIVILEGES;
EXIT;
EOF
```

### 7. Installation de Nginx

**Ubuntu/Debian:**
```bash
apt install -y nginx
systemctl start nginx
systemctl enable nginx
```

**CentOS/RHEL:**
```bash
yum install -y nginx
systemctl start nginx
systemctl enable nginx
```

### 8. Configuration Nginx

Créer le fichier `/etc/nginx/conf.d/agrikonbit.conf`:

```nginx
server {
    listen 80;
    server_name 72.60.124.186;
    client_max_body_size 50M;

    root /var/www/agrikonbit/client/build;

    location /static {
        alias /var/www/agrikonbit/client/build/static;
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    location /uploads {
        alias /var/www/agrikonbit/uploads;
        expires 7d;
        add_header Cache-Control "public";
    }

    location /api {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
        proxy_read_timeout 300s;
        proxy_connect_timeout 300s;
    }

    location /socket.io {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

Tester et recharger:
```bash
nginx -t
systemctl reload nginx
```

### 9. Configuration du firewall

**UFW (Ubuntu/Debian):**
```bash
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable
```

**Firewalld (CentOS/RHEL):**
```bash
firewall-cmd --permanent --add-service=ssh
firewall-cmd --permanent --add-service=http
firewall-cmd --permanent --add-service=https
firewall-cmd --reload
```

---

## ✅ Vérification

### Vérifier que tout fonctionne

```bash
# Vérifier PM2
pm2 status

# Vérifier les logs
pm2 logs agrikonbit-api

# Vérifier Nginx
systemctl status nginx

# Tester l'API localement
curl http://localhost:5000/api/health

# Tester depuis l'extérieur
curl http://72.60.124.186/api/health
```

### Accéder à l'application

- **Frontend:** http://72.60.124.186
- **API:** http://72.60.124.186/api
- **Health Check:** http://72.60.124.186/api/health

---

## 🔧 Commandes utiles

### Gestion de l'application

```bash
# Voir le statut
pm2 status

# Voir les logs en temps réel
pm2 logs agrikonbit-api

# Redémarrer l'application
pm2 restart agrikonbit-api

# Arrêter l'application
pm2 stop agrikonbit-api

# Voir les métriques
pm2 monit
```

### Gestion de Nginx

```bash
# Redémarrer Nginx
systemctl restart nginx

# Recharger la configuration
systemctl reload nginx

# Voir les logs d'erreur
tail -f /var/log/nginx/error.log

# Voir les logs d'accès
tail -f /var/log/nginx/access.log
```

### Gestion de la base de données

```bash
# Se connecter à MySQL
mysql -u agrikonbit -p agrikonbit

# Voir les bases de données
mysql -u root -p -e "SHOW DATABASES;"

# Backup de la base de données
mysqldump -u agrikonbit -p agrikonbit > backup_$(date +%Y%m%d).sql
```

---

## 🔒 Configuration SSL (Optionnel mais recommandé)

Si vous avez un nom de domaine pointant vers `72.60.124.186`:

```bash
# Installer Certbot
# Ubuntu/Debian
apt install -y certbot python3-certbot-nginx

# CentOS/RHEL
yum install -y certbot python3-certbot-nginx

# Obtenir le certificat SSL
certbot --nginx -d votre-domaine.com

# Renouvellement automatique
certbot renew --dry-run
```

---

## 🆘 Dépannage

### L'application ne démarre pas

```bash
# Vérifier les logs
pm2 logs agrikonbit-api --lines 50

# Vérifier que le port 5000 est libre
netstat -tulpn | grep 5000

# Vérifier le fichier .env
cat /var/www/agrikonbit/server/.env
```

### Erreur 502 Bad Gateway

```bash
# Vérifier que l'application tourne
pm2 status

# Vérifier les logs Nginx
tail -f /var/log/nginx/error.log

# Vérifier la connexion à l'API
curl http://localhost:5000/api/health
```

### Erreur de base de données

```bash
# Vérifier la connexion MySQL
mysql -u agrikonbit -p agrikonbit

# Vérifier que MySQL tourne
systemctl status mysql
# ou
systemctl status mariadb
```

### Problème de permissions

```bash
# Corriger les permissions des uploads
chown -R www-data:www-data /var/www/agrikonbit/uploads
# ou pour CentOS
chown -R nginx:nginx /var/www/agrikonbit/uploads

# Corriger les permissions du projet
chown -R www-data:www-data /var/www/agrikonbit
```

---

## 📝 Checklist finale

- [ ] Node.js 18.x installé
- [ ] MySQL installé et configuré
- [ ] Base de données `agrikonbit` créée
- [ ] Nginx installé et configuré
- [ ] PM2 installé
- [ ] Projet uploadé dans `/var/www/agrikonbit`
- [ ] Dépendances installées (`npm install` dans root, server, client)
- [ ] Fichier `.env` configuré dans `server/`
- [ ] Migrations exécutées
- [ ] Frontend buildé (`npm run build` dans `client/`)
- [ ] Application démarrée avec PM2
- [ ] Firewall configuré
- [ ] Application accessible sur http://72.60.124.186

---

## 🎉 C'est prêt !

Votre application AgriKonbit devrait maintenant être accessible sur **http://72.60.124.186**

Pour toute question ou problème, consultez les logs:
- Application: `pm2 logs agrikonbit-api`
- Nginx: `tail -f /var/log/nginx/error.log`

