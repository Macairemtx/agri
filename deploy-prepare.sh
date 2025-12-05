#!/bin/bash

# Script de préparation pour le déploiement
# Usage: bash deploy-prepare.sh

set -e

echo "🚀 Préparation du déploiement AgriKonbit..."
echo ""

# Couleurs pour les messages
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Vérifier que Node.js est installé
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js n'est pas installé. Veuillez l'installer d'abord.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Node.js détecté: $(node --version)${NC}"
echo ""

# Installer les dépendances du backend
echo "📦 Installation des dépendances du backend..."
cd server
if [ ! -d "node_modules" ]; then
    npm install --production
else
    echo "   Dépendances déjà installées"
fi
cd ..

# Installer les dépendances du frontend
echo "📦 Installation des dépendances du frontend..."
cd client
if [ ! -d "node_modules" ]; then
    npm install
else
    echo "   Dépendances déjà installées"
fi

# Construire le frontend
echo "🔨 Construction du frontend..."
npm run build

if [ ! -d "build" ]; then
    echo -e "${RED}❌ Erreur: Le build n'a pas été créé${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Build créé avec succès${NC}"
cd ..

# Vérifier les fichiers de configuration
echo ""
echo "🔍 Vérification des fichiers de configuration..."

if [ ! -f "server/.env" ]; then
    echo -e "${YELLOW}⚠️  Attention: server/.env n'existe pas${NC}"
    echo "   Créez-le à partir de server/env.example"
fi

if [ ! -f ".htaccess" ]; then
    echo -e "${YELLOW}⚠️  Attention: .htaccess n'existe pas${NC}"
    echo "   Il sera nécessaire pour l'hébergement Apache"
fi

echo ""
echo -e "${GREEN}✅ Préparation terminée!${NC}"
echo ""
echo "📋 Prochaines étapes:"
echo "   1. Configurez server/.env avec vos variables d'environnement"
echo "   2. Exportez votre base de données locale"
echo "   3. Uploadez les fichiers sur votre hébergeur"
echo "   4. Importez la base de données"
echo "   5. Configurez Node.js dans cPanel (si applicable)"
echo ""
echo "📚 Consultez GUIDE_HEBERGEMENT_MUTUALISE.md pour plus de détails"

