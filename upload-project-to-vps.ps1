# Script PowerShell pour uploader le projet AgriKonbit sur le VPS
# Serveur: root@72.60.124.186

$VPS_IP = "72.60.124.186"
$VPS_USER = "root"
$PROJECT_DIR = "/var/www/agrikonbit"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Upload du projet AgriKonbit vers le VPS" -ForegroundColor Cyan
Write-Host "Serveur: ${VPS_USER}@${VPS_IP}" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier si scp est disponible (via Git Bash ou OpenSSH)
$scpPath = Get-Command scp -ErrorAction SilentlyContinue

if (-not $scpPath) {
    Write-Host "[ERREUR] scp n'est pas disponible." -ForegroundColor Red
    Write-Host ""
    Write-Host "Options:" -ForegroundColor Yellow
    Write-Host "1. Installer Git Bash (inclut scp)"
    Write-Host "2. Installer OpenSSH pour Windows"
    Write-Host "3. Utiliser WinSCP (interface graphique)"
    Write-Host "4. Utiliser FileZilla (SFTP)"
    Write-Host ""
    Write-Host "Pour installer OpenSSH:" -ForegroundColor Yellow
    Write-Host "  Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0"
    Write-Host ""
    pause
    exit 1
}

Write-Host "[INFO] Utilisation de scp..." -ForegroundColor Green
Write-Host "[ATTENTION] Cela peut prendre du temps" -ForegroundColor Yellow
Write-Host ""

# Créer une archive temporaire (optionnel - pour accélérer)
$tempArchive = $false
$useArchive = Read-Host "Créer une archive avant upload? (plus rapide) (o/n)"

if ($useArchive -eq "o" -or $useArchive -eq "O") {
    Write-Host "[INFO] Création de l'archive..." -ForegroundColor Green
    
    $archiveName = "agrikonbit-upload-$(Get-Date -Format 'yyyyMMdd-HHmmss').tar.gz"
    
    # Vérifier si tar est disponible (WSL ou Git Bash)
    $tarPath = Get-Command tar -ErrorAction SilentlyContinue
    
    if ($tarPath) {
        # Créer l'archive en excluant node_modules
        tar -czf $archiveName `
            --exclude='node_modules' `
            --exclude='.git' `
            --exclude='client/node_modules' `
            --exclude='server/node_modules' `
            --exclude='contracts/node_modules' `
            --exclude='*.log' `
            --exclude='.env' `
            .
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[INFO] Archive créée: $archiveName" -ForegroundColor Green
            $tempArchive = $true
        }
    } else {
        Write-Host "[WARN] tar n'est pas disponible, upload direct..." -ForegroundColor Yellow
    }
}

if ($tempArchive) {
    # Uploader l'archive
    Write-Host "[INFO] Upload de l'archive..." -ForegroundColor Green
    scp $archiveName ${VPS_USER}@${VPS_IP}:/tmp/
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[INFO] Extraction sur le serveur..." -ForegroundColor Green
        ssh ${VPS_USER}@${VPS_IP} "cd /var/www && tar -xzf /tmp/$archiveName -C agrikonbit --strip-components=1 && rm /tmp/$archiveName"
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[SUCCÈS] Upload terminé!" -ForegroundColor Green
            Remove-Item $archiveName -ErrorAction SilentlyContinue
            exit 0
        }
    }
    
    # Nettoyer en cas d'erreur
    Remove-Item $archiveName -ErrorAction SilentlyContinue
    Write-Host "[ERREUR] Upload de l'archive échoué, tentative directe..." -ForegroundColor Red
}

# Upload direct (fallback)
Write-Host "[INFO] Upload direct du projet..." -ForegroundColor Green
Write-Host "[ATTENTION] Cela peut prendre beaucoup de temps" -ForegroundColor Yellow
Write-Host ""

# Utiliser scp pour uploader
scp -r . ${VPS_USER}@${VPS_IP}:${PROJECT_DIR}/

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "[SUCCÈS] Upload terminé!" -ForegroundColor Green
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Prochaines étapes:" -ForegroundColor Cyan
    Write-Host "1. Se connecter: ssh ${VPS_USER}@${VPS_IP}" -ForegroundColor Yellow
    Write-Host "2. Aller dans: cd ${PROJECT_DIR}" -ForegroundColor Yellow
    Write-Host "3. Installer: npm install" -ForegroundColor Yellow
    Write-Host "4. Configurer: cd server && nano .env" -ForegroundColor Yellow
    Write-Host "5. Migrations: npm run migrate" -ForegroundColor Yellow
    Write-Host "6. Build: cd ../client && npm run build" -ForegroundColor Yellow
    Write-Host "7. Démarrer: pm2 start ecosystem.config.js" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Cyan
} else {
    Write-Host ""
    Write-Host "[ERREUR] Upload échoué." -ForegroundColor Red
    Write-Host ""
    Write-Host "Alternatives:" -ForegroundColor Yellow
    Write-Host "1. Utiliser WinSCP (interface graphique)"
    Write-Host "2. Utiliser FileZilla (SFTP)"
    Write-Host "3. Utiliser git clone sur le serveur"
    Write-Host "4. Utiliser WSL avec rsync"
}

pause

