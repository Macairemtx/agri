#!/bin/bash

# Script d'installation automatisé pour AgriKonbit sur VPS
# IP du serveur: 72.60.124.186

set -e  # Arrêter en cas d'erreur

echo "🚀 Démarrage de l'installation d'AgriKonbit sur le VPS..."

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Variables
VPS_IP="72.60.124.186"
PROJECT_DIR="/var/www/agrikonbit"
DB_NAME="agrikonbit"
DB_USER="agrikonbit"

# Fonction pour afficher les messages
info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Vérifier si on est root
if [ "$EUID" -ne 0 ]; then 
    error "Veuillez exécuter ce script en tant que root (utilisez: sudo su)"
    exit 1
fi

info "Mise à jour du système..."
if [ -f /etc/debian_version ]; then
    # Ubuntu/Debian
    apt update && apt upgrade -y
    apt install -y curl wget git build-essential
elif [ -f /etc/redhat-release ]; then
    # CentOS/RHEL
    yum update -y
    yum install -y curl wget git gcc gcc-c++ make
fi

info "Installation de Node.js 18.x..."
if [ -f /etc/debian_version ]; then
    curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
    apt install -y nodejs
elif [ -f /etc/redhat-release ]; then
    curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
    yum install -y nodejs
fi

info "Vérification de la version de Node.js..."
node --version
npm --version

info "Installation de PM2..."
npm install -g pm2

info "Installation de MySQL..."
if [ -f /etc/debian_version ]; then
    apt install -y mysql-server
    systemctl start mysql
    systemctl enable mysql
elif [ -f /etc/redhat-release ]; then
    yum install -y mariadb-server
    systemctl start mariadb
    systemctl enable mariadb
fi

info "Installation de Nginx..."
if [ -f /etc/debian_version ]; then
    apt install -y nginx
    systemctl start nginx
    systemctl enable nginx
elif [ -f /etc/redhat-release ]; then
    yum install -y nginx
    systemctl start nginx
    systemctl enable nginx
fi

info "Configuration de la base de données..."
read -sp "Entrez le mot de passe root MySQL (laissez vide si pas de mot de passe): " MYSQL_ROOT_PASS
echo ""
read -sp "Entrez le mot de passe pour l'utilisateur MySQL 'agrikonbit': " DB_PASSWORD
echo ""

# Créer la base de données et l'utilisateur
if [ -z "$MYSQL_ROOT_PASS" ]; then
    mysql -u root << EOF
CREATE DATABASE IF NOT EXISTS ${DB_NAME} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
EXIT;
EOF
else
    mysql -u root -p"${MYSQL_ROOT_PASS}" << EOF
CREATE DATABASE IF NOT EXISTS ${DB_NAME} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
EXIT;
EOF
fi

info "Base de données créée avec succès!"

info "Création du répertoire du projet..."
mkdir -p ${PROJECT_DIR}
mkdir -p ${PROJECT_DIR}/uploads
chown -R www-data:www-data ${PROJECT_DIR}/uploads || chown -R nginx:nginx ${PROJECT_DIR}/uploads

info "Le projet doit être uploadé dans ${PROJECT_DIR}"
warn "Options pour uploader le projet:"
echo "  1. Utiliser git clone (si le projet est sur GitHub/GitLab)"
echo "  2. Utiliser scp depuis votre machine locale:"
echo "     scp -r . root@${VPS_IP}:${PROJECT_DIR}"
echo "  3. Utiliser rsync:"
echo "     rsync -avz --exclude 'node_modules' --exclude '.git' ./ root@${VPS_IP}:${PROJECT_DIR}"

read -p "Appuyez sur Entrée une fois le projet uploadé dans ${PROJECT_DIR}..."

if [ ! -f "${PROJECT_DIR}/package.json" ]; then
    error "Le fichier package.json n'a pas été trouvé dans ${PROJECT_DIR}"
    error "Veuillez uploader le projet avant de continuer"
    exit 1
fi

info "Installation des dépendances..."
cd ${PROJECT_DIR}
npm install

if [ -d "server" ]; then
    info "Installation des dépendances du serveur..."
    cd server
    npm install
    cd ..
fi

if [ -d "client" ]; then
    info "Installation des dépendances du client..."
    cd client
    npm install
    cd ..
fi

info "Configuration du fichier .env..."
cd ${PROJECT_DIR}/server

if [ ! -f ".env" ]; then
    read -p "Générer un JWT_SECRET aléatoire? (o/n): " GENERATE_JWT
    if [ "$GENERATE_JWT" = "o" ] || [ "$GENERATE_JWT" = "O" ]; then
        JWT_SECRET=$(openssl rand -base64 32)
    else
        read -sp "Entrez votre JWT_SECRET: " JWT_SECRET
        echo ""
    fi

    cat > .env << EOF
# Server
PORT=5000
NODE_ENV=production

# Database
DB_HOST=localhost
DB_PORT=3306
DB_NAME=${DB_NAME}
DB_USER=${DB_USER}
DB_PASSWORD=${DB_PASSWORD}

# JWT
JWT_SECRET=${JWT_SECRET}
JWT_EXPIRES_IN=7d

# Frontend URL
FRONTEND_URL=http://${VPS_IP}

