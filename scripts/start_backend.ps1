<#
  Inicia el backend Python (Azure Functions).
  Asegúrate de tener:
  - Python 3.11+ instalado
  - Azure Functions Core Tools instalado
  - Dependencias instaladas en el entorno virtual (venv)
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition
$backendPath = Join-Path $here "backend"

if (-not (Test-Path $backendPath)) {
    Write-Host "Error: No se encuentra la carpeta 'backend'." -ForegroundColor Red
    exit 1
}

Push-Location $backendPath
try {
    # Verificar que func está instalado
    $func = Get-Command func -ErrorAction SilentlyContinue
    if (-not $func) {
        Write-Host "Error: Azure Functions Core Tools no está instalado." -ForegroundColor Red
        Write-Host "Instálalo desde: https://docs.microsoft.com/azure/azure-functions/functions-run-local" -ForegroundColor Yellow
        exit 1
    }

    # Verificar que existe el entorno virtual
    $venvPath = Join-Path $backendPath "venv"
    if (-not (Test-Path $venvPath)) {
        Write-Host "Advertencia: No se encuentra el entorno virtual (venv)." -ForegroundColor Yellow
        Write-Host "Creando entorno virtual..." -ForegroundColor Yellow
        $py = Get-Command python -ErrorAction SilentlyContinue
        if (-not $py) { $py = Get-Command py -ErrorAction SilentlyContinue }
        if (-not $py) {
            Write-Host "Error: Python no está instalado." -ForegroundColor Red
            exit 1
        }
        & $py.Source -m venv venv
        Write-Host "Entorno virtual creado. Instalando dependencias..." -ForegroundColor Yellow
        & "$venvPath\Scripts\python.exe" -m pip install --upgrade pip
        & "$venvPath\Scripts\python.exe" -m pip install -r requirements.txt
    }

    # Activar entorno virtual y ejecutar func start
    Write-Host "Iniciando backend Python (Azure Functions)..." -ForegroundColor Green
    Write-Host "El backend estará disponible en: http://localhost:7071/api/" -ForegroundColor Cyan
    
    # Ejecutar func start en una nueva ventana para poder ver los logs
    $funcArgs = @("start", "--port", "7071")
    $proc = Start-Process -FilePath $func.Source -ArgumentList $funcArgs -WorkingDirectory $backendPath -PassThru -NoNewWindow
    
    # Guardar PID
    $pidFile = Join-Path $here "backend.pid"
    $proc.Id | Out-File -FilePath $pidFile -Encoding ascii
    Write-Host "Backend iniciado (PID: $($proc.Id)). PID guardado en: backend.pid" -ForegroundColor Green
    Write-Host "Presiona Ctrl+C para detener el servidor." -ForegroundColor Yellow
    
    # Esperar a que el proceso termine
    $proc.WaitForExit()
} catch {
    Write-Host "Error al iniciar el backend: $_" -ForegroundColor Red
    exit 1
} finally {
    Pop-Location
}

