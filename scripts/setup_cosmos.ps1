<#
  Script para configurar Cosmos DB localmente
  Uso: .\setup_cosmos.ps1
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition
$backendPath = Join-Path $here "backend"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Configuración de Cosmos DB" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar Azure CLI
$az = Get-Command az -ErrorAction SilentlyContinue
if (-not $az) {
    Write-Host "❌ Azure CLI no encontrado. Instálalo desde: https://aka.ms/installazurecliwindows" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Azure CLI encontrado" -ForegroundColor Green
Write-Host ""

# Solicitar información
$resourceGroup = Read-Host "Nombre del Resource Group (ej: CloudEduHub-RG)"
$cosmosAccount = Read-Host "Nombre de la cuenta Cosmos DB (ej: cloudeduhub-cosmos)"
$location = Read-Host "Región (ej: eastus)" -Default "eastus"

Write-Host ""
Write-Host "Creando recursos en Azure..." -ForegroundColor Yellow

# Crear Resource Group si no existe
Write-Host "Verificando Resource Group..." -ForegroundColor Gray
$rgExists = az group exists --name $resourceGroup 2>&1
if ($rgExists -eq "false") {
    Write-Host "Creando Resource Group..." -ForegroundColor Gray
    az group create --name $resourceGroup --location $location
}

# Crear Cosmos DB Account
Write-Host "Creando cuenta de Cosmos DB..." -ForegroundColor Gray
az cosmosdb create `
    --name $cosmosAccount `
    --resource-group $resourceGroup `
    --default-consistency-level Session `
    --locations regionName=$location failoverPriority=0

# Obtener endpoint y key
Write-Host "Obteniendo credenciales..." -ForegroundColor Gray
$endpoint = az cosmosdb show --name $cosmosAccount --resource-group $resourceGroup --query documentEndpoint -o tsv
$key = az cosmosdb keys list --name $cosmosAccount --resource-group $resourceGroup --query primaryMasterKey -o tsv

Write-Host ""
Write-Host "✅ Cosmos DB creado exitosamente!" -ForegroundColor Green
Write-Host ""
Write-Host "Credenciales:" -ForegroundColor Cyan
Write-Host "  Endpoint: $endpoint" -ForegroundColor White
Write-Host "  Key: $key" -ForegroundColor White
Write-Host ""

# Actualizar local.settings.json
$settingsFile = Join-Path $backendPath "local.settings.json"
if (Test-Path $settingsFile) {
    Write-Host "Actualizando local.settings.json..." -ForegroundColor Yellow
    $settings = Get-Content $settingsFile | ConvertFrom-Json
    $settings.Values.COSMOS_DB_ENDPOINT = $endpoint
    $settings.Values.COSMOS_DB_KEY = $key
    $settings.Values.COSMOS_DB_DATABASE = "CloudEduHub"
    $settings | ConvertTo-Json -Depth 10 | Set-Content $settingsFile
    Write-Host "✅ local.settings.json actualizado" -ForegroundColor Green
} else {
    Write-Host "⚠️  No se encontró local.settings.json" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Próximos pasos:" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "1. Configura estos valores en GitHub Secrets:" -ForegroundColor White
Write-Host "   - COSMOS_DB_ENDPOINT: $endpoint" -ForegroundColor Gray
Write-Host "   - COSMOS_DB_KEY: $key" -ForegroundColor Gray
Write-Host "   - COSMOS_DB_DATABASE: CloudEduHub" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Para desarrollo local, las credenciales ya están en local.settings.json" -ForegroundColor White
Write-Host ""
Write-Host "3. Reinicia el backend para aplicar los cambios:" -ForegroundColor White
Write-Host "   .\stop.ps1" -ForegroundColor Gray
Write-Host "   .\start.ps1" -ForegroundColor Gray
Write-Host ""

