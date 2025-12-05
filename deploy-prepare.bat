@echo off
REM Script de préparation pour le déploiement (Windows)
REM Usage: deploy-prepare.bat

echo 🚀 Préparation du déploiement AgriKonbit...
echo.

REM Vérifier que Node.js est installé
where node >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ❌ Node.js n'est pas installé. Veuillez l'installer d'abord.
    exit /b 1
)

echo ✅ Node.js détecté
node --version
echo.

REM Installer les dépendances du backend
echo 📦 Installation des dépendances du backend...
cd server
if not exist "node_modules" (
    call npm install --production
) else (
    echo    Dépendances déjà installées
)
cd ..

REM Installer les dépendances du frontend
echo 📦 Installation des dépendances du frontend...
cd client
if not exist "node_modules" (
    call npm install
) else (
    echo    Dépendances déjà installées
)

REM Construire le frontend
echo 🔨 Construction du frontend...
call npm run build

if not exist "build" (
    echo ❌ Erreur: Le build n'a pas été créé
    exit /b 1
)

echo ✅ Build créé avec succès
cd ..

REM Vérifier les fichiers de configuration
echo.
echo 🔍 Vérification des fichiers de configuration...

if not exist "server\.env" (
    echo ⚠️  Attention: server\.env n'existe pas
    echo    Créez-le à partir de server\env.example
)

if not exist ".htaccess" (
    echo ⚠️  Attention: .htaccess n'existe pas
    echo    Il sera nécessaire pour l'hébergement Apache
)

echo.
echo ✅ Préparation terminée!
echo.
echo 📋 Prochaines étapes:
echo    1. Configurez server\.env avec vos variables d'environnement
echo    2. Exportez votre base de données locale
echo    3. Uploadez les fichiers sur votre hébergeur
echo    4. Importez la base de données
echo    5. Configurez Node.js dans cPanel (si applicable)
echo.
echo 📚 Consultez GUIDE_HEBERGEMENT_MUTUALISE.md pour plus de détails

pause

