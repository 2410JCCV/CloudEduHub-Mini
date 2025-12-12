"""Azure Blob Storage client for CloudEduHub backend."""
import os
import logging
from typing import Optional, BinaryIO
from azure.storage.blob import BlobServiceClient, BlobClient, ContainerClient
from azure.core.exceptions import AzureError

logger = logging.getLogger(__name__)

class BlobStorageClient:
    """Cliente para interactuar con Azure Blob Storage."""
    
    def __init__(self):
        """Inicializa el cliente de Blob Storage."""
        self.connection_string = os.getenv("AZURE_STORAGE_CONNECTION_STRING")
        self.account_url = os.getenv("AZURE_STORAGE_ACCOUNT_URL")
        self.account_key = os.getenv("AZURE_STORAGE_ACCOUNT_KEY")
        self.client: Optional[BlobServiceClient] = None
        
        if self.connection_string:
            try:
                self.client = BlobServiceClient.from_connection_string(self.connection_string)
                self._initialize_containers()
                logger.info("Blob Storage client initialized successfully")
            except Exception as e:
                logger.error(f"Failed to initialize Blob Storage client: {str(e)}")
                self.client = None
        elif self.account_url and self.account_key:
            try:
                from azure.identity import DefaultAzureCredential
                credential = DefaultAzureCredential()
                self.client = BlobServiceClient(account_url=self.account_url, credential=credential)
                self._initialize_containers()
                logger.info("Blob Storage client initialized with credentials")
            except Exception as e:
                logger.error(f"Failed to initialize Blob Storage client: {str(e)}")
                self.client = None
        else:
            logger.warning("Blob Storage credentials not found. File uploads will be disabled.")
    
    def _initialize_containers(self):
        """Inicializa los contenedores necesarios."""
        if not self.client:
            return
        
        containers = ["course-content", "user-uploads", "course-images"]
        
        for container_name in containers:
            try:
                container_client = self.client.get_container_client(container_name)
                if not container_client.exists():
                    container_client.create_container()
                    logger.info(f"Container '{container_name}' created")
            except Exception as e:
                logger.error(f"Failed to create container '{container_name}': {str(e)}")
    
    def upload_file(self, container_name: str, blob_name: str, data: BinaryIO, content_type: str = None) -> Optional[str]:
        """Sube un archivo a Blob Storage."""
        if not self.client:
            return None
        
        try:
            blob_client = self.client.get_blob_client(container=container_name, blob=blob_name)
            blob_client.upload_blob(data, overwrite=True, content_settings=None if not content_type else {"content_type": content_type})
            
            url = blob_client.url
            logger.info(f"File uploaded successfully: {blob_name}")
            return url
        except Exception as e:
            logger.error(f"Error uploading file: {str(e)}")
            return None
    
    def download_file(self, container_name: str, blob_name: str) -> Optional[bytes]:
        """Descarga un archivo de Blob Storage."""
        if not self.client:
            return None
        
        try:
            blob_client = self.client.get_blob_client(container=container_name, blob=blob_name)
            data = blob_client.download_blob().readall()
            return data
        except Exception as e:
            logger.error(f"Error downloading file: {str(e)}")
            return None
    
    def delete_file(self, container_name: str, blob_name: str) -> bool:
        """Elimina un archivo de Blob Storage."""
        if not self.client:
            return False
        
        try:
            blob_client = self.client.get_blob_client(container=container_name, blob=blob_name)
            blob_client.delete_blob()
            logger.info(f"File deleted: {blob_name}")
            return True
        except Exception as e:
            logger.error(f"Error deleting file: {str(e)}")
            return False
    
    def get_file_url(self, container_name: str, blob_name: str, sas_token: Optional[str] = None) -> Optional[str]:
        """Obtiene la URL de un archivo."""
        if not self.client:
            return None
        
        try:
            blob_client = self.client.get_blob_client(container=container_name, blob=blob_name)
            if sas_token:
                return f"{blob_client.url}?{sas_token}"
            return blob_client.url
        except Exception as e:
            logger.error(f"Error getting file URL: {str(e)}")
            return None
    
    def is_available(self) -> bool:
        """Verifica si Blob Storage está disponible."""
        return self.client is not None

# Instancia global
_storage_client: Optional[BlobStorageClient] = None

def get_storage_client() -> BlobStorageClient:
    """Obtiene la instancia global del cliente de Blob Storage."""
    global _storage_client
    if _storage_client is None:
        _storage_client = BlobStorageClient()
    return _storage_client




