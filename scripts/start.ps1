# Script principal para iniciar CloudEduHub-Mini
$ErrorActionPreference = "Continue"
$here = $PSScriptRoot
$root = Split-Path -Parent $here
$tempPath = Join-Path $root "temp"

if (-not $here) {
    $here = Split-Path -Parent $MyInvocation.MyCommand.Path
    $root = Split-Path -Parent $here
    $tempPath = Join-Path $root "temp"
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  CloudEduHub-Mini - Iniciando..." -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar procesos existentes
$guiPid = $null
$backendPid = $null

if (Test-Path "$tempPath\server.pid") {
    $guiPid = Get-Content "$tempPath\server.pid" -ErrorAction SilentlyContinue
    if ($guiPid) {
        $proc = Get-Process -Id $guiPid -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "GUI ya esta ejecutandose (PID: $guiPid)" -ForegroundColor Yellow
        }
    }
}

if (Test-Path "$tempPath\backend.pid") {
    $backendPid = Get-Content "$tempPath\backend.pid" -ErrorAction SilentlyContinue
    if ($backendPid) {
        $proc = Get-Process -Id $backendPid -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "Backend ya esta ejecutandose (PID: $backendPid)" -ForegroundColor Yellow
        }
    }
}

# Iniciar GUI
$guiRunning = $false
if ($guiPid) {
    $guiProc = Get-Process -Id $guiPid -ErrorAction SilentlyContinue
    if ($guiProc) {
        $guiRunning = $true
    }
}

if (-not $guiRunning) {
    Write-Host "Iniciando servidor GUI..." -ForegroundColor Green
    & "$here\serve_gui.ps1"
    Start-Sleep -Seconds 1
} else {
    Write-Host "GUI ya esta ejecutandose" -ForegroundColor Green
}

# Iniciar Backend
$backendRunning = $false
if ($backendPid) {
    $backendProc = Get-Process -Id $backendPid -ErrorAction SilentlyContinue
    if ($backendProc) {
        $backendRunning = $true
    }
}

if (-not $backendRunning) {
    Write-Host "Iniciando backend API..." -ForegroundColor Green
    $backendScript = $null
    if (Test-Path "$here\start_backend_simple.ps1") {
        $backendScript = "$here\start_backend_simple.ps1"
    }
    if (-not $backendScript -and (Test-Path "$here\start_api.ps1")) {
        $backendScript = "$here\start_api.ps1"
    }
    if ($backendScript) {
        & $backendScript
    }
    Start-Sleep -Seconds 3
} else {
    Write-Host "Backend ya esta ejecutandose" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Aplicacion iniciada correctamente" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "URLs disponibles:" -ForegroundColor Yellow
Write-Host "   GUI:    http://localhost:8000/" -ForegroundColor White
Write-Host "   API:    http://localhost:7071/api/" -ForegroundColor White
Write-Host "   Health: http://localhost:7071/api/health" -ForegroundColor White
Write-Host ""
Write-Host "Para detener: .\scripts\stop.ps1" -ForegroundColor Cyan
Write-Host ""
