<#
  Prueba de carga simple en PowerShell: realiza N solicitudes secuenciales al endpoint /api/tasks
  Calcula latencia promedio y máxima. Objetivo: <300ms (dependiente de la máquina local).
  Uso: Ejecutar desde la carpeta raíz después de iniciar la API:
  .\scripts\start.ps1 (inicia GUI y backend)
  O solo el backend: .\scripts\start_backend_simple.ps1
#>
Param(
  [int]$requests = 50,
  [string]$url = 'http://localhost:7071/api/tasks'
)

Write-Host "Cargando $requests peticiones a $url" -ForegroundColor Cyan
$times = @()
$errors = 0

for ($i=0; $i -lt $requests; $i++) {
    $t = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        Invoke-RestMethod -Method Get -Uri $url -ErrorAction Stop | Out-Null
    } catch {
        $errors++
    }
    $t.Stop()
    $times += $t.ElapsedMilliseconds
    
    # Mostrar progreso cada 10 peticiones
    if (($i + 1) % 10 -eq 0) {
        Write-Host "  Procesadas: $($i + 1)/$requests" -ForegroundColor Gray
    }
}

if ($times.Count -gt 0) {
    $avg = ($times | Measure-Object -Average).Average
    $max = ($times | Measure-Object -Maximum).Maximum
    $min = ($times | Measure-Object -Minimum).Minimum
    $successRate = (($requests - $errors) / $requests) * 100
    
    Write-Host ""
    Write-Host "=== Resultados ===" -ForegroundColor Green
    Write-Host "Promedio: $([math]::Round($avg,2)) ms" -ForegroundColor White
    Write-Host "Mínimo:   $min ms" -ForegroundColor White
    Write-Host "Máximo:   $max ms" -ForegroundColor White
    Write-Host "Éxito:    $([math]::Round($successRate,2))% ($($requests - $errors)/$requests)" -ForegroundColor White
    
    if ($avg -lt 300) {
        Write-Host "OK: Latencia promedio < 300ms (según tu máquina)" -ForegroundColor Green
    } else {
        Write-Host "AVISO: Latencia promedio >= 300ms" -ForegroundColor Yellow
    }
    
    if ($errors -gt 0) {
        Write-Host "ADVERTENCIA: $errors errores durante la prueba" -ForegroundColor Red
    }
} else {
    Write-Host "ERROR: No se pudo completar ninguna petición" -ForegroundColor Red
}
