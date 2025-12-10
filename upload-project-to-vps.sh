#!/bin/bash

# Script pour uploader le projet AgriKonbit sur le VPS
# Serveur: root@72.60.124.186

VPS_IP="72.60.124.186"
VPS_USER="root"
PROJECT_DIR="/var/www/agrikonbit"

echo "========================================"
echo "Upload du projet AgriKonbit vers le VPS"
echo "Serveur: ${VPS_USER}@${VPS_IP}"
echo "========================================"
echo ""

# Vérifier si rsync est disponible
if command -v rsync &> /dev/null; then
    echo "[INFO] Utilisation de rsync (recommandé)..."
    echo ""
    
    rsync -avz --progress \
        --exclude 'node_modules' \
        --exclude '.git' \
        --exclude 'client/node_modules' \
        --exclude 'server/node_modules' \
        --exclude 'contracts/node_modules' \
        --exclude '*.log' \
        --exclude '.env' \
        --exclude '.DS_Store' \
        --exclude 'Thumbs.db' \
        ./ ${VPS_USER}@${VPS_IP}:${PROJECT_DIR}/
    
    if [ $? -eq 0 ]; then
        echo ""
        echo "[SUCCÈS] Upload terminé avec rsync!"
        exit 0
    else
        echo ""
        echo "[ERREUR] rsync a échoué, tentative avec scp..."
    fi
fi

# Fallback sur scp
if command -v scp &> /dev/null; then
    echo "[INFO] Utilisation de scp..."
    echo "[ATTENTION] Cela peut prendre du temps et inclure node_modules"
    echo ""
    
    scp -r . ${VPS_USER}@${VPS_IP}:${PROJECT_DIR}/
    
    if [ $? -eq 0 ]; then
        echo ""
        echo "[SUCCÈS] Upload terminé avec scp!"
        exit 0
    else
        echo ""
        echo "[ERREUR] Upload échoué."
        exit 1
    fi
else
    echo "[ERREUR] Ni rsync ni scp ne sont disponibles."
    echo ""
    echo "Veuillez installer rsync ou scp:"
    echo "  - Ubuntu/Debian: sudo apt install openssh-client rsync"
    echo "  - macOS: déjà installé"
    echo "  - Windows: utilisez Git Bash ou WSL"
    exit 1
fi

