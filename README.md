# CloudEduHub — Interfaz local

Esta carpeta contiene una interfaz gráfica estática diseñada para ejecutarse localmente en Windows.

Cómo usar
- Abrir la interfaz: haz doble clic en `index.html` en el explorador de archivos.
- Alternativa (CLI mínimo): abre PowerShell en la carpeta y ejecuta `./run_gui.ps1` o haz doble clic en `run_gui.ps1`.

API local y demo
- La carpeta `azure_functions` contiene funciones demo (login, tasks, teams_sync) que se pueden ejecutar localmente.
- Para mejor rendimiento en Windows con OneDrive, usa `start_api_localcopy.ps1` (crea una copia en `%TEMP%` y arranca el shim Express allí). Esto evita latencias de OneDrive.

Demo credentials
- Usuario: `demo`  Password: `demo` (login demo devuelve un token JWT para usar las APIs)

Notas
- `teams_sync` es una simulación que escribe en `azure_functions/data/teams_sync.log` o en la copia temporal que se use localmente.
- Para desplegar a Azure Functions real, configura la acción de CI `/.github/workflows/deploy-azure-functions.yml` con los secretos de Azure.

Integración con Azure AD (pasos)
1. Ve al portal Azure -> Azure Active Directory -> App registrations -> New registration.
2. Anota el `Application (client) ID` y `Directory (tenant) ID`.
3. En 'Authentication' agrega una plataforma Web con redirect URI si vas a usar OAuth interactive flows.
4. Crea un client secret (si vas a usar server-to-server flows) y guarda el valor en `AZURE_CLIENT_SECRET`.
5. En tu repositorio GitHub, añade los secrets: `AZURE_CREDENTIALS` (json para login), `AZURE_FUNCTIONAPP_NAME`.
6. Para habilitar la validación de tokens en el shim/CI, establece `REQUIRE_AZURE_AUTH=true` y `AZURE_TENANT_ID` en los secretos/entorno.

Cosmos DB (persistencia)
- Crea una cuenta Cosmos DB (Core/SQL). Anota `COSMOS_DB_ENDPOINT`, `COSMOS_DB_KEY`, `COSMOS_DB_DATABASE` y `COSMOS_DB_CONTAINER`.
- Añade estas variables al entorno (o a GitHub Actions secrets) para que la función `tasks` use Cosmos en vez del almacenamiento local.

Despliegue a Functions
- El workflow `/.github/workflows/deploy-azure-functions-complete.yml` está preparado como plantilla y requiere que pongas los secrets `AZURE_CREDENTIALS` y `AZURE_FUNCTIONAPP_NAME`.


Detalles
- La interfaz es 100% estática: `index.html`, `styles.css`, `app.js`.
- No hay contenedores ni dependencias externas. Funciona offline.

Soporte
- Si quieres que también incluya un pequeño servidor local (por ejemplo con Python) dímelo y lo añado.
# CloudEduHub-Mini

> Plataforma educativa en la nube con integración Azure

## 🚀 Inicio Rápido

```powershell
.\start.ps1
```

O desde la carpeta scripts:

```powershell
.\scripts\start.ps1
```

## 📁 Estructura del Proyecto

El proyecto está organizado en las siguientes carpetas:

- **`frontend/`** - Interfaz de usuario (HTML, CSS, JavaScript)
- **`backend/`** - Backend Python (Azure Functions)
- **`scripts/`** - Scripts de gestión y utilidades
- **`docs/`** - Documentación del proyecto
- **`temp/`** - Archivos temporales

Ver `ESTRUCTURA_PROYECTO.md` para más detalles.

## 📚 Documentación

Toda la documentación está en la carpeta `docs/`:

- `COMO_EJECUTAR.md` - Guía de inicio
- `INTEGRACION_AZURE.md` - Integración con Azure
- `SOLUCION_PROBLEMAS.md` - Solución de problemas comunes

## 🔧 Scripts Disponibles

Ver `scripts/README.md` para la lista completa de scripts.

---

# CloudEduHub-Mini

Proyecto: CloudEduHub Mini — Plataforma Educativa Híbrida (implementación mínima para sprint de 3 días).

Objetivo rápido:
- Reproducir el plan de la asignación (3 días) en este repositorio.
- Proveer scaffolding inicial: frontend (React), backend (Azure Functions placeholder), infraestructura (ARM/placeholder) y CI (GitHub Actions).

