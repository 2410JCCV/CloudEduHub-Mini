<#
  Script simplificado para iniciar el backend
  Este script intenta iniciar el backend de forma más directa
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition
$root = Split-Path -Parent $here
$backendPath = Join-Path $root "backend"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Iniciando Backend" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Opción 1: Intentar backend Python
$func = Get-Command func -ErrorAction SilentlyContinue
$venvPath = Join-Path $backendPath "venv"

if ($func -and (Test-Path $venvPath)) {
    Write-Host "Intentando iniciar Backend Python (Azure Functions)..." -ForegroundColor Yellow
    Write-Host ""
    
    Push-Location $backendPath
    
    # Activar venv y ejecutar func
    $activateScript = Join-Path $venvPath "Scripts\Activate.ps1"
    
    if (Test-Path $activateScript) {
        Write-Host "Activando entorno virtual..." -ForegroundColor Gray
        & $activateScript
        
        Write-Host "Iniciando Azure Functions en puerto 7071..." -ForegroundColor Gray
        Write-Host "NOTA: Se abrirá una nueva ventana de PowerShell con el backend" -ForegroundColor Yellow
        Write-Host ""
        
        # Crear script de inicio
        $startScript = @"
cd '$backendPath'
& '$activateScript'
`$env:PYTHONPATH = '$backendPath'
func start --port 7071
"@
        
        $scriptFile = Join-Path $env:TEMP "start_func_$(Get-Date -Format 'yyyyMMddHHmmss').ps1"
        $startScript | Out-File -FilePath $scriptFile -Encoding UTF8
        
        # Iniciar en nueva ventana
        $proc = Start-Process powershell -ArgumentList "-NoExit", "-ExecutionPolicy", "Bypass", "-File", $scriptFile -PassThru
        
        $pidFile = Join-Path $root "temp\backend.pid"
        if (-not (Test-Path (Split-Path $pidFile -Parent))) {
            New-Item -ItemType Directory -Path (Split-Path $pidFile -Parent) -Force | Out-Null
        }
        $proc.Id | Out-File $pidFile -Encoding ascii
        
        Write-Host "✅ Proceso iniciado (PID: $($proc.Id))" -ForegroundColor Green
        Write-Host "   Backend debería estar disponible en: http://localhost:7071/api/" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Esperando 10 segundos para que el backend se inicie..." -ForegroundColor Yellow
        
        Start-Sleep -Seconds 10
        
        # Verificar conexión
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:7071/api/health" -TimeoutSec 3 -UseBasicParsing
            if ($response.StatusCode -eq 200) {
                Write-Host "✅ ¡Backend Python está funcionando correctamente!" -ForegroundColor Green
                $data = $response.Content | ConvertFrom-Json
                Write-Host "   Servicio: $($data.service)" -ForegroundColor Gray
                Pop-Location
                return
            }
        } catch {
            Write-Host "⚠️  El backend no respondió aún. Puede tardar unos segundos más." -ForegroundColor Yellow
            Write-Host "   Revisa la ventana de PowerShell que se abrió para ver el estado." -ForegroundColor Yellow
        }
        
        Pop-Location
    } else {
        Write-Host "❌ No se encontró el script de activación del entorno virtual" -ForegroundColor Red
    }
} else {
    if (-not $func) {
        Write-Host "⚠️  Azure Functions Core Tools (func) no encontrado" -ForegroundColor Yellow
    }
    if (-not (Test-Path $venvPath)) {
        Write-Host "⚠️  Entorno virtual no encontrado en backend\venv" -ForegroundColor Yellow
    }
}

# Opción 2: Usar shim de Node.js como respaldo
Write-Host ""
Write-Host "Intentando iniciar Backend Node.js (Shim)..." -ForegroundColor Yellow

$node = Get-Command node -ErrorAction SilentlyContinue
if (-not $node) {
    Write-Host "❌ Node.js no encontrado. Instala Node.js para usar el shim." -ForegroundColor Red
    exit 1
}

Push-Location "$root\azure_functions"

# Verificar dependencias
if (-not (Test-Path "node_modules")) {
    Write-Host "Instalando dependencias de Node.js..." -ForegroundColor Yellow
    & npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Error al instalar dependencias" -ForegroundColor Red
        Pop-Location
        exit 1
    }
}

Write-Host "Iniciando API shim en puerto 8001..." -ForegroundColor Gray
$proc = Start-Process -FilePath $node.Source -ArgumentList 'api_shim.js' -WorkingDirectory (Get-Location) -PassThru -WindowStyle Hidden

$proc.Id | Out-File "server_api.pid" -Encoding ascii

Write-Host "✅ Proceso iniciado (PID: $($proc.Id))" -ForegroundColor Green
Write-Host "   Backend disponible en: http://localhost:8001/api/" -ForegroundColor Cyan

Start-Sleep -Seconds 3

# Verificar conexión
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8001/api/health" -TimeoutSec 3 -UseBasicParsing
    if ($response.StatusCode -eq 200) {
        Write-Host "✅ ¡Backend Node.js está funcionando correctamente!" -ForegroundColor Green
        $data = $response.Content | ConvertFrom-Json
        Write-Host "   Servicio: $($data.service)" -ForegroundColor Gray
    }
} catch {
    Write-Host "⚠️  El backend no respondió. Verifica que el puerto 8001 no esté ocupado." -ForegroundColor Yellow
}

Pop-Location

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Para verificar el estado, ejecuta:" -ForegroundColor Cyan
Write-Host "  .\check_backend.ps1" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan

