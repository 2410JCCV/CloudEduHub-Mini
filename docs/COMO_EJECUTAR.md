# 🚀 Cómo Ejecutar CloudEduHub-Mini

## Opción 1: Todo-en-Uno (Recomendado) ⭐

La forma más fácil de iniciar todo:

```powershell
.\start.ps1
```

Este script:
- ✅ Inicia el servidor GUI (puerto 8000)
- ✅ Inicia el backend API (puerto 7071)
- ✅ Abre el navegador automáticamente
- ✅ Muestra las URLs disponibles

**Para detener:**
```powershell
.\stop.ps1
```

---

## Opción 2: Manual (Paso a Paso)

### Paso 1: Detener procesos anteriores (si hay)
```powershell
.\stop.ps1
```

### Paso 2: Instalar dependencias del backend (solo la primera vez)
```powershell
cd backend
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
cd ..
```

### Paso 3: Iniciar Backend
```powershell
.\start_backend_simple.ps1
```

O si prefieres el script original:
```powershell
.\start_api.ps1
```

Espera a ver el mensaje: **"✅ Backend está funcionando correctamente"**

### Paso 4: Iniciar GUI (en otra terminal o después)
```powershell
.\serve_gui.ps1
```

---

## 🔧 Modos de Ejecución

### Modo Desarrollo (Sin Cosmos DB)

El backend funciona **sin Cosmos DB** usando almacenamiento en memoria. Perfecto para desarrollo local.

**No necesitas hacer nada especial**, solo ejecuta:
```powershell
.\start.ps1
```

Los datos se guardan en memoria y se pierden al reiniciar.

### Modo Producción (Con Cosmos DB)

Si quieres usar Cosmos DB para persistencia real:

1. **Configurar Cosmos DB:**
   ```powershell
   .\setup_cosmos.ps1
   ```
   Este script crea la cuenta de Cosmos DB y actualiza la configuración automáticamente.

2. **O configurar manualmente:**
   - Edita `backend/local.settings.json`
   - Agrega tus credenciales de Cosmos DB:
   ```json
   {
     "Values": {
       "COSMOS_DB_ENDPOINT": "https://tu-cuenta.documents.azure.com:443/",
       "COSMOS_DB_KEY": "tu-clave-primaria",
       "COSMOS_DB_DATABASE": "CloudEduHub"
     }
   }
   ```

3. **Reiniciar el backend:**
   ```powershell
   .\stop.ps1
   .\start.ps1
   ```

---

## 📍 URLs Disponibles

Una vez iniciado, tendrás acceso a:

- **Frontend (GUI):** http://localhost:8000/
- **Backend API:** http://localhost:7071/api/
- **Health Check:** http://localhost:7071/api/health

---

## ✅ Verificar que Todo Funciona

### 1. Verificar Backend
Abre PowerShell y ejecuta:
```powershell
Invoke-WebRequest -Uri "http://localhost:7071/api/health" -UseBasicParsing
```

Deberías ver una respuesta JSON con el estado del servicio.

### 2. Verificar Frontend
Abre tu navegador en: http://localhost:8000/

Deberías ver la interfaz de CloudEduHub.

### 3. Script de Diagnóstico
```powershell
.\check_backend.ps1
```

Este script te muestra el estado de todo.

---

## 🐛 Solución de Problemas

### El backend no inicia
1. Verifica que Python 3.11 esté instalado
2. Verifica que `func` (Azure Functions Core Tools) esté instalado
3. Ejecuta: `.\check_backend.ps1`

### El backend inicia pero no responde
1. Espera 10-15 segundos (tarda en iniciar)
2. Revisa la ventana de PowerShell que se abrió
3. Verifica que el puerto 7071 no esté ocupado

### Error de Cosmos DB
Si ves "Cosmos DB credentials not found", es normal en modo desarrollo.
- El backend funcionará con almacenamiento en memoria
- Si quieres usar Cosmos DB, ejecuta `.\setup_cosmos.ps1`

### Puerto ocupado
```powershell
# Ver qué proceso usa el puerto
netstat -ano | findstr :7071
netstat -ano | findstr :8000

# Detener todo
.\stop.ps1
```

---

## 📝 Comandos Útiles

```powershell
# Iniciar todo
.\start.ps1

# Detener todo
.\stop.ps1

# Solo backend
.\start_backend_simple.ps1

# Solo GUI
.\serve_gui.ps1

# Diagnóstico
.\check_backend.ps1

# Configurar Cosmos DB
.\setup_cosmos.ps1
```

---

## 🎯 Flujo Recomendado

1. **Primera vez:**
   ```powershell
   # Instalar dependencias
   cd backend
   .\venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   cd ..
   
   # Iniciar
   .\start.ps1
   ```

2. **Uso diario:**
   ```powershell
   .\start.ps1
   ```

3. **Al terminar:**
   ```powershell
   .\stop.ps1
   ```

---

## 💡 Tips

- El backend tarda unos segundos en iniciar, ten paciencia
- Si cambias código del backend, reinicia con `.\stop.ps1` y `.\start.ps1`
- Los logs del backend aparecen en la ventana de PowerShell que se abre
- Puedes tener múltiples terminales abiertas para ver logs mientras trabajas

---

¿Problemas? Ejecuta `.\check_backend.ps1` para diagnóstico completo.