Estructura propuesta (inicial):
- `frontend/` — React app (ya creada en parte)
- `backend/` — Azure Functions / API (scaffold existente)
- `infra/` — plantillas ARM/ARM Bicep (placeholder)
- `docs/` — prompts IA y documentación del sprint

Comandos rápidos para desarrollo (backend local):
```powershell
cd backend
# activar venv (si ya creado con Python 3.11)
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
# arrancar Azure Functions (puerto 7072 recomendado si 7071 ocupado)
func start --script-root "${PWD}" --port 7072 --verbose
```

Frontend (si usas Vite):
```powershell
cd frontend
npm install
npm run dev
# abre http://localhost:5173
```

Siguientes pasos que puedo ejecutar ahora (elige):
1) Crear respaldo ZIP del repo y eliminar/limpiar todo lo que quieras.
2) Integrar frontend para llamar al backend (proxy Vite o fetch directo).
3) Generar ARM template funcional para despliegue rápido en Azure Student.
4) Crear GitHub Actions CI/CD minimal.

Si no indicas, continuaré creando la documentación de prompts IA y un CI básico.
# 🎓 CloudEduHub-Mini

Plataforma educativa en la nube 100% serverless. Una solución moderna, escalable y segura para gestionar cursos, estudiantes y contenido educativo en Azure.

## 📋 Tabla de Contenidos

