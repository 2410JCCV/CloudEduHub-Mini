# Scripts - CloudEduHub-Mini

Esta carpeta contiene todos los scripts de PowerShell y batch para gestionar la aplicación.

## Scripts Principales

### Inicio y Detención
- **`start.ps1`** - Inicia tanto el frontend como el backend
- **`stop.ps1`** - Detiene todos los servicios
- **`INICIAR.bat`** - Versión batch para iniciar (más fácil de usar)

### Frontend
- **`serve_gui.ps1`** - Inicia el servidor del frontend (puerto 8000)
- **`stop_serve_gui.ps1`** - Detiene el servidor del frontend

### Backend
- **`start_backend_simple.ps1`** - Inicia el backend Python (Azure Functions)
- **`start_backend.ps1`** - Versión alternativa para iniciar backend
- **`start_api.ps1`** - Inicia el backend API
- **`stop_backend.ps1`** - Detiene el backend
- **`stop_api.ps1`** - Detiene el API

### Utilidades
- **`check_backend.ps1`** - Verifica el estado del backend
- **`verificar_backend.ps1`** - Verifica y diagnostica el backend
- **`test_curso.ps1`** - Prueba la creación de cursos
- **`setup_cosmos.ps1`** - Configura Cosmos DB

## Uso

Desde la raíz del proyecto:

```powershell
.\scripts\start.ps1
```

O desde esta carpeta:

```powershell
.\start.ps1
```

## Notas

- Los archivos `.pid` se guardan en `../temp/`
- Los scripts asumen que están en la carpeta `scripts/`
- Las rutas se calculan automáticamente desde la ubicación del script




