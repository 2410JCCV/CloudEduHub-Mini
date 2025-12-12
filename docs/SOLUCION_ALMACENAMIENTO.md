# ✅ Solución - Almacenamiento de Cursos

## 🔧 Problema Resuelto

**Problema**: Los cursos no se guardaban cuando Cosmos DB no estaba disponible.

**Solución**: Implementado sistema de almacenamiento en memoria con persistencia en archivo JSON.

## 📁 Cómo Funciona

### 1. Almacenamiento en Memoria con Persistencia

Los cursos y tareas ahora se guardan en archivos JSON en:
```
backend/data/courses.json
backend/data/tasks.json
```

### 2. Ventajas

- ✅ **Persistencia**: Los datos se guardan en archivos, no se pierden al reiniciar
- ✅ **Sin dependencias**: Funciona sin Cosmos DB
- ✅ **Automático**: Se guarda automáticamente al crear/eliminar
- ✅ **Carga automática**: Al iniciar el backend, carga los datos guardados

### 3. Flujo de Datos

```
Crear Curso
    ↓
¿Cosmos DB disponible?
    ├─ SÍ → Guardar en Cosmos DB
    └─ NO → Guardar en memoria + archivo JSON
```

## 🚀 Cómo Probar

### 1. Reiniciar el Backend

```powershell
.\stop.ps1
.\start.ps1
```

### 2. Crear un Curso

Desde el navegador:
1. Abre http://localhost:8000/
2. Ve a "Cursos"
3. Haz clic en "➕ Nuevo Curso"
4. Completa el formulario
5. Guarda

### 3. Verificar que se Guardó

```powershell
# Ver el archivo de datos
Get-Content backend\data\courses.json | ConvertFrom-Json | ConvertTo-Json -Depth 10
```

### 4. Probar con Script

```powershell
.\test_curso.ps1
```

## 📂 Ubicación de los Archivos

Los datos se guardan en:
- `backend/data/courses.json` - Cursos
- `backend/data/tasks.json` - Tareas

Estos archivos están en `.gitignore`, así que no se subirán al repositorio.

## 🔍 Verificar Estado

### Verificar que el Backend Funciona

```powershell
Invoke-WebRequest -Uri "http://localhost:7071/api/health" -UseBasicParsing
```

### Ver Cursos Guardados

```powershell
$courses = Invoke-RestMethod -Uri "http://localhost:7071/api/courses"
$courses.data.courses | Format-Table -AutoSize
```

### Ver Archivo de Datos

```powershell
Get-Content backend\data\courses.json
```

## 🐛 Si Aún No Funciona

1. **Verifica que el backend esté ejecutándose:**
   ```powershell
   Get-Process | Where-Object {$_.ProcessName -like "*func*"}
   ```

2. **Verifica que el puerto 7071 esté abierto:**
   ```powershell
   Test-NetConnection -ComputerName localhost -Port 7071
   ```

3. **Revisa los logs del backend** en la ventana de PowerShell donde se ejecuta `func start`

4. **Prueba desde PowerShell:**
   ```powershell
   .\test_curso.ps1
   ```

5. **Revisa la consola del navegador** (F12) para ver errores

## 📝 Notas

- Los datos se guardan automáticamente en archivos JSON
- Si configuras Cosmos DB después, los datos se migrarán automáticamente
- Los archivos JSON se crean automáticamente la primera vez que guardas algo
- Los datos de ejemplo se agregan automáticamente la primera vez

## ✅ Estado Actual

- ✅ Almacenamiento en memoria con persistencia
- ✅ Guardado automático en archivos JSON
- ✅ Carga automática al iniciar
- ✅ Funciona sin Cosmos DB
- ✅ Compatible con Cosmos DB (si está disponible)

