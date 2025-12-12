# 📁 Estructura del Proyecto - CloudEduHub-Mini

## Organización de Carpetas

```
CloudEduHub-Mini/
├── frontend/              # Frontend (HTML, CSS, JavaScript)
│   ├── index.html
│   ├── app.js
│   └── styles.css
│
├── backend/               # Backend Python (Azure Functions)
│   ├── function_app.py
│   ├── shared/           # Módulos compartidos
│   │   ├── database.py
│   │   ├── storage.py
│   │   ├── auth.py
│   │   ├── monitoring.py
│   │   ├── memory_storage.py
│   │   └── ...
│   ├── data/             # Datos persistentes (JSON)
│   │   ├── courses.json
│   │   └── tasks.json
│   └── ...
│
├── azure_functions/       # Backend Node.js (Shim/Alternativo)
│   ├── api_shim.js
│   └── ...
│
├── scripts/               # Scripts de gestión
│   ├── start.ps1
│   ├── stop.ps1
│   ├── serve_gui.ps1
│   ├── start_backend_simple.ps1
│   └── ...
│
├── docs/                  # Documentación
│   ├── README.md
│   ├── COMO_EJECUTAR.md
│   ├── INTEGRACION_AZURE.md
│   └── ...
│
├── temp/                  # Archivos temporales
│   ├── server.pid
│   └── backend.pid
│
├── load_tests/            # Tests de carga
│   └── load_test.ps1
│
└── README.md              # README principal
```

## Descripción de Carpetas

### `frontend/`
Contiene todos los archivos del frontend:
- `index.html` - Estructura HTML
- `app.js` - Lógica JavaScript
- `styles.css` - Estilos CSS

### `backend/`
Backend principal en Python usando Azure Functions:
- `function_app.py` - Funciones Azure principales
- `shared/` - Módulos compartidos (database, storage, auth, etc.)
- `data/` - Datos persistentes en formato JSON

### `azure_functions/`
Backend alternativo en Node.js (shim):
- Usado como respaldo si el backend Python no está disponible

### `scripts/`
Todos los scripts de gestión:
- Scripts de inicio/detención
- Scripts de verificación
- Scripts de prueba
- Scripts de configuración

### `docs/`
Documentación del proyecto:
- Guías de uso
- Documentación de integración
- Soluciones a problemas comunes

### `temp/`
Archivos temporales:
- `.pid` - IDs de procesos
- Otros archivos temporales

## Cómo Usar

### Iniciar la Aplicación

```powershell
.\scripts\start.ps1
```

O desde la carpeta scripts:

```powershell
cd scripts
.\start.ps1
```

### Detener la Aplicación

```powershell
.\scripts\stop.ps1
```

### Ver Documentación

Toda la documentación está en la carpeta `docs/`:
- `COMO_EJECUTAR.md` - Cómo ejecutar la aplicación
- `INTEGRACION_AZURE.md` - Integración con Azure
- `SOLUCION_PROBLEMAS.md` - Solución de problemas

## Notas

- Los scripts calculan automáticamente las rutas desde su ubicación
- Los archivos `.pid` se guardan en `temp/` para no ensuciar la raíz
- La documentación está organizada por tema en `docs/`




