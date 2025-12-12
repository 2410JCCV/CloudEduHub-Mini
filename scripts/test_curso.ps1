<#
  Script de prueba para verificar la creación de cursos
#>
Write-Host "Probando creación de curso..." -ForegroundColor Yellow

$courseData = @{
    name = "Curso de Prueba"
    description = "Este es un curso de prueba"
    instructor = "Prof. Test"
    duration = "20 horas"
    level = "beginner"
} | ConvertTo-Json

Write-Host "Datos a enviar:" -ForegroundColor Cyan
Write-Host $courseData -ForegroundColor Gray
Write-Host ""

try {
    Write-Host "Enviando petición al backend..." -ForegroundColor Yellow
    $response = Invoke-RestMethod -Uri "http://localhost:7071/api/courses" `
        -Method POST `
        -ContentType "application/json; charset=utf-8" `
        -Body $courseData `
        -ErrorAction Stop
    
    Write-Host "✅ Curso creado exitosamente!" -ForegroundColor Green
    Write-Host "Respuesta:" -ForegroundColor Cyan
    $response | ConvertTo-Json -Depth 10 | Write-Host
    
    Write-Host ""
    Write-Host "Verificando lista de cursos..." -ForegroundColor Yellow
    Start-Sleep -Seconds 1
    $courses = Invoke-RestMethod -Uri "http://localhost:7071/api/courses" -Method GET
    $courseCount = if ($courses.data.courses) { $courses.data.courses.Count } else { 0 }
    Write-Host "Total de cursos: $courseCount" -ForegroundColor Green
    
    if ($courseCount -gt 0) {
        Write-Host ""
        Write-Host "Últimos cursos:" -ForegroundColor Cyan
        $courses.data.courses | Select-Object -First 3 | ForEach-Object {
            Write-Host "  - $($_.name) (ID: $($_.id))" -ForegroundColor Gray
        }
    }
    
} catch {
    Write-Host "❌ Error:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    if ($_.ErrorDetails) {
        Write-Host $_.ErrorDetails.Message -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "💡 Asegúrate de que el backend esté ejecutándose:" -ForegroundColor Yellow
    Write-Host "   .\start.ps1" -ForegroundColor Gray
}

