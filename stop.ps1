<#
  Script de acceso rápido - Redirige a scripts/stop.ps1
#>
$scriptPath = Join-Path $PSScriptRoot "scripts\stop.ps1"
if (Test-Path $scriptPath) {
    & $scriptPath
} else {
    Write-Host "Error: No se encontró scripts\stop.ps1" -ForegroundColor Red
}
