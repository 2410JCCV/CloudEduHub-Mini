"""Cosmos DB client for CloudEduHub backend."""
import os
import logging
from typing import Optional, Dict, List, Any
from azure.cosmos import CosmosClient, PartitionKey, exceptions
from azure.cosmos.database import DatabaseProxy
from azure.cosmos.container import ContainerProxy

logger = logging.getLogger(__name__)

class CosmosDBClient:
    """Cliente para interactuar con Azure Cosmos DB."""
    
    def __init__(self):
        """Inicializa el cliente de Cosmos DB."""
        self.endpoint = os.getenv("COSMOS_DB_ENDPOINT")
        self.key = os.getenv("COSMOS_DB_KEY")
        self.database_name = os.getenv("COSMOS_DB_DATABASE", "CloudEduHub")
        self.client: Optional[CosmosClient] = None
        self.database: Optional[DatabaseProxy] = None
        self._containers: Dict[str, ContainerProxy] = {}
        
        if self.endpoint and self.key:
            try:
                self.client = CosmosClient(self.endpoint, self.key)
                self._initialize_database()
                logger.info("Cosmos DB client initialized successfully")
            except Exception as e:
                logger.error(f"Failed to initialize Cosmos DB client: {str(e)}")
                self.client = None
        else:
            logger.warning("Cosmos DB credentials not found. Using in-memory storage.")
    
    def _initialize_database(self):
        """Inicializa la base de datos y los contenedores necesarios."""
        if not self.client:
            return
        
        try:
            # Crear o obtener la base de datos
            self.database = self.client.create_database_if_not_exists(
                id=self.database_name
            )
            
            # Contenedores necesarios
            containers_config = [
                {"id": "tasks", "partition_key": PartitionKey(path="/userId")},
                {"id": "users", "partition_key": PartitionKey(path="/id")},
                {"id": "courses", "partition_key": PartitionKey(path="/id")},
                {"id": "content", "partition_key": PartitionKey(path="/id")},
                {"id": "enrollments", "partition_key": PartitionKey(path="/userId")},
            ]
            
            for container_config in containers_config:
                container_id = container_config["id"]
                try:
                    container = self.database.create_container_if_not_exists(
                        id=container_id,
                        partition_key=container_config["partition_key"],
                        offer_throughput=400
                    )
                    self._containers[container_id] = container
                    logger.info(f"Container '{container_id}' ready")
                except Exception as e:
                    logger.error(f"Failed to create container '{container_id}': {str(e)}")
                    
        except Exception as e:
            logger.error(f"Failed to initialize database: {str(e)}")
    
    def get_container(self, container_name: str) -> Optional[ContainerProxy]:
        """Obtiene un contenedor por nombre."""
        if not self.client or not self.database:
            return None
        
        if container_name in self._containers:
            return self._containers[container_name]
        
        try:
            container = self.database.get_container_client(container_name)
            self._containers[container_name] = container
            return container
        except exceptions.CosmosResourceNotFoundError:
            logger.warning(f"Container '{container_name}' not found")
            return None
    
    def create_item(self, container_name: str, item: Dict[str, Any]) -> Optional[Dict[str, Any]]:
        """Crea un nuevo item en el contenedor."""
        container = self.get_container(container_name)
        if not container:
            return None
        
        try:
            response = container.create_item(body=item)
            return response
        except Exception as e:
            logger.error(f"Error creating item in '{container_name}': {str(e)}")
            return None
    
    def read_item(self, container_name: str, item_id: str, partition_key: str) -> Optional[Dict[str, Any]]:
        """Lee un item por ID."""
        container = self.get_container(container_name)
        if not container:
            return None
        
        try:
            response = container.read_item(item=item_id, partition_key=partition_key)
            return response
        except exceptions.CosmosResourceNotFoundError:
            return None
        except Exception as e:
            logger.error(f"Error reading item from '{container_name}': {str(e)}")
            return None
    
    def update_item(self, container_name: str, item: Dict[str, Any]) -> Optional[Dict[str, Any]]:
        """Actualiza un item existente."""
        container = self.get_container(container_name)
        if not container:
            return None
        
        try:
            response = container.replace_item(item=item["id"], body=item)
            return response
        except Exception as e:
            logger.error(f"Error updating item in '{container_name}': {str(e)}")
            return None
    
    def delete_item(self, container_name: str, item_id: str, partition_key: str) -> bool:
        """Elimina un item por ID."""
        container = self.get_container(container_name)
        if not container:
            return False
        
        try:
            container.delete_item(item=item_id, partition_key=partition_key)
            return True
        except Exception as e:
            logger.error(f"Error deleting item from '{container_name}': {str(e)}")
            return False
    
    def query_items(self, container_name: str, query: str, parameters: Optional[List[Dict]] = None) -> List[Dict[str, Any]]:
        """Ejecuta una query en el contenedor."""
        container = self.get_container(container_name)
        if not container:
            return []
        
        try:
            items = container.query_items(
                query=query,
                parameters=parameters or [],
                enable_cross_partition_query=True
            )
            return list(items)
        except Exception as e:
            logger.error(f"Error querying items from '{container_name}': {str(e)}")
            return []
    
    def is_available(self) -> bool:
        """Verifica si Cosmos DB está disponible."""
        return self.client is not None and self.database is not None

# Instancia global del cliente
_db_client: Optional[CosmosDBClient] = None

def get_db_client() -> CosmosDBClient:
    """Obtiene la instancia global del cliente de Cosmos DB."""
    global _db_client
    if _db_client is None:
        _db_client = CosmosDBClient()
    return _db_client




