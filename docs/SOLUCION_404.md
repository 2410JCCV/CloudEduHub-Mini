# 🔧 Solución Error 404 - Backend No Responde

## ❌ Problema

El frontend muestra errores 404 al intentar conectarse al backend.

## 🔍 Diagnóstico

### 1. Verificar que el Backend esté Ejecutándose

```powershell
.\verificar_backend.ps1
```

O manualmente:
```powershell
# Verificar puerto
Test-NetConnection -ComputerName localhost -Port 7071

# Verificar health endpoint
Invoke-WebRequest -Uri "http://localhost:7071/api/health" -UseBasicParsing
```

### 2. Verificar Procesos

```powershell
Get-Process | Where-Object {$_.ProcessName -like "*func*" -or $_.ProcessName -like "*python*"}
```

Si no hay procesos, el backend no está ejecutándose.

## ✅ Solución

### Opción 1: Reiniciar el Backend

```powershell
.\stop.ps1
.\start.ps1
```

### Opción 2: Iniciar Solo el Backend

```powershell
.\start_backend_simple.ps1
```

O manualmente:
```powershell
cd backend
.\venv\Scripts\Activate.ps1
func start
```

### Opción 3: Verificar y Corregir

```powershell
.\verificar_backend.ps1
```

Este script:
- Verifica si el backend está ejecutándose
- Prueba los endpoints
- Ofrece reiniciar el backend si es necesario

## 🐛 Errores Comunes

### Error: "No se puede conectar con el servidor remoto"
- **Causa**: El backend no está ejecutándose
- **Solución**: Ejecuta `.\start.ps1`

### Error: "Timeout"
- **Causa**: El backend está iniciando pero aún no está listo
- **Solución**: Espera 10-15 segundos y vuelve a intentar

### Error: "404 Not Found"
- **Causa**: El backend está ejecutándose pero las rutas no están configuradas
- **Solución**: 
  1. Verifica que `backend/function_app.py` tenga las rutas correctas
  2. Reinicia el backend: `.\stop.ps1` y `.\start.ps1`

### Error: "ModuleNotFoundError"
- **Causa**: Faltan dependencias o el módulo no se encuentra
- **Solución**:
  ```powershell
  cd backend
  .\venv\Scripts\Activate.ps1
  pip install -r requirements.txt
  ```

## 📋 Checklist de Verificación

- [ ] Backend está ejecutándose (proceso `func` visible)
- [ ] Puerto 7071 está abierto
- [ ] Health endpoint responde: `http://localhost:7071/api/health`
- [ ] Courses endpoint responde: `http://localhost:7071/api/courses`
- [ ] No hay errores en la consola del backend
- [ ] El frontend puede detectar el backend

## 🔍 Verificar en el Navegador

1. Abre http://localhost:8000/
2. Presiona F12 (herramientas de desarrollador)
3. Ve a la pestaña "Console"
4. Busca errores relacionados con "404" o "Failed to fetch"
5. Ve a la pestaña "Network"
6. Intenta crear un curso
7. Busca la petición a `/api/courses`
8. Revisa el código de estado (debe ser 200 o 201, no 404)

## 🚀 Pasos Rápidos

1. **Detener todo:**
   ```powershell
   .\stop.ps1
   ```

2. **Verificar que no hay procesos:**
   ```powershell
   Get-Process | Where-Object {$_.ProcessName -like "*func*"}
   ```

3. **Iniciar de nuevo:**
   ```powershell
   .\start.ps1
   ```

4. **Esperar 10-15 segundos** para que el backend inicie

5. **Verificar:**
   ```powershell
   .\verificar_backend.ps1
   ```

6. **Probar en el navegador:**
   - Abre http://localhost:8000/
   - Intenta crear un curso

## 📝 Notas

- El backend tarda unos segundos en iniciar completamente
- Si ves errores en la ventana de PowerShell del backend, compártelos
- El puerto por defecto es 7071
- Si el puerto está ocupado, Azure Functions usará otro puerto (revisa los logs)

