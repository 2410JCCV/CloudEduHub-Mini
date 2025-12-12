import azure.functions as func
import datetime
import json
import logging
import os
from typing import Dict, Any
from shared.database import get_db_client
from shared.storage import get_storage_client
from shared.auth import get_auth_client
from shared.monitoring import get_monitoring
from shared.memory_storage import get_courses_storage, get_tasks_storage
from shared.utils import format_response, format_error
from shared.errors import NotFoundError, ValidationError

# Create the FunctionApp instance
app = func.FunctionApp()

# Initialize Azure services
db_client = get_db_client()
storage_client = get_storage_client()
auth_client = get_auth_client()
monitoring = get_monitoring()

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Memory storage instances (with file persistence)
courses_storage = get_courses_storage()
tasks_storage = get_tasks_storage()

# Health Check Endpoint
@app.function_name("health_check")
@app.route(route="health", methods=["GET"])
def health_check(req: func.HttpRequest) -> func.HttpResponse:
    """Health check endpoint that returns service status."""
    try:
        db_status = "connected" if db_client.is_available() else "disconnected"
        storage_status = "connected" if storage_client.is_available() else "disconnected"
        auth_status = "enabled" if auth_client.is_available() else "disabled"
        monitoring_status = "enabled" if monitoring.enabled else "disabled"
        
        response = {
            "status": "healthy",
            "timestamp": datetime.datetime.utcnow().isoformat(),
            "service": "CloudEduHub Backend",
            "version": "1.0.0",
            "services": {
                "database": db_status,
                "storage": storage_status,
                "authentication": auth_status,
                "monitoring": monitoring_status
            }
        }
        
        # Track health check
        monitoring.track_event("health_check", {"status": "healthy"})
        return func.HttpResponse(
            json.dumps(response, ensure_ascii=False),
            status_code=200,
            mimetype="application/json",
            headers={
                "Content-Type": "application/json; charset=utf-8",
                "Access-Control-Allow-Origin": "*"
            }
        )
    except Exception as e:
        logging.error(f"Health check error: {str(e)}")
        return func.HttpResponse(
            json.dumps({"status": "error", "message": str(e)}),
            status_code=500,
            mimetype="application/json"
        )

# Tasks Endpoints
@app.function_name("tasks_get")
@app.route(route="tasks", methods=["GET"])
def tasks_get(req: func.HttpRequest) -> func.HttpResponse:
    """Obtiene todas las tareas del usuario."""
    try:
        user_id = req.headers.get("x-user-id", "default")
        
        if db_client.is_available():
            query = "SELECT * FROM c WHERE c.userId = @userId"
            tasks = db_client.query_items(
                "tasks",
                query,
                [{"name": "@userId", "value": user_id}]
            )
        else:
            # Fallback a almacenamiento en memoria con persistencia
            tasks = tasks_storage.query(lambda t: t.get("userId") == user_id)
        
        return func.HttpResponse(
            json.dumps(format_response({"tasks": tasks}), ensure_ascii=False),
            status_code=200,
            mimetype="application/json",
            headers={
                "Content-Type": "application/json; charset=utf-8",
                "Access-Control-Allow-Origin": "*"
            }
        )
    except Exception as e:
        logging.error(f"Error getting tasks: {str(e)}")
        return func.HttpResponse(
            json.dumps(format_error(str(e))),
            status_code=500,
            mimetype="application/json"
        )

@app.function_name("tasks_post")
@app.route(route="tasks", methods=["POST"])
def tasks_post(req: func.HttpRequest) -> func.HttpResponse:
    """Crea una nueva tarea."""
    try:
        body = req.get_json()
        if not body or "text" not in body:
            raise ValidationError("El campo 'text' es requerido")
        
        user_id = req.headers.get("x-user-id", "default")
        task_id = f"task_{datetime.datetime.utcnow().timestamp()}"
        
        task = {
            "id": task_id,
            "userId": user_id,
            "text": body["text"],
            "done": body.get("done", False),
            "createdAt": datetime.datetime.utcnow().isoformat(),
            "updatedAt": datetime.datetime.utcnow().isoformat()
        }
        
        if db_client.is_available():
            created_task = db_client.create_item("tasks", task)
            if not created_task:
                raise Exception("Error al crear la tarea en la base de datos")
            task = created_task
        else:
            # Almacenar en memoria con persistencia
            task = tasks_storage.add(task)
        
        return func.HttpResponse(
            json.dumps(format_response(task), ensure_ascii=False),
            status_code=201,
            mimetype="application/json",
            headers={
                "Content-Type": "application/json; charset=utf-8",
                "Access-Control-Allow-Origin": "*"
            }
        )
    except ValidationError as e:
        return func.HttpResponse(
            json.dumps(format_error(str(e), "VALIDATION_ERROR")),
            status_code=400,
            mimetype="application/json"
        )
    except Exception as e:
        logging.error(f"Error creating task: {str(e)}")
        return func.HttpResponse(
            json.dumps(format_error(str(e))),
            status_code=500,
            mimetype="application/json"
        )

