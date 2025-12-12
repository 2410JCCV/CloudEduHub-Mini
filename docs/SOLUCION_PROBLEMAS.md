# 🔧 Solución de Problemas - Backend

## Problema: El backend no se conecta

### Paso 1: Diagnóstico
Ejecuta el script de diagnóstico:
```powershell
.\check_backend.ps1
```

Este script te mostrará:
- ✅ Qué puertos están activos
- ✅ Qué procesos están ejecutándose
- ✅ Si las herramientas necesarias están instaladas

### Paso 2: Iniciar el Backend

#### Opción A: Script Simplificado (Recomendado)
```powershell
.\start_backend_simple.ps1
```

#### Opción B: Script Original
```powershell
.\start_api.ps1
```

### Paso 3: Verificar Manualmente

#### Verificar Backend Python (Puerto 7071)
Abre PowerShell y ejecuta:
```powershell
Invoke-WebRequest -Uri "http://localhost:7071/api/health" -UseBasicParsing
```

Si funciona, deberías ver una respuesta JSON con el estado del servicio.

#### Verificar Backend Node.js (Puerto 8001)
```powershell
Invoke-WebRequest -Uri "http://localhost:8001/api/health" -UseBasicParsing
```

### Problemas Comunes

#### 1. "func no encontrado"
**Solución:**
- Instala Azure Functions Core Tools desde: https://docs.microsoft.com/azure/azure-functions/functions-run-local
- O usa el backend Node.js como alternativa

#### 2. "Entorno virtual no encontrado"
**Solución:**
```powershell
cd backend
py -3.11 -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

#### 3. "Puerto ya en uso"
**Solución:**
- Detén procesos anteriores: `.\stop.ps1`
- O verifica qué proceso está usando el puerto:
```powershell
netstat -ano | findstr :7071
netstat -ano | findstr :8001
```

#### 4. "Backend inicia pero no responde"
**Solución:**
- Espera 10-15 segundos (el backend tarda en iniciar)
- Revisa la ventana de PowerShell que se abrió para ver errores
- Verifica que no haya errores en los logs

#### 5. "CORS o errores de conexión en el navegador"
**Solución:**
- Asegúrate de que el backend esté ejecutándose
- Verifica que estés accediendo desde `http://localhost:8000` (no `file://`)
- El backend debe estar en `http://localhost:7071` o `http://localhost:8001`

### Iniciar Todo Correctamente

**Orden recomendado:**
1. Detén todo primero:
```powershell
.\stop.ps1
```

2. Inicia el backend:
```powershell
.\start_backend_simple.ps1
```

3. Espera a ver el mensaje "✅ Backend está funcionando"

4. Inicia la GUI:
```powershell
.\serve_gui.ps1
```

5. O usa el script todo-en-uno:
```powershell
.\start.ps1
```

### Ver Logs del Backend

#### Backend Python:
- Revisa la ventana de PowerShell que se abrió al ejecutar `start_backend_simple.ps1`
- Busca mensajes como "Functions:" que indican que está listo

#### Backend Node.js:
- Los logs aparecen en la consola donde ejecutaste el script
- Busca "API shim listening on http://localhost:8001"

### Contacto
Si el problema persiste, ejecuta `.\check_backend.ps1` y comparte la salida.

