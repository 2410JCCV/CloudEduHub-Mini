"""In-memory storage with file persistence fallback."""
import os
import json
import logging
from typing import List, Dict, Any, Optional

logger = logging.getLogger(__name__)

# Try to use pathlib, fallback to os.path
try:
    from pathlib import Path
    USE_PATHLIB = True
except ImportError:
    USE_PATHLIB = False

class MemoryStorage:
    """Almacenamiento en memoria con persistencia en archivo."""
    
    def __init__(self, storage_name: str):
        """Inicializa el almacenamiento."""
        self.storage_name = storage_name
        self.data: List[Dict[str, Any]] = []
        
        # Determinar ruta del archivo
        if USE_PATHLIB:
            self.storage_file = Path(__file__).parent.parent / "data" / f"{storage_name}.json"
            self.storage_file.parent.mkdir(exist_ok=True)
            self.storage_file_path = str(self.storage_file)
        else:
            # Fallback usando os.path
            base_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
            data_dir = os.path.join(base_dir, "data")
            os.makedirs(data_dir, exist_ok=True)
            self.storage_file_path = os.path.join(data_dir, f"{storage_name}.json")
        
        self._load_from_file()
    
    def _load_from_file(self):
        """Carga datos desde el archivo."""
        try:
            if os.path.exists(self.storage_file_path):
                with open(self.storage_file_path, 'r', encoding='utf-8') as f:
                    self.data = json.load(f)
                logger.info(f"Loaded {len(self.data)} items from {self.storage_name} storage")
        except Exception as e:
            logger.warning(f"Failed to load {self.storage_name} from file: {str(e)}")
            self.data = []
    
    def _save_to_file(self):
        """Guarda datos en el archivo."""
        try:
            with open(self.storage_file_path, 'w', encoding='utf-8') as f:
                json.dump(self.data, f, indent=2, ensure_ascii=False)
        except Exception as e:
            logger.warning(f"Failed to save {self.storage_name} to file: {str(e)}")
    
    def add(self, item: Dict[str, Any]) -> Dict[str, Any]:
        """Agrega un item."""
        self.data.append(item)
        self._save_to_file()
        return item
    
    def get_all(self) -> List[Dict[str, Any]]:
        """Obtiene todos los items."""
        return self.data.copy()
    
    def get_by_id(self, item_id: str) -> Optional[Dict[str, Any]]:
        """Obtiene un item por ID."""
        for item in self.data:
            if item.get("id") == item_id:
                return item
        return None
    
    def delete(self, item_id: str) -> bool:
        """Elimina un item por ID."""
        original_count = len(self.data)
        self.data = [item for item in self.data if item.get("id") != item_id]
        if len(self.data) < original_count:
            self._save_to_file()
            return True
        return False
    
    def query(self, filter_func) -> List[Dict[str, Any]]:
        """Ejecuta una query usando una función de filtro."""
        return [item for item in self.data if filter_func(item)]
    
    def clear(self):
        """Limpia todos los datos."""
        self.data = []
        self._save_to_file()

# Instancias globales
_courses_storage: Optional[MemoryStorage] = None
_tasks_storage: Optional[MemoryStorage] = None

def get_courses_storage() -> MemoryStorage:
    """Obtiene el almacenamiento de cursos."""
    global _courses_storage
    if _courses_storage is None:
        _courses_storage = MemoryStorage("courses")
        # Agregar datos de ejemplo si está vacío
        if not _courses_storage.get_all():
            from datetime import datetime
            example_courses = [
                {"id": "1", "name": "Matemáticas Avanzadas", "description": "Curso de matemáticas", "instructor": "Prof. García", "level": "advanced", "createdAt": datetime.utcnow().isoformat()},
                {"id": "2", "name": "Programación Python", "description": "Aprende Python desde cero", "instructor": "Prof. López", "level": "beginner", "createdAt": datetime.utcnow().isoformat()},
                {"id": "3", "name": "Diseño Web", "description": "Diseño moderno y responsive", "instructor": "Prof. Martínez", "level": "intermediate", "createdAt": datetime.utcnow().isoformat()}
            ]
            for course in example_courses:
                _courses_storage.add(course)
    return _courses_storage

def get_tasks_storage() -> MemoryStorage:
    """Obtiene el almacenamiento de tareas."""
    global _tasks_storage
    if _tasks_storage is None:
        _tasks_storage = MemoryStorage("tasks")
    return _tasks_storage

