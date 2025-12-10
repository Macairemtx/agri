# ⚡ Déploiement rapide sur VPS - Guide étape par étape

**Serveur:** `root@72.60.124.186`

---

## 🚀 Méthode la plus rapide (5 minutes)

### Sur votre machine Windows:

1. **Ouvrir PowerShell dans le dossier du projet**

2. **Uploader le script d'installation:**
   ```powershell
   scp deploy-vps.sh root@72.60.124.186:/root/
   ```

3. **Uploader le projet (méthode recommandée avec rsync via WSL ou Git Bash):**
   
   Si vous avez WSL ou Git Bash:
   ```bash
   bash upload-project-to-vps.sh
   ```
   
   Sinon, utilisez WinSCP ou FileZilla pour uploader le dossier du projet vers `/var/www/agrikonbit`

### Sur le serveur VPS:

1. **Se connecter:**
   ```bash
   ssh root@72.60.124.186
   ```

2. **Exécuter le script d'installation:**
   ```bash
   chmod +x /root/deploy-vps.sh
   /root/deploy-vps.sh
   ```
   
   Le script va vous demander:
   - Le mot de passe root MySQL (peut être vide)
   - Le mot de passe pour l'utilisateur MySQL `agrikonbit`
   - Si vous voulez générer un JWT_SECRET automatiquement

3. **Une fois le script terminé, uploader le projet si pas déjà fait:**
   
   Depuis votre machine (si pas encore fait):
   ```bash
   # Avec rsync (recommandé)
   rsync -avz --exclude 'node_modules' --exclude '.git' ./ root@72.60.124.186:/var/www/agrikonbit/
   ```

4. **Finaliser sur le serveur:**
   ```bash
   cd /var/www/agrikonbit
   
   # Installer les dépendances
   npm install
   cd server && npm install && cd ..
   cd client && npm install && cd ..
   
   # Vérifier le fichier .env (créé par le script)
   cd server
   nano .env  # Vérifier que tout est correct
   cd ..
   
   # Exécuter les migrations
   cd server
   npm run migrate
   cd ..
   
   # Build le frontend
   cd client
   npm run build
   cd ..
   
   # Démarrer l'application
   pm2 start ecosystem.config.js
   pm2 save
   ```

5. **Vérifier que tout fonctionne:**
   ```bash
   pm2 status
   pm2 logs agrikonbit-api
   ```

6. **Accéder à l'application:**
   - Ouvrir dans le navigateur: **http://72.60.124.186**

---

## 📋 Checklist rapide

- [ ] Script d'installation uploadé sur le serveur
- [ ] Script d'installation exécuté sur le serveur
- [ ] Projet uploadé dans `/var/www/agrikonbit`
- [ ] Dépendances installées (`npm install` dans root, server, client)
- [ ] Fichier `.env` configuré dans `server/`
- [ ] Migrations exécutées (`cd server && npm run migrate`)
- [ ] Frontend buildé (`cd client && npm run build`)
- [ ] Application démarrée avec PM2 (`pm2 start ecosystem.config.js`)
- [ ] Application accessible sur http://72.60.124.186

---

## 🔧 Commandes essentielles

```bash
# Voir le statut de l'application
pm2 status

# Voir les logs
pm2 logs agrikonbit-api

# Redémarrer l'application
pm2 restart agrikonbit-api

# Vérifier Nginx
systemctl status nginx

# Tester l'API
curl http://localhost:5000/api/health
```

---

## 🆘 Problèmes courants

### "Cannot find module"
→ Les dépendances ne sont pas installées. Exécutez `npm install` dans chaque dossier.

### "Port 5000 already in use"
→ Un autre processus utilise le port. Arrêtez-le ou changez le port dans `.env`.

### "502 Bad Gateway"
→ L'application ne tourne pas. Vérifiez avec `pm2 status` et redémarrez avec `pm2 restart agrikonbit-api`.

### "Database connection error"
→ Vérifiez les identifiants dans `server/.env` et que MySQL tourne: `systemctl status mysql`

---

## 📞 Support

Pour plus de détails, consultez `DEPLOIEMENT_VPS_72.60.124.186.md`