@app.function_name("tasks_delete")
@app.route(route="tasks", methods=["DELETE"])
def tasks_delete(req: func.HttpRequest) -> func.HttpResponse:
    """Elimina una tarea."""
    try:
        task_id = req.params.get("id")
        if not task_id:
            raise ValidationError("El parámetro 'id' es requerido")
        
        user_id = req.headers.get("x-user-id", "default")
        
        if db_client.is_available():
            success = db_client.delete_item("tasks", task_id, user_id)
            if not success:
                raise NotFoundError("Tarea no encontrada")
        else:
            # Fallback: eliminar de almacenamiento en memoria
            task = tasks_storage.get_by_id(task_id)
            if not task or task.get("userId") != user_id:
                raise NotFoundError("Tarea no encontrada")
            tasks_storage.delete(task_id)
        
        return func.HttpResponse(
            json.dumps(format_response({"message": "Tarea eliminada"}), ensure_ascii=False),
            status_code=200,
            mimetype="application/json",
            headers={
                "Content-Type": "application/json; charset=utf-8",
                "Access-Control-Allow-Origin": "*"
            }
        )
    except NotFoundError as e:
        return func.HttpResponse(
            json.dumps(format_error(str(e), "NOT_FOUND")),
            status_code=404,
            mimetype="application/json"
        )
    except ValidationError as e:
        return func.HttpResponse(
            json.dumps(format_error(str(e), "VALIDATION_ERROR")),
            status_code=400,
            mimetype="application/json"
        )
    except Exception as e:
        logging.error(f"Error deleting task: {str(e)}")
        return func.HttpResponse(
            json.dumps(format_error(str(e))),
            status_code=500,
            mimetype="application/json"
        )

# Courses Endpoints
@app.function_name("courses_get")
@app.route(route="courses", methods=["GET"])
def courses_get(req: func.HttpRequest) -> func.HttpResponse:
    """Obtiene todos los cursos."""
    try:
        if db_client.is_available():
            query = "SELECT * FROM c ORDER BY c.createdAt DESC"
            courses = db_client.query_items("courses", query)
        else:
            # Fallback: usar almacenamiento en memoria con persistencia en archivo
            courses = sorted(courses_storage.get_all(), key=lambda x: x.get("createdAt", ""), reverse=True)
        
        return func.HttpResponse(
            json.dumps(format_response({"courses": courses}), ensure_ascii=False),
            status_code=200,
            mimetype="application/json",
            headers={
                "Content-Type": "application/json; charset=utf-8",
                "Access-Control-Allow-Origin": "*"
            }
        )
    except Exception as e:
        logging.error(f"Error getting courses: {str(e)}")
        return func.HttpResponse(
            json.dumps(format_error(str(e))),
            status_code=500,
            mimetype="application/json"
        )

