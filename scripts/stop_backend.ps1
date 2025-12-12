<#
  Detiene el backend Python si está ejecutándose.
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition
$pidFile = Join-Path $here "backend.pid"

if (Test-Path $pidFile) {
    $pid = Get-Content $pidFile -ErrorAction SilentlyContinue
    if ($pid) {
        $proc = Get-Process -Id $pid -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "Deteniendo backend (PID: $pid)..." -ForegroundColor Yellow
            Stop-Process -Id $pid -Force
            Write-Host "Backend detenido." -ForegroundColor Green
        } else {
            Write-Host "El proceso con PID $pid no está ejecutándose." -ForegroundColor Yellow
        }
        Remove-Item $pidFile -Force
    }
} else {
    Write-Host "No se encontró el archivo backend.pid. El backend podría no estar ejecutándose." -ForegroundColor Yellow
    # Intentar encontrar procesos de func
    $funcProcs = Get-Process | Where-Object { $_.ProcessName -like "*func*" -or ($_.CommandLine -like "*func*" -and $_.CommandLine -like "*start*") }
    if ($funcProcs) {
        Write-Host "Encontrados procesos relacionados con func:" -ForegroundColor Yellow
        $funcProcs | ForEach-Object {
            Write-Host "  PID: $($_.Id) - $($_.ProcessName)" -ForegroundColor Yellow
            $response = Read-Host "¿Deseas detener este proceso? (S/N)"
            if ($response -eq "S" -or $response -eq "s") {
                Stop-Process -Id $_.Id -Force
                Write-Host "Proceso $($_.Id) detenido." -ForegroundColor Green
            }
        }
    }
}

