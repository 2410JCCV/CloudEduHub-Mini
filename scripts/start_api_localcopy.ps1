<#
  Copia la carpeta `azure_functions` a un directorio temporal local y arranca el shim desde allí.
  Esto evita latencia causada por OneDrive u otros sistemas de archivos sincronizados.
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition
$src = Join-Path $here 'azure_functions'
$tmp = Join-Path $env:TEMP ('cloudeduhub-azure-'+[System.Guid]::NewGuid().ToString('N').Substring(0,8))
Write-Host "Copiando $src -> $tmp"
Copy-Item -Path $src -Destination $tmp -Recurse -Force
Push-Location $tmp
try {
  if (Test-Path package.json) { if (-not (Test-Path node_modules)) { npm install } }
  $node = Get-Command node -ErrorAction SilentlyContinue
  if (-not $node) { Write-Host 'Node no detectado. Instala Node.js.'; exit 1 }
  $proc = Start-Process -FilePath $node.Source -ArgumentList 'api_shim.js' -WorkingDirectory (Get-Location) -PassThru
  $meta = @{ Path = $tmp; Pid = $proc.Id }
  $meta | ConvertTo-Json | Out-File "$here\api_localcopy_meta.json" -Encoding ascii
  Write-Host "Shim arrancado desde copia local (PID $($proc.Id)). Metadata guardada en api_localcopy_meta.json"
} finally { Pop-Location }
