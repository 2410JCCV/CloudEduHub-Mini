"""Custom exceptions for CloudEduHub backend."""

class CloudEduHubError(Exception):
    """Base exception for CloudEduHub."""
    pass

class DatabaseError(CloudEduHubError):
    """Error relacionado con la base de datos."""
    pass

class NotFoundError(CloudEduHubError):
    """Recurso no encontrado."""
    pass

class ValidationError(CloudEduHubError):
    """Error de validación."""
    pass

class AuthenticationError(CloudEduHubError):
    """Error de autenticación."""
    pass




