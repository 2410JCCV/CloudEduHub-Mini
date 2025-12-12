<#
  Detiene el servidor iniciado por `serve_gui.ps1`.
  - Detiene proceso Python si existe (usa server.pid).
  - Detiene el Job de PowerShell si existe (server.jobid / nombre CloudEduHubMiniStaticServer).
  Uso: .\stop_serve_gui.ps1
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition
Push-Location $here
try {
  if (Test-Path "$here/server.pid") {
    $pid = Get-Content "$here/server.pid" -ErrorAction SilentlyContinue
    if ($pid) {
      Write-Host "Deteniendo proceso PID $pid..."
      Stop-Process -Id $pid -Force -ErrorAction SilentlyContinue
      Remove-Item "$here/server.pid" -ErrorAction SilentlyContinue
    }
  }
  $job = Get-Job -Name "CloudEduHubMiniStaticServer" -ErrorAction SilentlyContinue
  if ($job) {
    Write-Host "Deteniendo Job PowerShell (CloudEduHubMiniStaticServer)..."
    Stop-Job -Job $job -ErrorAction SilentlyContinue
    Remove-Job -Job $job -ErrorAction SilentlyContinue
    if (Test-Path "$here/server.jobid") { Remove-Item "$here/server.jobid" -ErrorAction SilentlyContinue }
  }
  Write-Host 'Detención completada.'
} finally { Pop-Location }
