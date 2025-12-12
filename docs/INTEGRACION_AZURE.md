# 🔷 Integración Completa de Azure - CloudEduHub

## ✅ Servicios Azure Integrados

### 1. **Azure Cosmos DB** ✅
- Base de datos NoSQL global
- Almacenamiento de tareas, cursos, usuarios
- Queries SQL sobre JSON
- Escalado automático

### 2. **Azure Blob Storage** ✅
- Almacenamiento de archivos
- Contenedores: `course-content`, `user-uploads`, `course-images`
- URLs públicas para acceso a archivos
- Integración completa en el backend

### 3. **Azure AD Authentication** ✅
- Autenticación con Azure Active Directory
- Verificación de tokens JWT
- Información de usuario desde tokens
- Soporte para desarrollo y producción

### 4. **Application Insights** ✅
- Monitoreo y telemetría
- Tracking de eventos personalizados
- Métricas y excepciones
- Logs centralizados

### 5. **Azure Functions** ✅
- Backend serverless
- Endpoints REST API
- Escalado automático
- Integración con todos los servicios

## 📋 Configuración de Variables de Entorno

### Para Desarrollo Local (`backend/local.settings.json`)

```json
{
  "Values": {
    "FUNCTIONS_WORKER_RUNTIME": "python",
    "AzureWebJobsStorage": "UseDevelopmentStorage=true",
    
    "COSMOS_DB_ENDPOINT": "https://tu-cuenta.documents.azure.com:443/",
    "COSMOS_DB_KEY": "tu-clave-primaria",
    "COSMOS_DB_DATABASE": "CloudEduHub",
    
    "AZURE_STORAGE_CONNECTION_STRING": "DefaultEndpointsProtocol=https;AccountName=...",
    "AZURE_STORAGE_ACCOUNT_URL": "https://tu-cuenta.blob.core.windows.net",
    
    "AZURE_TENANT_ID": "tu-tenant-id",
    "AZURE_CLIENT_ID": "tu-client-id",
    "AZURE_CLIENT_SECRET": "tu-client-secret",
    
    "APPLICATIONINSIGHTS_CONNECTION_STRING": "InstrumentationKey=...",
    "APPLICATIONINSIGHTS_INSTRUMENTATION_KEY": "tu-instrumentation-key"
  }
}
```

### Para Producción (Azure Portal)

Configura estas variables en: **Function App → Configuration → Application settings**

## 🚀 Configuración Paso a Paso

### 1. Azure Cosmos DB

```bash
# Crear cuenta
az cosmosdb create \
  --name cloudeduhub-cosmos \
  --resource-group CloudEduHub-RG \
  --default-consistency-level Session

# Obtener credenciales
az cosmosdb show --name cloudeduhub-cosmos --resource-group CloudEduHub-RG --query documentEndpoint
az cosmosdb keys list --name cloudeduhub-cosmos --resource-group CloudEduHub-RG --query primaryMasterKey
```

### 2. Azure Blob Storage

```bash
# Crear Storage Account
az storage account create \
  --name cloudeduhubstorage \
  --resource-group CloudEduHub-RG \
  --location eastus \
  --sku Standard_LRS

# Obtener connection string
az storage account show-connection-string \
  --name cloudeduhubstorage \
  --resource-group CloudEduHub-RG
```

### 3. Azure AD (Opcional)

```bash
# Crear App Registration
az ad app create \
  --display-name "CloudEduHub" \
  --web-redirect-uris "https://tu-app.azurewebsites.net/.auth/login/aad/callback"

# Crear Service Principal
az ad sp create --id <app-id>
```

### 4. Application Insights

```bash
# Crear Application Insights
az monitor app-insights component create \
  --app cloudeduhub-insights \
  --location eastus \
  --resource-group CloudEduHub-RG

# Obtener connection string
az monitor app-insights component show \
  --app cloudeduhub-insights \
  --resource-group CloudEduHub-RG \
  --query connectionString
```

## 📝 Uso en el Código

### Cosmos DB

```python
from shared.database import get_db_client

db = get_db_client()
# Crear item
db.create_item("courses", course_data)
# Leer item
course = db.read_item("courses", course_id, partition_key)
# Query
courses = db.query_items("courses", "SELECT * FROM c WHERE c.level = @level", 
                         [{"name": "@level", "value": "beginner"}])
```

### Blob Storage

```python
from shared.storage import get_storage_client

storage = get_storage_client()
# Subir archivo
url = storage.upload_file("course-content", "file.pdf", file_data, "application/pdf")
# Descargar archivo
data = storage.download_file("course-content", "file.pdf")
# Obtener URL
url = storage.get_file_url("course-content", "file.pdf")
```

### Azure AD

```python
from shared.auth import get_auth_client

auth = get_auth_client()
# Verificar token
user_info = auth.get_user_info(token)
# Obtener información
user_id = user_info["id"]
email = user_info["email"]
```

### Application Insights

```python
from shared.monitoring import get_monitoring

monitoring = get_monitoring()
# Track evento
monitoring.track_event("course_created", {"course_id": "123"})
# Track métrica
monitoring.track_metric("courses_count", 10)
# Track excepción
monitoring.track_exception(exception, {"context": "course_creation"})
```

## 🔧 Script de Configuración Automática

Ejecuta:

```powershell
.\setup_cosmos.ps1
```

Este script configura Cosmos DB automáticamente.

## 📊 Estado de los Servicios

El endpoint `/api/health` ahora muestra el estado de todos los servicios:

```json
{
  "status": "healthy",
  "services": {
    "database": "connected",
    "storage": "connected",
    "authentication": "enabled",
    "monitoring": "enabled"
  }
}
```

## 🎯 Próximos Pasos

1. ✅ Configurar Cosmos DB
2. ✅ Configurar Blob Storage
3. ⚙️ Configurar Azure AD (opcional)
4. ⚙️ Configurar Application Insights
5. 🚀 Desplegar a Azure

## 📚 Documentación

- [Azure Cosmos DB Python SDK](https://docs.microsoft.com/python/api/overview/azure/cosmos-readme)
- [Azure Blob Storage Python SDK](https://docs.microsoft.com/python/api/overview/azure/storage-blob-readme)
- [Azure AD Authentication](https://docs.microsoft.com/azure/active-directory/develop/)
- [Application Insights](https://docs.microsoft.com/azure/azure-monitor/app/app-insights-overview)

