# Complete Deployment Script
# This script prepares and deploys the frontend app

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Frontend Deployment to Azure App Service" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$ResourceGroup = "rg-wsp-testing"
$WebAppName = "front-end-wsp"

# Step 1: Build
Write-Host "[1/6] Building React application..." -ForegroundColor Green
npm run build
if ($LASTEXITCODE -ne 0) { exit 1 }

# Step 2: Prepare deployment folder
Write-Host "`n[2/6] Preparing deployment folder..." -ForegroundColor Green
$deployFolder = "final-deploy"
if (Test-Path $deployFolder) {
    Remove-Item -Path $deployFolder -Recurse -Force
}
New-Item -ItemType Directory -Path $deployFolder | Out-Null

# Copy files
Copy-Item -Path "build" -Destination "$deployFolder\build" -Recurse
Copy-Item -Path "server.js" -Destination "$deployFolder\server.js"

# Create proper package.json
@"
{
  "name": "wsp-frontend",
  "version": "1.0.0",
  "description": "Frontend React Application",
  "main": "server.js",
  "scripts": {
    "start": "node server.js"
  },
  "dependencies": {
    "express": "^4.18.2"
  },
  "engines": {
    "node": ">=20.0.0"
  }
}
"@ | Out-File -FilePath "$deployFolder\package.json" -Encoding UTF8

# Step 3: Install dependencies
Write-Host "`n[3/6] Installing production dependencies..." -ForegroundColor Green
Push-Location $deployFolder
npm install --production
Pop-Location

# Step 4: Create zip
Write-Host "`n[4/6] Creating deployment package..." -ForegroundColor Green
python -c @"
import zipfile
import os
from pathlib import Path

def zipdir(path, ziph):
    for root, dirs, files in os.walk(path):
        for file in files:
            file_path = os.path.join(root, file)
            arcname = os.path.relpath(file_path, path)
            ziph.write(file_path, arcname)

zip_name = 'final-deploy.zip'
if os.path.exists(zip_name):
    os.remove(zip_name)

with zipfile.ZipFile(zip_name, 'w', zipfile.ZIP_DEFLATED) as zipf:
    zipdir('final-deploy', zipf)

size = os.path.getsize(zip_name) / (1024 * 1024)
print(f'Package created: {size:.2f} MB')
"@

# Step 5: Configure App Service
Write-Host "`n[5/6] Configuring App Service..." -ForegroundColor Green
az webapp config set --resource-group $ResourceGroup --name $WebAppName --startup-file "node server.js" --output none
az webapp config appsettings delete --resource-group $ResourceGroup --name $WebAppName --setting-names SCM_DO_BUILD_DURING_DEPLOYMENT ENABLE_ORYX_BUILD --output none

# Step 6: Deploy
Write-Host "`n[6/6] Deploying to Azure..." -ForegroundColor Green
Write-Host "This may take a few moments...`n" -ForegroundColor Yellow

az webapp deployment source config-zip `
    --resource-group $ResourceGroup `
    --name $WebAppName `
    --src final-deploy.zip

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "Deployment Successful!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "`nApp URL: https://$WebAppName.azurewebsites.net" -ForegroundColor Cyan
    Write-Host "`nOpening in browser..." -ForegroundColor Cyan
    Start-Sleep -Seconds 5
    Start-Process "https://$WebAppName.azurewebsites.net"
} else {
    Write-Host "`n========================================" -ForegroundColor Red
    Write-Host "Deployment Failed" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host "`nView logs: az webapp log tail --resource-group $ResourceGroup --name $WebAppName" -ForegroundColor Yellow
}

# Cleanup
Write-Host "`nCleaning up..." -ForegroundColor Cyan
Remove-Item -Path $deployFolder -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "final-deploy.zip" -Force -ErrorAction SilentlyContinue
