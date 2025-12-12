# 🐛 Debug - Problema al Crear Curso

## Pasos para Diagnosticar

### 1. Verificar que el Backend esté ejecutándose

```powershell
.\check_backend.ps1
```

O manualmente:
```powershell
Invoke-WebRequest -Uri "http://localhost:7071/api/health" -UseBasicParsing
```

### 2. Probar el endpoint directamente

```powershell
.\test_curso.ps1
```

O manualmente:
```powershell
$body = @{
    name = "Curso Test"
    description = "Descripción"
    level = "beginner"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:7071/api/courses" -Method POST -ContentType "application/json" -Body $body
```

### 3. Verificar en el Navegador

1. Abre http://localhost:8000/
2. Presiona F12 para abrir las herramientas de desarrollador
3. Ve a la pestaña "Console"
4. Intenta crear un curso
5. Revisa los mensajes en la consola

### 4. Verificar en la pestaña Network

1. En las herramientas de desarrollador, ve a "Network"
2. Intenta crear un curso
3. Busca la petición a `/api/courses`
4. Haz clic en ella y revisa:
   - **Request**: Los datos enviados
   - **Response**: La respuesta del servidor
   - **Status**: El código de estado HTTP

## Errores Comunes

### Error 404 - Not Found
- El backend no está ejecutándose
- El puerto es incorrecto
- **Solución**: Ejecuta `.\start.ps1` o `.\start_backend_simple.ps1`

### Error 500 - Internal Server Error
- Error en el código del backend
- Revisa los logs en la ventana de PowerShell del backend
- **Solución**: Revisa los logs para ver el error específico

### Error de CORS
- Problema de permisos entre frontend y backend
- **Solución**: Ya está corregido con headers CORS

### El curso se crea pero no aparece
- Puede ser un problema de recarga
- **Solución**: Los cursos ahora se guardan en memoria si Cosmos DB no está disponible

## Verificar Logs del Backend

En la ventana de PowerShell donde se ejecuta el backend, deberías ver:

```
Received course creation request: {'name': '...', ...}
Creating course with ID: course_...
Course created successfully...
Sending response: {...}
```

Si ves errores ahí, ese es el problema.

## Solución Rápida

1. **Reinicia el backend:**
   ```powershell
   .\stop.ps1
   .\start.ps1
   ```

2. **Verifica que el backend responda:**
   ```powershell
   Invoke-WebRequest -Uri "http://localhost:7071/api/health" -UseBasicParsing
   ```

3. **Prueba crear un curso desde PowerShell:**
   ```powershell
   .\test_curso.ps1
   ```

4. **Si funciona desde PowerShell pero no desde el navegador:**
   - Revisa la consola del navegador (F12)
   - Verifica que no haya errores de JavaScript
   - Revisa la pestaña Network para ver la respuesta del servidor

## Información para Reportar

Si el problema persiste, comparte:

1. **Mensaje de error exacto** de la consola del navegador
2. **Código de estado HTTP** de la petición (Network tab)
3. **Respuesta del servidor** (Network tab → Response)
4. **Logs del backend** (ventana de PowerShell)

