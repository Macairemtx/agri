@echo off
REM Script Windows pour uploader le projet sur le VPS
REM Utilise rsync via WSL ou Git Bash

echo ========================================
echo Upload du projet AgriKonbit vers le VPS
echo Serveur: root@72.60.124.186
echo ========================================
echo.

REM Vérifier si rsync est disponible (via WSL ou Git Bash)
where rsync >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] rsync n'est pas disponible.
    echo.
    echo Options:
    echo 1. Utiliser WSL (Windows Subsystem for Linux)
    echo 2. Utiliser Git Bash
    echo 3. Utiliser scp (inclus dans le script)
    echo.
    goto :scp_method
)

echo [INFO] Utilisation de rsync...
echo.

rsync -avz --exclude 'node_modules' ^
           --exclude '.git' ^
           --exclude 'client/node_modules' ^
           --exclude 'server/node_modules' ^
           --exclude 'contracts/node_modules' ^
           --exclude '*.log' ^
           --exclude '.env' ^
           ./ root@72.60.124.186:/var/www/agrikonbit/

if %ERRORLEVEL% EQU 0 (
    echo.
    echo [SUCCES] Upload termine avec rsync!
    goto :end
) else (
    echo.
    echo [ERREUR] rsync a echoue, tentative avec scp...
    goto :scp_method
)

:scp_method
echo.
echo [INFO] Utilisation de scp...
echo [ATTENTION] Cela peut prendre du temps et inclure node_modules
echo.

REM Vérifier si scp est disponible
where scp >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] scp n'est pas disponible.
    echo.
    echo Veuillez installer:
    echo - Git Bash (inclut scp)
    echo - Ou utiliser WinSCP (interface graphique)
    echo - Ou utiliser WSL
    pause
    exit /b 1
)

scp -r . root@72.60.124.186:/var/www/agrikonbit/

if %ERRORLEVEL% EQU 0 (
    echo.
    echo [SUCCES] Upload termine avec scp!
) else (
    echo.
    echo [ERREUR] Upload echoue.
    echo.
    echo Alternatives:
    echo 1. Utiliser WinSCP (interface graphique)
    echo 2. Utiliser FileZilla (SFTP)
    echo 3. Utiliser git clone sur le serveur
    pause
    exit /b 1
)

:end
echo.
echo ========================================
echo Prochaines etapes:
echo 1. Se connecter au serveur: ssh root@72.60.124.186
echo 2. Aller dans: cd /var/www/agrikonbit
echo 3. Installer les dependances: npm install
echo 4. Configurer .env dans server/
echo 5. Executer les migrations
echo 6. Build le frontend: cd client ^&^& npm run build
echo 7. Demarrer avec PM2: pm2 start ecosystem.config.js
echo ========================================
echo.
pause

