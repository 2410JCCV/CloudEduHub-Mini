<#
  Inicia un servidor estático para la GUI en `http://localhost:8000/`.
  - Si existe Python lo usa: `python -m http.server 8000` (será un proceso separado y su PID se guarda en server.pid).
  - Si no hay Python, ejecuta un servidor simple basado en `HttpListener` como Job de PowerShell (job id en server.jobid).
  Uso: .\serve_gui.ps1
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Definition
$root = Split-Path -Parent $here
$frontendPath = Join-Path $root "frontend"
Push-Location $frontendPath
try {
  $port = 8000
  $py = Get-Command python -ErrorAction SilentlyContinue
  if (-not $py) { $py = Get-Command py -ErrorAction SilentlyContinue }
  if ($py) {
    Write-Host "Encontrado Python: $($py.Source). Iniciando http.server en el puerto $port..."
    $proc = Start-Process -FilePath $py.Source -ArgumentList "-m","http.server","$port" -WorkingDirectory $frontendPath -PassThru
    $proc.Id | Out-File -FilePath "$root/temp/server.pid" -Encoding ascii
    Start-Sleep -Milliseconds 300
    Write-Host "Servidor iniciado (PID $($proc.Id)). Abriendo navegador: http://localhost:$port/"
    Start-Process "http://localhost:$port/"
  } else {
    Write-Host "Python no encontrado: arrancando servidor PowerShell de respaldo en el puerto $port..."
    $job = Start-Job -Name "CloudEduHubMiniStaticServer" -ScriptBlock {
      param($wd,$port)
      Set-Location $wd
      $listener = New-Object System.Net.HttpListener
      $prefix = "http://localhost:$port/"
      $listener.Prefixes.Add($prefix)
      $listener.Start()
      while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $path = $request.Url.AbsolutePath.TrimStart('/')
        if ([string]::IsNullOrEmpty($path)) { $path = 'index.html' }
        $file = Join-Path $wd $path
        if (Test-Path $file) {
          try {
            $bytes = [System.IO.File]::ReadAllBytes($file)
            $context.Response.ContentLength64 = $bytes.Length
            $context.Response.OutputStream.Write($bytes,0,$bytes.Length)
          } catch {
            $context.Response.StatusCode = 500
            $msg = [System.Text.Encoding]::UTF8.GetBytes('500')
            $context.Response.OutputStream.Write($msg,0,$msg.Length)
          }
        } else {
          $context.Response.StatusCode = 404
          $resp = [System.Text.Encoding]::UTF8.GetBytes('404')
          $context.Response.OutputStream.Write($resp,0,$resp.Length)
        }
        $context.Response.OutputStream.Close()
      }
      $listener.Stop()
    } -ArgumentList $frontendPath,$port
    $job.Id | Out-File -FilePath "$root/temp/server.jobid" -Encoding ascii
    Start-Sleep -Milliseconds 300
    Write-Host "Servidor PowerShell arrancado (JobId $($job.Id)). Abriendo navegador: http://localhost:$port/"
    Start-Process "http://localhost:$port/"
  }
} finally { Pop-Location }
