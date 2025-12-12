# 🔧 Guía Rápida - Configurar Azure en CloudEduHub

## 🚀 Configuración Rápida (5 minutos)

### Paso 1: Cosmos DB (Obligatorio para persistencia)

```powershell
.\setup_cosmos.ps1
```

O manualmente:
```bash
az cosmosdb create --name cloudeduhub-cosmos --resource-group CloudEduHub-RG
az cosmosdb keys list --name cloudeduhub-cosmos --resource-group CloudEduHub-RG --query primaryMasterKey
```

Luego edita `backend/local.settings.json`:
```json
{
  "Values": {
    "COSMOS_DB_ENDPOINT": "https://cloudeduhub-cosmos.documents.azure.com:443/",
    "COSMOS_DB_KEY": "tu-clave-aqui"
  }
}
```

### Paso 2: Blob Storage (Opcional - para archivos)

```bash
az storage account create --name cloudeduhubstorage --resource-group CloudEduHub-RG
az storage account show-connection-string --name cloudeduhubstorage --resource-group CloudEduHub-RG
```

Agrega a `backend/local.settings.json`:
```json
{
  "Values": {
    "AZURE_STORAGE_CONNECTION_STRING": "DefaultEndpointsProtocol=https;AccountName=..."
  }
}
```

### Paso 3: Application Insights (Opcional - para monitoreo)

```bash
az monitor app-insights component create --app cloudeduhub-insights --resource-group CloudEduHub-RG
az monitor app-insights component show --app cloudeduhub-insights --resource-group CloudEduHub-RG --query connectionString
```

Agrega a `backend/local.settings.json`:
```json
{
  "Values": {
    "APPLICATIONINSIGHTS_CONNECTION_STRING": "InstrumentationKey=..."
  }
}
```

## ✅ Verificar Configuración

Ejecuta:
```powershell
.\start.ps1
```

Luego visita: `http://localhost:7071/api/health`

Deberías ver:
```json
{
  "services": {
    "database": "connected",
    "storage": "connected" o "disconnected",
    "authentication": "enabled" o "disabled",
    "monitoring": "enabled" o "disabled"
  }
}
```

## 🎯 Funcionalidades por Servicio

| Servicio | Funcionalidad | Estado |
|----------|---------------|--------|
| Cosmos DB | Persistencia de datos | ✅ Requerido |
| Blob Storage | Subida de archivos | ⚙️ Opcional |
| Azure AD | Autenticación | ⚙️ Opcional |
| App Insights | Monitoreo | ⚙️ Opcional |

## 📝 Notas

- **Sin Cosmos DB**: Los datos se guardan en memoria (se pierden al reiniciar)
- **Sin Blob Storage**: No se pueden subir archivos
- **Sin Azure AD**: Se usa autenticación simple
- **Sin App Insights**: No hay monitoreo avanzado

## 🔗 Más Información

Ver `INTEGRACION_AZURE.md` para documentación completa.

