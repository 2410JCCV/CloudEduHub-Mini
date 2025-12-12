<#
  Script para detener todos los servicios de CloudEduHub-Mini
  Uso: .\stop.ps1
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition

Write-Host "Deteniendo servicios de CloudEduHub-Mini..." -ForegroundColor Yellow
Write-Host ""

# Detener GUI
if (Test-Path "$here\server.pid") {
    $pid = Get-Content "$here\server.pid" -ErrorAction SilentlyContinue
    if ($pid) {
        $proc = Get-Process -Id $pid -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "Deteniendo GUI (PID: $pid)..." -ForegroundColor Yellow
            Stop-Process -Id $pid -Force
            Write-Host "✅ GUI detenida" -ForegroundColor Green
        }
        Remove-Item "$here\server.pid" -Force -ErrorAction SilentlyContinue
    }
}

# Detener Backend
if (Test-Path "$here\backend.pid") {
    $pid = Get-Content "$here\backend.pid" -ErrorAction SilentlyContinue
    if ($pid) {
        $proc = Get-Process -Id $pid -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "Deteniendo Backend (PID: $pid)..." -ForegroundColor Yellow
            Stop-Process -Id $pid -Force
            Write-Host "✅ Backend detenido" -ForegroundColor Green
        }
        Remove-Item "$here\backend.pid" -Force -ErrorAction SilentlyContinue
    }
}

# Detener API shim (si existe)
if (Test-Path "$here\azure_functions\server_api.pid") {
    $pid = Get-Content "$here\azure_functions\server_api.pid" -ErrorAction SilentlyContinue
    if ($pid) {
        $proc = Get-Process -Id $pid -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "Deteniendo API shim (PID: $pid)..." -ForegroundColor Yellow
            Stop-Process -Id $pid -Force
            Write-Host "✅ API shim detenida" -ForegroundColor Green
        }
        Remove-Item "$here\azure_functions\server_api.pid" -Force -ErrorAction SilentlyContinue
    }
}

# Detener servidor PowerShell job (si existe)
if (Test-Path "$here\server.jobid") {
    $jobId = Get-Content "$here\server.jobid" -ErrorAction SilentlyContinue
    if ($jobId) {
        $job = Get-Job -Id $jobId -ErrorAction SilentlyContinue
        if ($job) {
            Write-Host "Deteniendo servidor PowerShell (JobId: $jobId)..." -ForegroundColor Yellow
            Stop-Job -Id $jobId
            Remove-Job -Id $jobId
            Write-Host "✅ Servidor PowerShell detenido" -ForegroundColor Green
        }
        Remove-Item "$here\server.jobid" -Force -ErrorAction SilentlyContinue
    }
}

# Buscar procesos relacionados con func
$funcProcs = Get-Process | Where-Object { 
    $_.ProcessName -like "*func*" -or 
    ($_.CommandLine -like "*func*" -and $_.CommandLine -like "*start*") 
} -ErrorAction SilentlyContinue

if ($funcProcs) {
    Write-Host ""
    Write-Host "⚠️  Procesos relacionados con func encontrados:" -ForegroundColor Yellow
    $funcProcs | ForEach-Object {
        Write-Host "   PID: $($_.Id) - $($_.ProcessName)" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "✅ Todos los servicios han sido detenidos" -ForegroundColor Green

