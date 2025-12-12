<#
  Inicia la API: intenta usar el backend Python (Azure Functions) primero,
  si no está disponible, usa el shim Express de Node.js como respaldo.
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition
$backendPath = Join-Path $here "backend"

# Intentar iniciar backend Python primero
if (Test-Path $backendPath) {
    $func = Get-Command func -ErrorAction SilentlyContinue
    if ($func) {
        Write-Host 'Azure Functions Core Tools detectado. Iniciando backend Python...' -ForegroundColor Green
        Push-Location $backendPath
        try {
            # Verificar entorno virtual
            $venvPath = Join-Path $backendPath "venv"
            if (Test-Path $venvPath) {
                # Activar entorno virtual y ejecutar func start
                $pythonExe = Join-Path $venvPath "Scripts\python.exe"
                $funcExe = Join-Path $venvPath "Scripts\func.exe"
                
                # Si func no está en venv, usar el global
                if (-not (Test-Path $funcExe)) {
                    $funcExe = $func.Source
                }
                
                # Crear script temporal para ejecutar func con venv activado
                $tempScript = Join-Path $env:TEMP "start_backend_$(Get-Random).ps1"
                $activateScript = Join-Path $venvPath "Scripts\Activate.ps1"
                
                $scriptContent = @"
Set-Location '$backendPath'
if (Test-Path '$activateScript') {
    & '$activateScript'
}
`$env:PYTHONPATH = '$backendPath'
& '$($func.Source)' start --port 7071
"@
                $scriptContent | Out-File -FilePath $tempScript -Encoding UTF8
                
                # Ejecutar en nueva ventana
                $proc = Start-Process powershell -ArgumentList "-NoExit", "-ExecutionPolicy", "Bypass", "-File", $tempScript -WorkingDirectory $backendPath -PassThru
                $proc.Id | Out-File "$here\backend.pid" -Encoding ascii
                Write-Host "Backend Python iniciado (PID: $($proc.Id)). Disponible en: http://localhost:7071/api/" -ForegroundColor Green
                Write-Host "PID guardado en: backend.pid" -ForegroundColor Cyan
                Write-Host "Esperando a que el backend esté listo..." -ForegroundColor Yellow
                
                # Esperar y verificar que el backend responda
                $maxAttempts = 15
                $attempt = 0
                $backendReady = $false
                
                while ($attempt -lt $maxAttempts -and -not $backendReady) {
                    Start-Sleep -Seconds 2
                    $attempt++
                    Write-Host "   Intento $attempt/$maxAttempts..." -ForegroundColor Gray
                    
                    try {
                        $response = Invoke-WebRequest -Uri "http://localhost:7071/api/health" -TimeoutSec 2 -UseBasicParsing -ErrorAction Stop
                        if ($response.StatusCode -eq 200) {
                            $backendReady = $true
                            Write-Host "✅ Backend Python está listo y respondiendo!" -ForegroundColor Green
                            $data = $response.Content | ConvertFrom-Json
                            Write-Host "   Servicio: $($data.service)" -ForegroundColor Gray
                        }
                    } catch {
                        # Continuar esperando
                    }
                }
                
                if (-not $backendReady) {
                    Write-Host "⚠️  El backend no respondió después de $($maxAttempts * 2) segundos" -ForegroundColor Yellow
                    Write-Host "   Verifica la ventana de PowerShell que se abrió para ver errores" -ForegroundColor Yellow
                    Write-Host "   O ejecuta: .\check_backend.ps1 para diagnosticar" -ForegroundColor Yellow
                }
                
                return
            } else {
                Write-Host "Advertencia: No se encuentra el entorno virtual en backend/venv" -ForegroundColor Yellow
                Write-Host "Usando shim de Node.js como respaldo..." -ForegroundColor Yellow
            }
        } catch {
            Write-Host "Error al iniciar backend Python: $_" -ForegroundColor Red
            Write-Host "Usando shim de Node.js como respaldo..." -ForegroundColor Yellow
        } finally {
            Pop-Location
        }
    }
}

# Respaldo: usar shim de Node.js
Push-Location $here\azure_functions
try {
    Write-Host 'Iniciando API shim con Node.js...' -ForegroundColor Yellow
    $node = Get-Command node -ErrorAction SilentlyContinue
    if (-not $node) { 
        Write-Host 'Error: Node.js no detectado. Instala Node.js para ejecutar la API local.' -ForegroundColor Red
        exit 1 
    }
    # Verificar si node_modules existe
    if (-not (Test-Path "node_modules")) {
        Write-Host "⚠️  node_modules no encontrado. Instalando dependencias..." -ForegroundColor Yellow
        & npm install
    }
    
    $proc = Start-Process -FilePath $node.Source -ArgumentList 'api_shim.js' -WorkingDirectory (Get-Location) -PassThru
    $proc.Id | Out-File server_api.pid -Encoding ascii
    Write-Host "API shim iniciada (PID: $($proc.Id)). Disponible en: http://localhost:8001/api/" -ForegroundColor Green
    Write-Host 'PID guardado en azure_functions\server_api.pid' -ForegroundColor Cyan
    
    # Esperar y verificar que el backend responda
    Write-Host "Esperando a que el backend esté listo..." -ForegroundColor Yellow
    Start-Sleep -Seconds 3
    
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8001/api/health" -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "✅ Backend Node.js está listo y respondiendo!" -ForegroundColor Green
            $data = $response.Content | ConvertFrom-Json
            Write-Host "   Servicio: $($data.service)" -ForegroundColor Gray
        }
    } catch {
        Write-Host "⚠️  El backend no respondió. Verifica los logs en la consola." -ForegroundColor Yellow
    }
} finally { Pop-Location }
