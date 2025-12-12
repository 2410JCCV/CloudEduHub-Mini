# 📊 Documentación - Pruebas de Carga

## 📋 Índice

1. [Introducción](#introducción)
2. [Objetivos](#objetivos)
3. [Scripts Disponibles](#scripts-disponibles)
4. [Cómo Ejecutar las Pruebas](#cómo-ejecutar-las-pruebas)
5. [Endpoints Disponibles](#endpoints-disponibles)
6. [Métricas y Resultados](#métricas-y-resultados)
7. [Escenarios de Prueba](#escenarios-de-prueba)
8. [Mejores Prácticas](#mejores-prácticas)
9. [Herramientas Adicionales](#herramientas-adicionales)
10. [Interpretación de Resultados](#interpretación-de-resultados)
11. [Troubleshooting](#troubleshooting)

---

## 🎯 Introducción

Las pruebas de carga son esenciales para evaluar el rendimiento, la estabilidad y la capacidad de respuesta de la aplicación CloudEduHub-Mini bajo diferentes condiciones de uso. Estas pruebas nos permiten:

- Identificar cuellos de botella en el sistema
- Validar que la aplicación puede manejar la carga esperada
- Medir tiempos de respuesta y latencia
- Detectar problemas de rendimiento antes del despliegue en producción

## 🎯 Objetivos

### Objetivos de Rendimiento

- **Latencia promedio**: < 300ms para operaciones básicas (GET)
- **Latencia máxima**: < 1000ms para el 95% de las peticiones
- **Tasa de éxito**: > 99% de las peticiones deben completarse exitosamente
- **Throughput**: Capacidad de manejar al menos 50-100 peticiones concurrentes

### Objetivos de Estabilidad

- El sistema debe mantener su rendimiento bajo carga sostenida
- No debe haber pérdida de datos durante las pruebas
- Los errores deben ser manejados correctamente sin afectar otras peticiones

---

## 📜 Scripts Disponibles

### 1. `scripts/load_test.ps1`

Script principal para pruebas de carga básicas. Realiza solicitudes secuenciales a un endpoint específico y calcula métricas de latencia.

**Características:**
- Pruebas secuenciales (una petición a la vez)
- Cálculo de latencia promedio y máxima
- Configurable mediante parámetros
- Validación automática de objetivos de rendimiento

**Parámetros:**
- `-requests`: Número de peticiones a realizar (default: 50)
- `-url`: URL del endpoint a probar (default: `http://localhost:8001/api/tasks`)

**Ejemplo de uso:**
```powershell
# Prueba básica con valores por defecto
.\scripts\load_test.ps1

# Prueba con 100 peticiones
.\scripts\load_test.ps1 -requests 100

# Probar endpoint específico
.\scripts\load_test.ps1 -requests 50 -url "http://localhost:7071/api/courses"
```

---

## 🚀 Cómo Ejecutar las Pruebas

### Prerequisitos

1. **Backend en ejecución**: El backend debe estar corriendo antes de ejecutar las pruebas
   ```powershell
   # Iniciar el backend
   .\scripts\start.ps1
   
   # O solo el backend
   .\scripts\start_backend_simple.ps1
   ```

2. **Verificar que el backend responde**:
   ```powershell
   # Verificar health check
   Invoke-RestMethod -Uri "http://localhost:7071/api/health"
   ```

### Pasos para Ejecutar

1. **Abrir PowerShell** en la carpeta raíz del proyecto

2. **Ejecutar el script de pruebas**:
   ```powershell
   .\scripts\load_test.ps1 -requests 50 -url "http://localhost:7071/api/tasks"
   ```

3. **Esperar a que termine** y revisar los resultados

### Ejecución desde la Carpeta `scripts/`

Si estás en la carpeta `scripts/`:
```powershell
cd scripts
.\load_test.ps1 -requests 100
```

---

## 🔌 Endpoints Disponibles

### Endpoints para Pruebas de Carga

#### 1. Health Check
- **URL**: `http://localhost:7071/api/health`
- **Método**: GET
- **Descripción**: Endpoint ligero para verificar disponibilidad del servicio
- **Uso recomendado**: Pruebas de latencia básica

```powershell
.\scripts\load_test.ps1 -requests 100 -url "http://localhost:7071/api/health"
```

#### 2. Obtener Tareas
- **URL**: `http://localhost:7071/api/tasks`
- **Método**: GET
- **Descripción**: Obtiene todas las tareas del usuario
- **Uso recomendado**: Pruebas de consulta a base de datos

```powershell
.\scripts\load_test.ps1 -requests 50 -url "http://localhost:7071/api/tasks"
```

#### 3. Obtener Cursos
- **URL**: `http://localhost:7071/api/courses`
- **Método**: GET
- **Descripción**: Obtiene todos los cursos disponibles
- **Uso recomendado**: Pruebas de consulta con datos más complejos

```powershell
.\scripts\load_test.ps1 -requests 50 -url "http://localhost:7071/api/courses"
```

#### 4. Estadísticas
- **URL**: `http://localhost:7071/api/stats`
- **Método**: GET
- **Descripción**: Obtiene estadísticas del sistema
- **Uso recomendado**: Pruebas de endpoints que realizan agregaciones

```powershell
.\scripts\load_test.ps1 -requests 30 -url "http://localhost:7071/api/stats"
```

### Endpoints con Autenticación

Algunos endpoints requieren autenticación. Para probarlos, necesitarás incluir el token en el header:

```powershell
# Ejemplo con token (requiere modificar el script)
$token = "tu_token_jwt"
$headers = @{ "Authorization" = "Bearer $token" }
Invoke-RestMethod -Uri "http://localhost:7071/api/tasks" -Headers $headers
```

---

## 📈 Métricas y Resultados

### Métricas Calculadas

El script `load_test.ps1` calcula las siguientes métricas:

1. **Latencia Promedio**: Tiempo promedio de respuesta de todas las peticiones
2. **Latencia Máxima**: Tiempo de respuesta más largo registrado
3. **Tasa de Éxito**: Porcentaje de peticiones que se completaron exitosamente

### Ejemplo de Salida

```
Cargando 50 peticiones a http://localhost:7071/api/tasks
Promedio: 145.32 ms  Máximo: 423 ms
OK: Latencia promedio < 300ms (según tu máquina)
```

### Interpretación de Métricas

- **Latencia Promedio < 300ms**: ✅ Excelente rendimiento
- **Latencia Promedio 300-500ms**: ⚠️ Rendimiento aceptable, considerar optimizaciones
- **Latencia Promedio > 500ms**: ❌ Rendimiento deficiente, requiere optimización

---

## 🧪 Escenarios de Prueba

### Escenario 1: Prueba de Carga Básica

**Objetivo**: Validar que el sistema responde correctamente bajo carga normal

```powershell
# 50 peticiones secuenciales al endpoint de tareas
.\scripts\load_test.ps1 -requests 50 -url "http://localhost:7071/api/tasks"
```

**Resultado esperado**: 
- Latencia promedio < 300ms
- 100% de éxito

### Escenario 2: Prueba de Carga Media

**Objetivo**: Evaluar el rendimiento con mayor volumen de peticiones

```powershell
# 100 peticiones
.\scripts\load_test.ps1 -requests 100 -url "http://localhost:7071/api/tasks"
```

**Resultado esperado**:
- Latencia promedio < 400ms
- > 99% de éxito

### Escenario 3: Prueba de Endpoints Específicos

**Objetivo**: Comparar el rendimiento de diferentes endpoints

```powershell
# Probar health check (más rápido)
.\scripts\load_test.ps1 -requests 100 -url "http://localhost:7071/api/health"

# Probar cursos (más complejo)
.\scripts\load_test.ps1 -requests 50 -url "http://localhost:7071/api/courses"

# Probar estadísticas (agregaciones)
.\scripts\load_test.ps1 -requests 30 -url "http://localhost:7071/api/stats"
```

### Escenario 4: Prueba de Estabilidad

**Objetivo**: Verificar que el sistema mantiene el rendimiento durante un período prolongado

```powershell
# Ejecutar múltiples veces
for ($i=1; $i -le 10; $i++) {
    Write-Host "Iteración $i" -ForegroundColor Cyan
    .\scripts\load_test.ps1 -requests 50
    Start-Sleep -Seconds 5
}
```

---

## 💡 Mejores Prácticas

### 1. Preparación del Entorno

- ✅ Asegúrate de que el backend esté completamente iniciado antes de ejecutar las pruebas
- ✅ Cierra otras aplicaciones que puedan consumir recursos
- ✅ Verifica que no haya otros procesos usando los puertos (7071, 8000)

### 2. Ejecución de Pruebas

- ✅ Comienza con pruebas pequeñas (10-20 peticiones) para validar que todo funciona
- ✅ Incrementa gradualmente el número de peticiones
- ✅ Ejecuta las pruebas múltiples veces para obtener resultados consistentes
- ✅ Documenta los resultados para comparar mejoras

### 3. Análisis de Resultados

- ✅ Compara resultados entre diferentes endpoints
- ✅ Identifica patrones (p. ej., si la latencia aumenta con el tiempo)
- ✅ Revisa los logs del backend durante las pruebas
- ✅ Monitorea el uso de recursos (CPU, memoria)

### 4. Consideraciones Especiales

- ⚠️ Las pruebas locales pueden tener resultados diferentes a producción
- ⚠️ El rendimiento depende del hardware y la carga del sistema
- ⚠️ Las pruebas secuenciales no simulan carga concurrente real

---

## 🛠️ Herramientas Adicionales

### 1. Script Personalizado para Pruebas Concurrentes

Puedes crear un script más avanzado para pruebas concurrentes:

```powershell
# Ejemplo: load_test_concurrent.ps1
Param(
    [int]$requests = 50,
    [int]$concurrent = 5,
    [string]$url = 'http://localhost:7071/api/tasks'
)

$jobs = @()
for ($i=0; $i -lt $concurrent; $i++) {
    $jobs += Start-Job -ScriptBlock {
        param($url, $count)
        $times = @()
        for ($j=0; $j -lt $count; $j++) {
            $t = [System.Diagnostics.Stopwatch]::StartNew()
            try {
                Invoke-RestMethod -Method Get -Uri $url -ErrorAction Stop | Out-Null
            } catch { }
            $t.Stop()
            $times += $t.ElapsedMilliseconds
        }
        return $times
    } -ArgumentList $url, ($requests / $concurrent)
}

$allTimes = $jobs | Wait-Job | Receive-Job
$jobs | Remove-Job

$avg = ($allTimes | Measure-Object -Average).Average
$max = ($allTimes | Measure-Object -Maximum).Maximum
Write-Host "Promedio: $([math]::Round($avg,2)) ms  Máximo: $max ms"
```

### 2. Apache Bench (ab)

Si tienes Apache Bench instalado:

```bash
# Instalar (si no lo tienes)
# Windows: choco install apache-httpd
# Linux: sudo apt-get install apache2-utils

# Ejecutar prueba
ab -n 100 -c 10 http://localhost:7071/api/tasks
```

### 3. PowerShell Measure-Command

Para medir el tiempo de una sola petición:

```powershell
Measure-Command {
    Invoke-RestMethod -Uri "http://localhost:7071/api/tasks"
}
```

### 4. Application Insights

Si tienes Application Insights configurado, puedes monitorear las métricas en tiempo real durante las pruebas de carga.

---

## 📊 Interpretación de Resultados

### Resultados Exitosos

```
Cargando 50 peticiones a http://localhost:7071/api/tasks
Promedio: 145.32 ms  Máximo: 423 ms
OK: Latencia promedio < 300ms (según tu máquina)
```

**Análisis**:
- ✅ Latencia promedio excelente (145ms)
- ✅ Latencia máxima aceptable (423ms)
- ✅ Sistema responde correctamente

### Resultados que Requieren Atención

```
Cargando 50 peticiones a http://localhost:7071/api/tasks
Promedio: 450.67 ms  Máximo: 1200 ms
AVISO: Latencia promedio >= 300ms
```

**Análisis**:
- ⚠️ Latencia promedio alta (450ms)
- ⚠️ Latencia máxima muy alta (1200ms)
- ⚠️ Posibles problemas:
  - Base de datos lenta
  - Falta de índices
  - Consultas ineficientes
  - Recursos del sistema limitados

### Acciones Recomendadas

1. **Revisar logs del backend** para identificar errores o advertencias
2. **Verificar consultas a la base de datos** y optimizar si es necesario
3. **Monitorear recursos del sistema** (CPU, memoria, disco)
4. **Probar con menos carga** para identificar el punto de degradación
5. **Revisar la configuración de Cosmos DB** (si está en uso)

---

## 🔧 Troubleshooting

### Problema: "No se puede conectar al servidor remoto"

**Causa**: El backend no está ejecutándose o no está accesible en el puerto especificado.

**Solución**:
```powershell
# Verificar que el backend está corriendo
Get-Process | Where-Object {$_.ProcessName -like "*func*" -or $_.ProcessName -like "*python*"}

# Verificar el puerto
Test-NetConnection -ComputerName localhost -Port 7071

# Reiniciar el backend
.\scripts\stop.ps1
.\scripts\start.ps1
```

### Problema: Latencia muy alta

**Causa**: Posibles problemas de rendimiento en el backend o la base de datos.

**Solución**:
1. Verificar que no hay otros procesos consumiendo recursos
2. Revisar los logs del backend para errores
3. Probar con menos peticiones para aislar el problema
4. Verificar la conexión a Cosmos DB (si está configurada)

### Problema: Errores 404 o 500

**Causa**: Endpoint no existe o hay un error en el backend.

**Solución**:
```powershell
# Verificar que el endpoint existe
Invoke-RestMethod -Uri "http://localhost:7071/api/health"

# Revisar logs del backend
# Los logs se muestran en la consola donde ejecutaste func start
```

### Problema: Script no se ejecuta

**Causa**: Política de ejecución de PowerShell o ruta incorrecta.

**Solución**:
```powershell
# Ejecutar con política bypass
powershell.exe -ExecutionPolicy Bypass -File .\scripts\load_test.ps1

# Verificar que estás en la carpeta correcta
Get-Location
```

---

## 📝 Ejemplos Completos

### Ejemplo 1: Suite Completa de Pruebas

```powershell
# Crear script: test_suite.ps1
Write-Host "=== Suite de Pruebas de Carga ===" -ForegroundColor Cyan

Write-Host "`n1. Prueba Health Check" -ForegroundColor Yellow
.\scripts\load_test.ps1 -requests 100 -url "http://localhost:7071/api/health"

Write-Host "`n2. Prueba Tareas" -ForegroundColor Yellow
.\scripts\load_test.ps1 -requests 50 -url "http://localhost:7071/api/tasks"

Write-Host "`n3. Prueba Cursos" -ForegroundColor Yellow
.\scripts\load_test.ps1 -requests 50 -url "http://localhost:7071/api/courses"

Write-Host "`n4. Prueba Estadísticas" -ForegroundColor Yellow
.\scripts\load_test.ps1 -requests 30 -url "http://localhost:7071/api/stats"

Write-Host "`n=== Pruebas Completadas ===" -ForegroundColor Green
```

### Ejemplo 2: Prueba con Múltiples Iteraciones

```powershell
# Crear script: test_iterations.ps1
$results = @()
for ($i=1; $i -le 5; $i++) {
    Write-Host "Iteración $i de 5" -ForegroundColor Cyan
    $output = .\scripts\load_test.ps1 -requests 50 2>&1
    $results += $output
    Start-Sleep -Seconds 2
}
$results | Out-File -FilePath "test_results.txt"
```

---

## 🔗 Referencias

- [Azure Functions Performance Best Practices](https://docs.microsoft.com/azure/azure-functions/functions-best-practices)
- [Cosmos DB Performance Tips](https://docs.microsoft.com/azure/cosmos-db/performance-tips)
- [PowerShell Performance Testing](https://docs.microsoft.com/powershell/scripting/dev-cross-plat/performance)

---

## 📞 Soporte

Si encuentras problemas o tienes preguntas sobre las pruebas de carga:

1. Revisa la sección de [Troubleshooting](#troubleshooting)
2. Consulta los logs del backend
3. Verifica la documentación del proyecto en `docs/`
4. Revisa el README principal para información general

---

**Última actualización**: 2025-01-27
**Versión**: 1.0.0



