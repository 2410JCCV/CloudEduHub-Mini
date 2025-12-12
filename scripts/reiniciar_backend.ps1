<#
  Script para reiniciar el backend completamente
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition

Write-Host "🛑 Deteniendo backend..." -ForegroundColor Yellow

# Detener procesos existentes
if (Test-Path "$here\backend.pid") {
    $pid = Get-Content "$here\backend.pid" -ErrorAction SilentlyContinue
    if ($pid) {
        try {
            Stop-Process -Id $pid -Force -ErrorAction SilentlyContinue
            Write-Host "✅ Proceso $pid detenido" -ForegroundColor Green
        } catch {
            Write-Host "⚠️  No se pudo detener el proceso $pid" -ForegroundColor Yellow
        }
    }
}

# Detener procesos de func
Get-Process | Where-Object {$_.ProcessName -like "*func*"} | ForEach-Object {
    try {
        Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
        Write-Host "✅ Proceso func $($_.Id) detenido" -ForegroundColor Green
    } catch {
        Write-Host "⚠️  No se pudo detener func $($_.Id)" -ForegroundColor Yellow
    }
}

Start-Sleep -Seconds 2

Write-Host ""
Write-Host "🚀 Iniciando backend..." -ForegroundColor Cyan
Write-Host ""

& "$here\start_backend_simple.ps1"

Write-Host ""
Write-Host "⏳ Esperando 15 segundos para que el backend se inicie completamente..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

Write-Host ""
Write-Host "🔍 Verificando estado del backend..." -ForegroundColor Cyan

try {
    $response = Invoke-WebRequest -Uri "http://localhost:7071/api/health" -TimeoutSec 5 -UseBasicParsing
    if ($response.StatusCode -eq 200) {
        Write-Host "✅ ¡Backend está funcionando correctamente!" -ForegroundColor Green
        $data = $response.Content | ConvertFrom-Json
        Write-Host "   Servicio: $($data.service)" -ForegroundColor Gray
        Write-Host "   Estado: $($data.status)" -ForegroundColor Gray
    }
} catch {
    Write-Host "❌ El backend no está respondiendo" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "💡 Revisa la ventana de PowerShell donde se ejecuta func start" -ForegroundColor Yellow
    Write-Host "   para ver si hay errores." -ForegroundColor Yellow
}

