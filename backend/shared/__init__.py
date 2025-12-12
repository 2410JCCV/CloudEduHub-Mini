"""Shared modules for CloudEduHub backend."""
from .database import get_db_client, CosmosDBClient
from .storage import get_storage_client, BlobStorageClient
from .auth import get_auth_client, AzureADAuth
from .monitoring import get_monitoring, ApplicationInsights
from .utils import format_response, format_error, get_api_version
from .errors import (
    CloudEduHubError,
    DatabaseError,
    NotFoundError,
    ValidationError,
    AuthenticationError
)

__all__ = [
    "get_db_client",
    "CosmosDBClient",
    "get_storage_client",
    "BlobStorageClient",
    "get_auth_client",
    "AzureADAuth",
    "get_monitoring",
    "ApplicationInsights",
    "format_response",
    "format_error",
    "get_api_version",
    "CloudEduHubError",
    "DatabaseError",
    "NotFoundError",
    "ValidationError",
    "AuthenticationError",
]
