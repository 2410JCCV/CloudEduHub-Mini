<#
  Script de diagnóstico para verificar el estado del backend
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Diagnóstico del Backend" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar puertos
Write-Host "1. Verificando puertos..." -ForegroundColor Yellow
$port7071 = Test-NetConnection -ComputerName localhost -Port 7071 -InformationLevel Quiet -WarningAction SilentlyContinue
$port8001 = Test-NetConnection -ComputerName localhost -Port 8001 -InformationLevel Quiet -WarningAction SilentlyContinue

if ($port7071) {
    Write-Host "   ✅ Puerto 7071 (Backend Python) está activo" -ForegroundColor Green
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:7071/api/health" -TimeoutSec 2 -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Host "   ✅ Backend Python responde correctamente" -ForegroundColor Green
            $data = $response.Content | ConvertFrom-Json
            Write-Host "      Servicio: $($data.service)" -ForegroundColor Gray
        }
    } catch {
        Write-Host "   ⚠️  Puerto 7071 activo pero no responde a /api/health" -ForegroundColor Yellow
    }
} else {
    Write-Host "   ❌ Puerto 7071 (Backend Python) no está activo" -ForegroundColor Red
}

if ($port8001) {
    Write-Host "   ✅ Puerto 8001 (Backend Node.js) está activo" -ForegroundColor Green
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8001/api/health" -TimeoutSec 2 -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Host "   ✅ Backend Node.js responde correctamente" -ForegroundColor Green
            $data = $response.Content | ConvertFrom-Json
            Write-Host "      Servicio: $($data.service)" -ForegroundColor Gray
        }
    } catch {
        Write-Host "   ⚠️  Puerto 8001 activo pero no responde a /api/health" -ForegroundColor Yellow
    }
} else {
    Write-Host "   ❌ Puerto 8001 (Backend Node.js) no está activo" -ForegroundColor Red
}

Write-Host ""

# Verificar procesos
Write-Host "2. Verificando procesos..." -ForegroundColor Yellow
$backendPid = $null
if (Test-Path "$here\backend.pid") {
    $backendPid = Get-Content "$here\backend.pid" -ErrorAction SilentlyContinue
    if ($backendPid) {
        $proc = Get-Process -Id $backendPid -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "   ✅ Proceso backend encontrado (PID: $backendPid)" -ForegroundColor Green
            Write-Host "      Nombre: $($proc.ProcessName)" -ForegroundColor Gray
        } else {
            Write-Host "   ❌ PID $backendPid no existe (proceso terminado)" -ForegroundColor Red
        }
    }
} else {
    Write-Host "   ⚠️  No se encontró backend.pid" -ForegroundColor Yellow
}

$shimPid = $null
if (Test-Path "$here\azure_functions\server_api.pid") {
    $shimPid = Get-Content "$here\azure_functions\server_api.pid" -ErrorAction SilentlyContinue
    if ($shimPid) {
        $proc = Get-Process -Id $shimPid -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "   ✅ Proceso shim encontrado (PID: $shimPid)" -ForegroundColor Green
            Write-Host "      Nombre: $($proc.ProcessName)" -ForegroundColor Gray
        } else {
            Write-Host "   ❌ PID $shimPid no existe (proceso terminado)" -ForegroundColor Red
        }
    }
}

# Verificar func
Write-Host ""
Write-Host "3. Verificando Azure Functions Core Tools..." -ForegroundColor Yellow
$func = Get-Command func -ErrorAction SilentlyContinue
if ($func) {
    Write-Host "   ✅ func encontrado: $($func.Source)" -ForegroundColor Green
    $version = & func --version 2>&1
    Write-Host "      Versión: $version" -ForegroundColor Gray
} else {
    Write-Host "   ❌ func no encontrado en PATH" -ForegroundColor Red
}

# Verificar entorno virtual
Write-Host ""
Write-Host "4. Verificando entorno virtual..." -ForegroundColor Yellow
$venvPath = Join-Path $here "backend\venv"
if (Test-Path $venvPath) {
    Write-Host "   ✅ Entorno virtual encontrado" -ForegroundColor Green
    $pythonExe = Join-Path $venvPath "Scripts\python.exe"
    if (Test-Path $pythonExe) {
        $pythonVersion = & $pythonExe --version 2>&1
        Write-Host "      Python: $pythonVersion" -ForegroundColor Gray
    }
} else {
    Write-Host "   ❌ Entorno virtual no encontrado en backend\venv" -ForegroundColor Red
}

# Verificar Node.js
Write-Host ""
Write-Host "5. Verificando Node.js..." -ForegroundColor Yellow
$node = Get-Command node -ErrorAction SilentlyContinue
if ($node) {
    Write-Host "   ✅ Node.js encontrado: $($node.Source)" -ForegroundColor Green
    $nodeVersion = & node --version 2>&1
    Write-Host "      Versión: $nodeVersion" -ForegroundColor Gray
} else {
    Write-Host "   ❌ Node.js no encontrado" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Recomendaciones" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

if (-not $port7071 -and -not $port8001) {
    Write-Host "⚠️  Ningún backend está ejecutándose." -ForegroundColor Yellow
    Write-Host "   Ejecuta: .\start_api.ps1" -ForegroundColor White
} elseif ($port7071) {
    Write-Host "✅ Backend Python está activo en puerto 7071" -ForegroundColor Green
} elseif ($port8001) {
    Write-Host "✅ Backend Node.js está activo en puerto 8001" -ForegroundColor Green
}

Write-Host ""

