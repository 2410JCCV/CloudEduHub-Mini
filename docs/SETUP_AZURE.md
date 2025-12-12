# 🚀 Guía de Configuración - Azure Functions + Cosmos DB + Pipeline

Esta guía te ayudará a configurar la integración completa de Azure Functions, Cosmos DB y el pipeline de CI/CD.

## 📋 Prerequisitos

1. Cuenta de Azure activa
2. Azure CLI instalado
3. GitHub Actions habilitado en tu repositorio
4. Permisos para crear recursos en Azure

## 🔧 Paso 1: Crear Recursos en Azure

### 1.1 Crear Resource Group

```bash
az group create \
  --name CloudEduHub-RG \
  --location eastus
```

### 1.2 Crear Cosmos DB Account

```bash
# Crear cuenta de Cosmos DB
az cosmosdb create \
  --name cloudeduhub-cosmos \
  --resource-group CloudEduHub-RG \
  --default-consistency-level Session \
  --locations regionName=eastus failoverPriority=0

# Obtener endpoint y keys
az cosmosdb show \
  --name cloudeduhub-cosmos \
  --resource-group CloudEduHub-RG \
  --query documentEndpoint

az cosmosdb keys list \
  --name cloudeduhub-cosmos \
  --resource-group CloudEduHub-RG \
  --query primaryMasterKey -o tsv
```

### 1.3 Crear Azure Function App

```bash
# Crear Storage Account (requerido para Functions)
az storage account create \
  --name cloudeduhubstorage \
  --resource-group CloudEduHub-RG \
  --location eastus \
  --sku Standard_LRS

# Crear Function App
az functionapp create \
  --name cloudeduhub-backend \
  --resource-group CloudEduHub-RG \
  --storage-account cloudeduhubstorage \
  --consumption-plan-location eastus \
  --runtime python \
  --runtime-version 3.11 \
  --functions-version 4
```

## 🔐 Paso 2: Configurar Secrets en GitHub

Ve a tu repositorio en GitHub → Settings → Secrets and variables → Actions

Agrega los siguientes secrets:

### Secrets Requeridos:

1. **AZURE_CREDENTIALS**
   ```bash
   # Generar Service Principal
   az ad sp create-for-rbac --name "CloudEduHub-SP" \
     --role contributor \
     --scopes /subscriptions/{subscription-id}/resourceGroups/CloudEduHub-RG \
     --sdk-auth
   ```
   Copia el JSON completo y pégalo en el secret `AZURE_CREDENTIALS`

2. **AZURE_FUNCTIONAPP_NAME**
   ```
   cloudeduhub-backend
   ```

3. **AZURE_RESOURCE_GROUP**
   ```
   CloudEduHub-RG
   ```

4. **AZURE_FUNCTIONAPP_PUBLISH_PROFILE**
   ```bash
   # Obtener publish profile
   az functionapp deployment list-publishing-profiles \
     --name cloudeduhub-backend \
     --resource-group CloudEduHub-RG \
     --xml
   ```
   Copia el contenido XML completo

5. **COSMOS_DB_ENDPOINT**
   ```
   https://cloudeduhub-cosmos.documents.azure.com:443/
   ```

6. **COSMOS_DB_KEY**
   ```
   (La clave primaria obtenida en el paso 1.2)
   ```

7. **COSMOS_DB_DATABASE**
   ```
   CloudEduHub
   ```

## 📝 Paso 3: Configurar Variables de Entorno Localmente

### Para desarrollo local:

1. Copia el archivo de ejemplo:
   ```bash
   cp backend/.env.example backend/.env
   ```

2. Edita `backend/.env` con tus credenciales:
   ```env
   COSMOS_DB_ENDPOINT=https://cloudeduhub-cosmos.documents.azure.com:443/
   COSMOS_DB_KEY=tu-clave-primaria
   COSMOS_DB_DATABASE=CloudEduHub
   ```

3. O configura `backend/local.settings.json`:
   ```json
   {
     "Values": {
       "COSMOS_DB_ENDPOINT": "tu-endpoint",
       "COSMOS_DB_KEY": "tu-clave",
       "COSMOS_DB_DATABASE": "CloudEduHub"
     }
   }
   ```

## 🚀 Paso 4: Configurar Application Settings en Azure

```bash
az functionapp config appsettings set \
  --name cloudeduhub-backend \
  --resource-group CloudEduHub-RG \
  --settings \
    COSMOS_DB_ENDPOINT="https://cloudeduhub-cosmos.documents.azure.com:443/" \
    COSMOS_DB_KEY="tu-clave" \
    COSMOS_DB_DATABASE="CloudEduHub" \
    FUNCTIONS_WORKER_RUNTIME="python" \
    AzureWebJobsFeatureFlags="EnableWorkerIndexing"
```

## ✅ Paso 5: Verificar la Configuración

### Verificar Cosmos DB:

```bash
# Listar bases de datos
az cosmosdb sql database list \
  --account-name cloudeduhub-cosmos \
  --resource-group CloudEduHub-RG
```

### Verificar Function App:

```bash
# Ver configuración
az functionapp config show \
  --name cloudeduhub-backend \
  --resource-group CloudEduHub-RG

# Probar endpoint
curl https://cloudeduhub-backend.azurewebsites.net/api/health
```

## 🔄 Paso 6: Activar el Pipeline

1. Haz push a la rama `main`:
   ```bash
   git add .
   git commit -m "Configure Azure Functions and Cosmos DB integration"
   git push origin main
   ```

2. El pipeline se ejecutará automáticamente en GitHub Actions

3. Verifica el deployment en:
   - GitHub Actions → Workflows
   - Azure Portal → Function App → Deployment Center

## 📊 Estructura de Datos en Cosmos DB

El sistema crea automáticamente los siguientes contenedores:

- **tasks**: Tareas de usuarios (partition key: userId)
- **users**: Información de usuarios (partition key: id)
- **courses**: Cursos disponibles (partition key: id)
- **content**: Contenido educativo (partition key: id)
- **enrollments**: Inscripciones (partition key: userId)

## 🧪 Testing Local

```bash
cd backend
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt

# Configurar variables de entorno
$env:COSMOS_DB_ENDPOINT="tu-endpoint"
$env:COSMOS_DB_KEY="tu-clave"
$env:COSMOS_DB_DATABASE="CloudEduHub"

# Iniciar Functions
func start
```

## 🐛 Troubleshooting

### Error: "Cosmos DB credentials not found"
- Verifica que las variables de entorno estén configuradas
- Revisa `local.settings.json` o `.env`

### Error: "Container not found"
- Los contenedores se crean automáticamente al iniciar
- Verifica los logs de la Function App

### Error en el Pipeline
- Verifica que todos los secrets estén configurados
- Revisa los logs en GitHub Actions
- Asegúrate de que el Service Principal tenga permisos

## 📚 Recursos Adicionales

- [Azure Functions Python Documentation](https://docs.microsoft.com/azure/azure-functions/functions-reference-python)
- [Azure Cosmos DB Python SDK](https://docs.microsoft.com/python/api/overview/azure/cosmos-readme)
- [GitHub Actions for Azure](https://github.com/azure/actions)

