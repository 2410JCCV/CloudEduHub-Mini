# 🚀 Integración Completa - Azure Functions + Cosmos DB + Pipeline

## ✅ Lo que se ha implementado

### 1. **Cliente de Cosmos DB** (`backend/shared/database.py`)
- ✅ Cliente completo para interactuar con Azure Cosmos DB
- ✅ Creación automática de contenedores
- ✅ Operaciones CRUD (Create, Read, Update, Delete)
- ✅ Queries personalizadas
- ✅ Manejo de errores robusto
- ✅ Fallback a almacenamiento en memoria si Cosmos DB no está disponible

### 2. **Azure Functions con Cosmos DB** (`backend/function_app.py`)
- ✅ Endpoint de health check que verifica conexión a Cosmos DB
- ✅ Endpoints de Tasks (GET, POST, DELETE) integrados con Cosmos DB
- ✅ Manejo de errores personalizado
- ✅ Validación de datos
- ✅ Headers para identificación de usuario

### 3. **Pipeline de CI/CD** (`.github/workflows/`)
- ✅ **deploy-backend.yml**: Pipeline completo de deployment
  - Build y test automático
  - Deployment a Azure Functions
  - Configuración automática de variables de entorno
  - Verificación post-deployment
- ✅ **ci-backend.yml**: Pipeline de CI
  - Tests automáticos
  - Linting
  - Code coverage
  - Publicación de resultados

### 4. **Configuración y Documentación**
- ✅ `SETUP_AZURE.md`: Guía completa de configuración
- ✅ `INTEGRACION_COMPLETA.md`: Este documento
- ✅ `setup_cosmos.ps1`: Script para configurar Cosmos DB
- ✅ `backend/local.settings.json`: Configuración local
- ✅ `backend/env.example`: Ejemplo de variables de entorno

## 📋 Estructura de Contenedores en Cosmos DB

El sistema crea automáticamente estos contenedores:

| Contenedor | Partition Key | Descripción |
|------------|---------------|-------------|
| `tasks` | `/userId` | Tareas de usuarios |
| `users` | `/id` | Información de usuarios |
| `courses` | `/id` | Cursos disponibles |
| `content` | `/id` | Contenido educativo |
| `enrollments` | `/userId` | Inscripciones de usuarios |

## 🔧 Configuración Rápida

### Opción 1: Script Automático (Recomendado)

```powershell
.\setup_cosmos.ps1
```

Este script:
- Crea la cuenta de Cosmos DB en Azure
- Obtiene las credenciales
- Actualiza `local.settings.json` automáticamente

### Opción 2: Manual

1. **Crear Cosmos DB en Azure:**
   ```bash
   az cosmosdb create \
     --name cloudeduhub-cosmos \
     --resource-group CloudEduHub-RG \
     --default-consistency-level Session
   ```

2. **Obtener credenciales:**
   ```bash
   az cosmosdb show --name cloudeduhub-cosmos --resource-group CloudEduHub-RG --query documentEndpoint
   az cosmosdb keys list --name cloudeduhub-cosmos --resource-group CloudEduHub-RG --query primaryMasterKey
   ```

3. **Configurar localmente:**
   - Edita `backend/local.settings.json` con las credenciales
   - O configura variables de entorno

## 🚀 Uso del Backend con Cosmos DB

### Desarrollo Local

1. **Configurar credenciales:**
   ```powershell
   # Opción 1: En local.settings.json
   # Ya está configurado si usaste setup_cosmos.ps1
   
   # Opción 2: Variables de entorno
   $env:COSMOS_DB_ENDPOINT="tu-endpoint"
   $env:COSMOS_DB_KEY="tu-clave"
   $env:COSMOS_DB_DATABASE="CloudEduHub"
   ```

2. **Instalar dependencias:**
   ```powershell
   cd backend
   .\venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   ```

3. **Iniciar backend:**
   ```powershell
   func start
   ```

### Endpoints Disponibles

