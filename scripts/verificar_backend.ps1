<#
  Script para verificar y reiniciar el backend
#>
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Verificando Backend" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar si el backend está ejecutándose
$backendRunning = $false
$port7071 = Test-NetConnection -ComputerName localhost -Port 7071 -InformationLevel Quiet -WarningAction SilentlyContinue

if ($port7071) {
    Write-Host "✅ Puerto 7071 está abierto" -ForegroundColor Green
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:7071/api/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
        Write-Host "✅ Backend responde correctamente (Status: $($response.StatusCode))" -ForegroundColor Green
        $backendRunning = $true
    } catch {
        Write-Host "⚠️  Puerto abierto pero backend no responde" -ForegroundColor Yellow
    }
} else {
    Write-Host "❌ Puerto 7071 no está abierto" -ForegroundColor Red
}

# Verificar procesos
$funcProcesses = Get-Process | Where-Object {$_.ProcessName -like "*func*"} -ErrorAction SilentlyContinue
$pythonProcesses = Get-Process | Where-Object {$_.ProcessName -like "*python*"} -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "Procesos encontrados:" -ForegroundColor Cyan
if ($funcProcesses) {
    Write-Host "  func: $($funcProcesses.Count) proceso(s)" -ForegroundColor Green
} else {
    Write-Host "  func: No encontrado" -ForegroundColor Yellow
}

if ($pythonProcesses) {
    Write-Host "  python: $($pythonProcesses.Count) proceso(s)" -ForegroundColor Green
} else {
    Write-Host "  python: No encontrado" -ForegroundColor Yellow
}

Write-Host ""

if (-not $backendRunning) {
    Write-Host "💡 El backend no está ejecutándose." -ForegroundColor Yellow
    Write-Host "   Ejecuta: .\start.ps1" -ForegroundColor Cyan
    Write-Host ""
    
    $restart = Read-Host "¿Deseas iniciar el backend ahora? (S/N)"
    if ($restart -eq "S" -or $restart -eq "s") {
        Write-Host ""
        Write-Host "Iniciando backend..." -ForegroundColor Green
        & ".\start.ps1"
    }
} else {
    Write-Host "✅ Backend está funcionando correctamente" -ForegroundColor Green
    Write-Host ""
    Write-Host "Probando endpoints:" -ForegroundColor Cyan
    
    # Probar health
    try {
        $health = Invoke-RestMethod -Uri "http://localhost:7071/api/health" -ErrorAction Stop
        Write-Host "  ✅ /api/health - OK" -ForegroundColor Green
    } catch {
        Write-Host "  ❌ /api/health - Error" -ForegroundColor Red
    }
    
    # Probar courses GET
    try {
        $courses = Invoke-RestMethod -Uri "http://localhost:7071/api/courses" -ErrorAction Stop
        Write-Host "  ✅ /api/courses (GET) - OK" -ForegroundColor Green
    } catch {
        Write-Host "  ❌ /api/courses (GET) - Error: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host ""

