# Backend - CloudEduHub Mini

Instrucciones rápidas para desarrollar y probar el backend localmente (Azure Functions Python):

1. Asegúrate de tener Python 3.11 instalado y `func` (Azure Functions Core Tools).
2. Crear y activar virtualenv:
```powershell
cd backend
py -3.11 -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```
3. Arrancar Azure Functions:
```powershell
func start --script-root "${PWD}" --port 7072 --verbose
```

Nota: en este repo ya hay un endpoint de salud en `/api/health` (usa el puerto 7072 si 7071 está ocupado).
# 🔧 Backend - Azure Functions

Backend serverless de CloudEduHub-Mini. API REST implementada con Azure Functions en Python.

## 📋 Estructura

```
backend/
├── functions/                   # Azure Functions
│   ├── users/
│   │   ├── __init__.py
│   │   ├── function_app.py
│   │   └── tests/
│   ├── courses/
│   │   ├── __init__.py
│   │   ├── function_app.py
│   │   └── tests/
│   └── content/
│       ├── __init__.py
│       ├── function_app.py
│       └── tests/
├── shared/                      # Código compartido
│   ├── __init__.py
│   ├── auth.py                 # Autenticación
│   ├── database.py             # Cosmos DB client
│   ├── storage.py              # Blob Storage client
│   ├── errors.py               # Excepciones custom
│   └── utils.py                # Funciones utilitarias
├── tests/                      # Tests integración
│   ├── __init__.py
│   ├── conftest.py
│   └── test_*.py
├── host.json                   # Configuración Functions
├── local.settings.json         # Settings locales (NO commitear)
├── requirements.txt            # Dependencias Python
├── .funcignore
├── .gitignore
└── README.md
```

## 🚀 Inicio Rápido

### Requisitos
- Python 3.11+
- Azure Functions Core Tools
- pip

### Instalación

```bash
cd backend

# Crear virtual environment
python -m venv venv
source venv/bin/activate  # En Windows: venv\\Scripts\\activate

# Instalar dependencias
pip install -r requirements.txt
```

### Desarrollo Local

```bash
# Ejecutar Functions localmente
func start

# O con watch mode
func start --verbose
```

API estará disponible en `http://localhost:7071/api/`

## 📚 API Endpoints

### Usuarios
- `GET /api/users` - Listar usuarios
- `GET /api/users/{id}` - Obtener usuario
- `POST /api/users` - Crear usuario
- `PUT /api/users/{id}` - Actualizar usuario
- `DELETE /api/users/{id}` - Eliminar usuario

### Cursos
- `GET /api/courses` - Listar cursos
- `GET /api/courses/{id}` - Obtener curso
- `POST /api/courses` - Crear curso
- `PUT /api/courses/{id}` - Actualizar curso
- `DELETE /api/courses/{id}` - Eliminar curso

### Contenido
- `GET /api/content` - Listar contenido
- `POST /api/content` - Subir contenido
- `DELETE /api/content/{id}` - Eliminar contenido

## 🔐 Autenticación

Todas las funciones requieren token JWT en header:

```bash
Authorization: Bearer <jwt_token>
```

Token obtenido de Azure AD B2C.

## 🗄️ Base de Datos

### Cosmos DB Connection

```python
from shared.database import CosmosDBClient

client = CosmosDBClient()
# Usar client para queries
```

### Esquema

**Collections:**
- `students` - Información de estudiantes
- `courses` - Información de cursos
- `content` - Contenido educativo
- `enrollments` - Inscripciones

## 📝 Testing

```bash
# Ejecutar tests
pytest

# Con cobertura
pytest --cov=.

# Tests específicos
pytest tests/test_users.py
```

## 🔄 CI/CD

Deployments automáticos con GitHub Actions:
1. Push a `main` dispara workflow
2. Tests se ejecutan automáticamente
3. Si pasan, deploy a Azure Functions

Ver `.github/workflows/` para configuración.

## 📊 Monitoring

### Logs
```bash
# Ver logs localmente
func logs stream

# En Azure Portal
# → Function App → Log Stream
```

### Métricas
- Application Insights
- Azure Monitor
- Custom metrics en cada función

## 🐛 Troubleshooting

### Cold Start
- Usar Premium Plan para reducir cold start
- Implementar warm-up triggers

### Rate Limiting
- Implementado en API Management
- Límites: 1000 req/min por usuario

### Errores Cosmos DB
- Revisar RU/s suficientes
- Verificar partition key distribución
- Chequear índices

## 📖 Referencias

- [Azure Functions Documentation](https://docs.microsoft.com/azure/azure-functions/)
- [Cosmos DB Python SDK](https://github.com/Azure/azure-sdk-for-python/tree/main/sdk/cosmos)
- [Azure SDK for Python](https://docs.microsoft.com/python/api/overview/azure/)

---

**Versión**: 1.0  
**Runtime**: Python 3.11  
**Framework**: Azure Functions v4