# AWS S3 (optionnel - à configurer plus tard)
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_REGION=us-east-1
S3_BUCKET=agrikonbit-uploads

# Email (optionnel - à configurer plus tard)
SMTP_HOST=
SMTP_PORT=587
SMTP_USER=
SMTP_PASS=

# Stripe (optionnel - à configurer plus tard)
STRIPE_SECRET_KEY=
STRIPE_PUBLISHABLE_KEY=

# PayPal (optionnel - à configurer plus tard)
PAYPAL_CLIENT_ID=
PAYPAL_CLIENT_SECRET=
PAYPAL_MODE=sandbox
EOF
    info "Fichier .env créé!"
else
    warn "Le fichier .env existe déjà. Vérifiez qu'il contient les bonnes valeurs."
fi

cd ${PROJECT_DIR}

info "Exécution des migrations de base de données..."
if [ -d "migrations" ]; then
    cd server
    npm run migrate || warn "Les migrations ont peut-être échoué. Vérifiez manuellement."
    cd ..
else
    warn "Aucun dossier migrations trouvé. Les migrations devront être exécutées manuellement."
fi

info "Build du frontend..."
if [ -d "client" ]; then
    cd client
    npm run build
    cd ..
    info "Build du frontend terminé!"
else
    warn "Aucun dossier client trouvé."
fi

info "Configuration de Nginx..."
cat > /etc/nginx/conf.d/agrikonbit.conf << EOF
server {
    listen 80;
    server_name ${VPS_IP};
    client_max_body_size 50M;

    # Dossier des fichiers statiques
    root ${PROJECT_DIR}/client/build;

    # Fichiers statiques avec cache
    location /static {
        alias ${PROJECT_DIR}/client/build/static;
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # Uploads
    location /uploads {
        alias ${PROJECT_DIR}/uploads;
        expires 7d;
        add_header Cache-Control "public";
    }

    # API - Proxy vers Node.js
    location /api {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_cache_bypass \$http_upgrade;
        proxy_read_timeout 300s;
        proxy_connect_timeout 300s;
    }

    # Socket.IO
    location /socket.io {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    }

    # Toutes les autres requêtes -> React
    location / {
        try_files \$uri \$uri/ /index.html;
    }
}
EOF

# Tester la configuration Nginx
nginx -t && info "Configuration Nginx valide!" || error "Erreur dans la configuration Nginx!"

# Recharger Nginx
systemctl reload nginx
info "Nginx rechargé!"

info "Configuration de PM2..."
cat > ${PROJECT_DIR}/ecosystem.config.js << EOF
module.exports = {
  apps: [{
    name: 'agrikonbit-api',
    script: './server/index.js',
    cwd: '${PROJECT_DIR}',
    instances: 1,
    exec_mode: 'fork',
    env: {
      NODE_ENV: 'production',
      PORT: 5000
    },
    error_file: '/var/log/pm2/agrikonbit-error.log',
    out_file: '/var/log/pm2/agrikonbit-out.log',
    log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
    merge_logs: true,
    autorestart: true,
    max_memory_restart: '1G'
  }]
};
EOF

# Créer le répertoire de logs PM2
mkdir -p /var/log/pm2

info "Démarrage de l'application avec PM2..."
cd ${PROJECT_DIR}
pm2 start ecosystem.config.js
pm2 save

# Configurer PM2 pour démarrer au boot
pm2 startup | tail -1 | bash || warn "La commande pm2 startup a échoué. Exécutez-la manuellement."

info "Configuration du firewall..."
if command -v ufw &> /dev/null; then
    ufw allow 22/tcp
    ufw allow 80/tcp
    ufw allow 443/tcp
    ufw --force enable
    info "Firewall UFW configuré!"
elif command -v firewall-cmd &> /dev/null; then
    firewall-cmd --permanent --add-service=ssh
    firewall-cmd --permanent --add-service=http
    firewall-cmd --permanent --add-service=https
    firewall-cmd --reload
    info "Firewall firewalld configuré!"
else
    warn "Aucun firewall détecté. Configurez-le manuellement."
fi

info "✅ Installation terminée!"
echo ""
echo "📋 Informations importantes:"
echo "   - Application accessible sur: http://${VPS_IP}"
echo "   - API backend: http://${VPS_IP}/api"
echo "   - Vérifier le statut: pm2 status"
echo "   - Voir les logs: pm2 logs agrikonbit-api"
echo "   - Redémarrer: pm2 restart agrikonbit-api"
echo ""
echo "🔧 Commandes utiles:"
echo "   - pm2 status                    # Voir le statut"
echo "   - pm2 logs agrikonbit-api      # Voir les logs"
echo "   - pm2 restart agrikonbit-api   # Redémarrer"
echo "   - systemctl status nginx       # Vérifier Nginx"
echo "   - tail -f /var/log/nginx/error.log  # Logs Nginx"
echo ""
warn "⚠️  N'oubliez pas de:"
echo "   1. Configurer les variables d'environnement optionnelles dans server/.env"
echo "   2. Configurer SSL avec Let's Encrypt si vous avez un domaine"
echo "   3. Vérifier que l'application fonctionne: curl http://localhost:5000/api/health"

