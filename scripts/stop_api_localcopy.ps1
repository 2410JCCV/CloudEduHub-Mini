<#
  Detiene y limpia la copia temporal iniciada por `start_api_localcopy.ps1`.
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition
$metaFile = Join-Path $here 'api_localcopy_meta.json'
if (-not (Test-Path $metaFile)) { Write-Host 'No hay meta de copy-local. Nada que detener.'; exit 0 }
$meta = Get-Content $metaFile | ConvertFrom-Json
if ($meta.Pid) { Stop-Process -Id $meta.Pid -Force -ErrorAction SilentlyContinue }
if ($meta.Path -and (Test-Path $meta.Path)) { Remove-Item -Path $meta.Path -Recurse -Force -ErrorAction SilentlyContinue }
Remove-Item $metaFile -ErrorAction SilentlyContinue
Write-Host 'Detenido y limpiado copy-local.'
