"""Shared utilities for CloudEduHub backend."""

def get_api_version():
    """Retorna la versión de la API."""
    return "1.0.0"

def format_response(data, status="success"):
    """Formatea una respuesta estándar."""
    return {
        "status": status,
        "data": data
    }

def format_error(message, code="ERROR"):
    """Formatea un error estándar."""
    return {
        "status": "error",
        "code": code,
        "message": message
    }
