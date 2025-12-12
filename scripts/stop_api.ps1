<#
  Para detener la API iniciada por `start_api.ps1`.
#>
$file = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'azure_functions\server_api.pid'
if (Test-Path $file) {
  $pid = Get-Content $file -ErrorAction SilentlyContinue
  if ($pid) { Stop-Process -Id $pid -Force -ErrorAction SilentlyContinue; Remove-Item $file -ErrorAction SilentlyContinue; Write-Host "Detenido PID $pid" }
} else {
  Write-Host 'No se encontró PID de API.'
}