#### Health Check
```bash
GET /api/health
```
Verifica el estado del servicio y la conexión a Cosmos DB.

#### Tasks
```bash
# Obtener tareas
GET /api/tasks
Headers: x-user-id: usuario123

# Crear tarea
POST /api/tasks
Headers: x-user-id: usuario123
Body: {
  "text": "Nueva tarea",
  "done": false
}

# Eliminar tarea
DELETE /api/tasks?id=task_123
Headers: x-user-id: usuario123
```

## 🔄 Pipeline de CI/CD

### Configurar Secrets en GitHub

Ve a: Settings → Secrets and variables → Actions

Agrega estos secrets:

1. **AZURE_CREDENTIALS**: JSON del Service Principal
2. **AZURE_FUNCTIONAPP_NAME**: Nombre de tu Function App
3. **AZURE_RESOURCE_GROUP**: Nombre del Resource Group
4. **AZURE_FUNCTIONAPP_PUBLISH_PROFILE**: XML del publish profile
5. **COSMOS_DB_ENDPOINT**: Endpoint de Cosmos DB
6. **COSMOS_DB_KEY**: Clave primaria de Cosmos DB
7. **COSMOS_DB_DATABASE**: Nombre de la base de datos

### Activación Automática

El pipeline se ejecuta automáticamente cuando:
- Haces push a la rama `main`
- Cambias archivos en `backend/`
- Disparas manualmente desde GitHub Actions

### Proceso del Pipeline

1. **Checkout** del código
2. **Setup Python** 3.11
3. **Install dependencies**
4. **Run tests** (si existen)
5. **Azure Login** con Service Principal
6. **Deploy** a Azure Functions
7. **Configure** Application Settings
8. **Verify** deployment con health check

## 📊 Monitoreo

### Ver Logs en Azure

```bash
# Stream logs
az functionapp log tail \
  --name cloudeduhub-backend \
  --resource-group CloudEduHub-RG

# Ver logs en portal
# Azure Portal → Function App → Log stream
```

### Verificar Cosmos DB

```bash
# Listar contenedores
az cosmosdb sql container list \
  --account-name cloudeduhub-cosmos \
  --database-name CloudEduHub \
  --resource-group CloudEduHub-RG
```

## 🧪 Testing

### Tests Locales

```powershell
cd backend
.\venv\Scripts\Activate.ps1
pip install pytest pytest-cov
pytest tests/ -v
```

### Tests en Pipeline

Los tests se ejecutan automáticamente en el pipeline de CI antes del deployment.

## 🐛 Troubleshooting

### Error: "Cosmos DB credentials not found"
- Verifica `local.settings.json` o variables de entorno
- Asegúrate de que las credenciales sean correctas

### Error: "Container not found"
- Los contenedores se crean automáticamente al primer uso
- Verifica los logs de la Function App

### Error en Pipeline: "Deployment failed"
- Verifica que todos los secrets estén configurados
- Revisa los logs en GitHub Actions
- Asegúrate de que el Service Principal tenga permisos

### Backend no se conecta a Cosmos DB
- Verifica el endpoint y la clave
- Revisa el firewall de Cosmos DB
- Verifica que la Function App tenga acceso a Cosmos DB

## 📚 Próximos Pasos

1. ✅ Configurar Cosmos DB usando `setup_cosmos.ps1`
2. ✅ Configurar secrets en GitHub
3. ✅ Hacer push a `main` para activar el pipeline
4. ✅ Verificar el deployment en Azure Portal
5. ✅ Probar los endpoints

## 🔗 Recursos

- [Documentación Azure Functions Python](https://docs.microsoft.com/azure/azure-functions/functions-reference-python)
- [Azure Cosmos DB Python SDK](https://docs.microsoft.com/python/api/overview/azure/cosmos-readme)
- [GitHub Actions para Azure](https://github.com/azure/actions)
- [Guía de Setup Completa](./SETUP_AZURE.md)

