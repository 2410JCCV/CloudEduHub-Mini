<#
  Script alternativo para iniciar CloudEduHub-Mini
  Si start.ps1 no funciona, usa este
#>
$ErrorActionPreference = "Continue"
$here = $PSScriptRoot
if (-not $here) { $here = Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $here) { $here = Get-Location }

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  CloudEduHub-Mini - Iniciando..." -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Directorio: $here" -ForegroundColor Gray
Write-Host ""

# Verificar archivos necesarios
$serveGui = Join-Path $here "serve_gui.ps1"
$startBackend = Join-Path $here "start_backend_simple.ps1"
$startApi = Join-Path $here "start_api.ps1"

if (-not (Test-Path $serveGui)) {
    Write-Host "❌ No se encuentra serve_gui.ps1" -ForegroundColor Red
    exit 1
}

# Verificar procesos existentes
$guiPid = $null
$backendPid = $null

if (Test-Path "$here\server.pid") {
    $guiPid = Get-Content "$here\server.pid" -ErrorAction SilentlyContinue
    if ($guiPid) {
        $proc = Get-Process -Id $guiPid -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "⚠️  GUI ya está ejecutándose (PID: $guiPid)" -ForegroundColor Yellow
        }
    }
}

if (Test-Path "$here\backend.pid") {
    $backendPid = Get-Content "$here\backend.pid" -ErrorAction SilentlyContinue
    if ($backendPid) {
        $proc = Get-Process -Id $backendPid -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "⚠️  Backend ya está ejecutándose (PID: $backendPid)" -ForegroundColor Yellow
        }
    }
}

# Iniciar GUI
if (-not $guiPid -or -not (Get-Process -Id $guiPid -ErrorAction SilentlyContinue)) {
    Write-Host "🌐 Iniciando servidor GUI..." -ForegroundColor Green
    Push-Location $here
    try {
        & $serveGui
        Start-Sleep -Seconds 1
    } catch {
        Write-Host "❌ Error al iniciar GUI: $_" -ForegroundColor Red
    } finally {
        Pop-Location
    }
} else {
    Write-Host "✅ GUI ya está ejecutándose" -ForegroundColor Green
}

# Iniciar Backend
if (-not $backendPid -or -not (Get-Process -Id $backendPid -ErrorAction SilentlyContinue)) {
    Write-Host "🔧 Iniciando backend API..." -ForegroundColor Green
    Push-Location $here
    try {
        if (Test-Path $startBackend) {
            & $startBackend
        } elseif (Test-Path $startApi) {
            & $startApi
        } else {
            Write-Host "⚠️  No se encontró script de inicio del backend" -ForegroundColor Yellow
        }
        Start-Sleep -Seconds 3
    } catch {
        Write-Host "❌ Error al iniciar backend: $_" -ForegroundColor Red
    } finally {
        Pop-Location
    }
} else {
    Write-Host "✅ Backend ya está ejecutándose" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ✅ Aplicación iniciada" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📍 URLs disponibles:" -ForegroundColor Yellow
Write-Host "   GUI:    http://localhost:8000/" -ForegroundColor White
Write-Host "   API:    http://localhost:7071/api/" -ForegroundColor White
Write-Host "   Health: http://localhost:7071/api/health" -ForegroundColor White
Write-Host ""
Write-Host "💡 Para detener: .\stop.ps1 o cierra esta ventana" -ForegroundColor Cyan
Write-Host ""