- [Características](#características)
- [Arquitectura](#arquitectura)
- [Estructura del Proyecto](#estructura-del-proyecto)
- [Inicio Rápido](#inicio-rápido)
- [Desarrollo](#desarrollo)
- [Despliegue](#despliegue)
- [Documentación](#documentación)

## ✨ Características

- ✅ **100% Cloud Native** - Serverless sin VMs ni contenedores
- ✅ **Interfaz Gráfica Moderna** - React con componentes responsivos
- ✅ **Escalabilidad Automática** - Azure Functions y Cosmos DB
- ✅ **Seguridad Empresarial** - Azure AD B2C y encriptación
- ✅ **Alto Rendimiento** - Distribución global con baja latencia
- ✅ **Monitoreo Completo** - Application Insights y logs centralizados

## 🏗️ Arquitectura

```
┌─────────────────────────────────────────────────────────┐
│              Azure Static Web Apps                      │
│         (Frontend React - SPA)                          │
└────────────────┬────────────────────────────────────────┘
                 │
                 │ HTTPS
                 ▼
┌─────────────────────────────────────────────────────────┐
│           Azure API Management                          │
│         (Gateway & Rate Limiting)                       │
└────────────────┬────────────────────────────────────────┘
                 │
      ┌──────────┼──────────┐
      │          │          │
      ▼          ▼          ▼
┌──────────┐ ┌──────────┐ ┌──────────┐
│Functions │ │Functions │ │Functions │
│  Users   │ │ Courses  │ │ Content  │
└──────────┘ └──────────┘ └──────────┘
      │          │          │
      └──────────┼──────────┘
                 │
                 ▼
      ┌──────────────────────┐
      │  Azure Cosmos DB     │
      │  (Global Database)   │
      └──────────────────────┘
                 │
      ┌──────────┼──────────┐
      │          │          │
      ▼          ▼          ▼
┌──────────┐ ┌──────────┐ ┌──────────┐
│ Blob     │ │Azure AD  │ │App       │
│ Storage  │ │ B2C      │ │Insights  │
└──────────┘ └──────────┘ └──────────┘
```

## 📁 Estructura del Proyecto

```
CloudEduHub-Mini/
├── infra/                           # Infraestructura como Código
│   ├── azuredeploy.json            # Plantilla ARM
│   └── azuredeploy.parameters.json # Parámetros
│
├── backend/                         # Azure Functions (API)
│   ├── functions/
│   │   ├── users/                  # Gestión de usuarios
│   │   ├── courses/                # Gestión de cursos
│   │   └── content/                # Gestión de contenido
│   ├── shared/                     # Código compartido
│   ├── tests/                      # Tests unitarios
│   ├── host.json
│   ├── requirements.txt
│   └── README.md
│
├── frontend/                        # React SPA
│   ├── public/
│   ├── src/
│   │   ├── components/
│   │   │   ├── Dashboard/
│   │   │   ├── Courses/
│   │   │   ├── Users/
│   │   │   └── Auth/
│   │   ├── pages/
│   │   ├── services/
│   │   ├── hooks/
│   │   ├── styles/
│   │   ├── App.jsx
│   │   └── main.jsx
│   ├── staticwebapp.config.json
│   ├── package.json
│   └── README.md
│
├── docs/                            # Documentación
│   ├── architecture/
│   │   ├── cloud-architecture.md   # Descripción arquitectura
│   │   ├── cloud-architecture.png  # Diagrama
│   │   └── cloud-architecture.drawio
│   ├── planning/
│   │   ├── diagnosis.md            # Diagnóstico del proyecto
│   │   ├── gantt-chart.png         # Cronograma
│   │   └── requirements.md         # Requisitos
│   └── prompts/                    # Archivo de prompts usados
│       └── prompt-history.md
│
├── tests/                          # Tests integración
│   ├── e2e/
│   ├── integration/
│   └── README.md
│
├── .gitignore
├── README.md                       # Este archivo
└── CONTRIBUTING.md
```

## 🚀 Inicio Rápido

### Requisitos Previos

- [Node.js 18+](https://nodejs.org/)
- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli)
- [Azure Functions Core Tools](https://docs.microsoft.com/azure/azure-functions/functions-run-local)
- Cuenta de Azure activa

### Instalación Local

1. **Clonar repositorio**
```bash
git clone https://github.com/2410JCCV/CloudEduHub-Mini.git
cd CloudEduHub-Mini
```

2. **Frontend**
```bash
cd frontend
npm install
npm run dev
```

3. **Backend**
```bash
cd ../backend
pip install -r requirements.txt
func start
```

## 💻 Desarrollo

### Backend (Azure Functions)

```bash
cd backend

# Crear nueva función
func new --name MyFunction --template "HTTP trigger"

# Ejecutar localmente
func start

# Tests
pytest
```

### Frontend (React)

```bash
cd frontend

# Dev con hot reload
npm run dev

# Build producción
npm run build

# Tests
npm run test
```

## 🌐 Despliegue

### Despliegue Automático (CI/CD)

El proyecto incluye GitHub Actions para despliegue automático:

1. Push a `main` → Deploy automático
2. Validación de tests
3. Despliegue a Azure

### Despliegue Manual

```bash
# Login a Azure
az login

# Desplegar infraestructura
az deployment group create \
  --resource-group CloudEduHub-RG \
  --template-file infra/azuredeploy.json \
  --parameters infra/azuredeploy.parameters.json

# Desplegar frontend
az staticwebapp create \
  --name cloudedu-frontend \
  --resource-group CloudEduHub-RG \
  --source https://github.com/2410JCCV/CloudEduHub-Mini.git \
  --branch main \
  --app-location frontend

# Desplegar backend
func azure functionapp publish cloudedu-backend
```

## 📚 Documentación

- **[Arquitectura Cloud](./docs/architecture/cloud-architecture.md)** - Descripción técnica detallada
- **[Guía de Desarrollo](./docs/planning/development-guide.md)** - Cómo contribuir
- **[Diagnóstico](./docs/planning/diagnosis.md)** - Análisis del proyecto
- **[API Reference](./backend/README.md)** - Documentación de endpoints
- **[Frontend Guide](./frontend/README.md)** - Componentes y estructura

## 🔐 Seguridad

- ✅ Azure AD B2C para autenticación
- ✅ Encriptación en tránsito (HTTPS/TLS)
- ✅ Encriptación en reposo (Cosmos DB)
- ✅ Firewall y NSG configurados
- ✅ Secrets en Azure Key Vault

## 📊 Monitoreo

- Application Insights para telemetría
- Azure Monitor para métricas
- Log Analytics para análisis
- Alertas automáticas configuradas

## 🤝 Contribuir

Las contribuciones son bienvenidas. Por favor:

1. Fork el proyecto
2. Crea una rama (`git checkout -b feature/AmazingFeature`)
3. Commit cambios (`git commit -m 'Add AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo licencia MIT. Ver `LICENSE` para más detalles.

## 📧 Contacto

- **Autor**: Juan Carlos Carrillo Viveros Y Ronzón Reyes Zaira Guadalupe
- **Email**: info@cloudedu.dev
- **GitHub**: [@2410JCCV](https://github.com/2410JCCV)

---

**Última actualización**: Diciembre 2025

Hecho con ❤️ para la educación en la nube
