<#
  Script mínimo para abrir la interfaz en el navegador por defecto.
  Uso: Haz doble clic en este archivo o ejecútalo desde PowerShell: .\run_gui.ps1
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition
Push-Location $here
try {
  Start-Process "index.html"
} finally {
  Pop-Location
}