@app.function_name("courses_post")
@app.route(route="courses", methods=["POST"])
def courses_post(req: func.HttpRequest) -> func.HttpResponse:
    """Crea un nuevo curso."""
    try:
        # Log headers for debugging
        logger.info(f"Request headers: {dict(req.headers)}")
        
        body = req.get_json()
        logger.info(f"Received course creation request: {body}")
        
        if not body:
            logger.error("Request body is empty or None")
            raise ValidationError("El cuerpo de la petición está vacío")
        
        if "name" not in body or not body.get("name"):
            logger.error(f"Missing 'name' field in body: {body}")
            raise ValidationError("El campo 'name' es requerido")
        
        course_id = f"course_{datetime.datetime.utcnow().timestamp()}"
        course = {
            "id": course_id,
            "name": body["name"],
            "description": body.get("description", ""),
            "instructor": body.get("instructor", ""),
            "duration": body.get("duration", ""),
            "level": body.get("level", "beginner"),
            "createdAt": datetime.datetime.utcnow().isoformat(),
            "updatedAt": datetime.datetime.utcnow().isoformat()
        }
        
        logger.info(f"Creating course with ID: {course_id}")
        
        if db_client.is_available():
            created_course = db_client.create_item("courses", course)
            if not created_course:
                logger.error("Failed to create course in database")
                raise Exception("Error al crear el curso en la base de datos")
            course = created_course
            logger.info(f"Course created successfully in database: {course_id}")
        else:
            # Almacenar en memoria con persistencia en archivo
            course = courses_storage.add(course)
            logger.info(f"Course saved to file storage. Total courses: {len(courses_storage.get_all())}")
        
        # Track event
        try:
            monitoring.track_event("course_created", {"course_id": course_id, "name": course["name"]})
        except Exception as e:
            logger.warning(f"Failed to track event: {str(e)}")
        
        response_data = format_response(course)
        logger.info(f"Sending response: {response_data}")
        
        response_json = json.dumps(response_data, ensure_ascii=False)
        logger.info(f"Response JSON: {response_json}")
        
        return func.HttpResponse(
            response_json,
            status_code=201,
            mimetype="application/json",
            headers={
                "Content-Type": "application/json; charset=utf-8",
                "Access-Control-Allow-Origin": "*"
            }
        )
    except ValidationError as e:
        logger.error(f"Validation error: {str(e)}")
        error_response = format_error(str(e), "VALIDATION_ERROR")
        return func.HttpResponse(
            json.dumps(error_response, ensure_ascii=False),
            status_code=400,
            mimetype="application/json",
            headers={
                "Content-Type": "application/json; charset=utf-8",
                "Access-Control-Allow-Origin": "*"
            }
        )
    except Exception as e:
        logger.error(f"Error creating course: {str(e)}", exc_info=True)
        error_response = format_error(str(e), "INTERNAL_ERROR")
        return func.HttpResponse(
            json.dumps(error_response, ensure_ascii=False),
            status_code=500,
            mimetype="application/json",
            headers={
                "Content-Type": "application/json; charset=utf-8",
                "Access-Control-Allow-Origin": "*"
            }
        )

# Statistics Endpoint
@app.function_name("stats_get")
@app.route(route="stats", methods=["GET"])
def stats_get(req: func.HttpRequest) -> func.HttpResponse:
    """Obtiene estadísticas del sistema."""
    try:
        user_id = req.headers.get("x-user-id", "default")
        
        stats = {
            "totalTasks": 0,
            "completedTasks": 0,
            "totalCourses": 0,
            "databaseStatus": "disconnected"
        }
        
        if db_client.is_available():
            stats["databaseStatus"] = "connected"
            
            # Contar tareas
            tasks_query = "SELECT * FROM c WHERE c.userId = @userId"
            tasks = db_client.query_items("tasks", tasks_query, [{"name": "@userId", "value": user_id}])
            stats["totalTasks"] = len(tasks)
            stats["completedTasks"] = len([t for t in tasks if t.get("done", False)])
            
            # Contar cursos
            courses_query = "SELECT * FROM c"
            courses = db_client.query_items("courses", courses_query)
            stats["totalCourses"] = len(courses)
        else:
            # Usar datos en memoria con persistencia
            tasks = tasks_storage.query(lambda t: t.get("userId") == user_id)
            stats["totalTasks"] = len(tasks)
            stats["completedTasks"] = len([t for t in tasks if t.get("done", False)])
            stats["totalCourses"] = len(courses_storage.get_all())
        
        return func.HttpResponse(
            json.dumps(format_response(stats), ensure_ascii=False),
            status_code=200,
            mimetype="application/json",
            headers={
                "Content-Type": "application/json; charset=utf-8",
                "Access-Control-Allow-Origin": "*"
            }
        )
    except Exception as e:
        logging.error(f"Error getting stats: {str(e)}")
        return func.HttpResponse(
            json.dumps(format_error(str(e))),
            status_code=500,
            mimetype="application/json"
        )
