<#
  Script de acceso rápido - Redirige a scripts/start.ps1
#>
$scriptPath = Join-Path $PSScriptRoot "scripts\start.ps1"
if (Test-Path $scriptPath) {
    & $scriptPath
} else {
    Write-Host "Error: No se encontró scripts\start.ps1" -ForegroundColor Red
    Write-Host "Asegúrate de ejecutar este script desde la raíz del proyecto." -ForegroundColor Yellow
}
