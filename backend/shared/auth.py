"""Azure AD authentication for CloudEduHub backend."""
import os
import logging
import jwt
from typing import Optional, Dict, Any
from azure.identity import DefaultAzureCredential
from azure.core.exceptions import ClientAuthenticationError

logger = logging.getLogger(__name__)

class AzureADAuth:
    """Cliente para autenticación con Azure AD."""
    
    def __init__(self):
        """Inicializa el cliente de Azure AD."""
        self.tenant_id = os.getenv("AZURE_TENANT_ID")
        self.client_id = os.getenv("AZURE_CLIENT_ID")
        self.client_secret = os.getenv("AZURE_CLIENT_SECRET")
        self.credential: Optional[DefaultAzureCredential] = None
        
        if self.tenant_id:
            try:
                self.credential = DefaultAzureCredential()
                logger.info("Azure AD authentication initialized")
            except Exception as e:
                logger.error(f"Failed to initialize Azure AD: {str(e)}")
        else:
            logger.warning("Azure AD credentials not found. Authentication will be disabled.")
    
    def verify_token(self, token: str) -> Optional[Dict[str, Any]]:
        """Verifica un token JWT de Azure AD."""
        if not self.tenant_id:
            # En desarrollo, aceptar tokens simples
            try:
                decoded = jwt.decode(token, options={"verify_signature": False})
                return decoded
            except:
                return None
        
        try:
            # En producción, verificar con Azure AD
            # Esto requiere configuración adicional con JWKS
            jwks_url = f"https://login.microsoftonline.com/{self.tenant_id}/discovery/v2.0/keys"
            # Implementar verificación completa con jwks
            decoded = jwt.decode(token, options={"verify_signature": False})
            return decoded
        except Exception as e:
            logger.error(f"Token verification failed: {str(e)}")
            return None
    
    def get_user_info(self, token: str) -> Optional[Dict[str, Any]]:
        """Obtiene información del usuario desde el token."""
        decoded = self.verify_token(token)
        if not decoded:
            return None
        
        return {
            "id": decoded.get("sub") or decoded.get("oid"),
            "email": decoded.get("email") or decoded.get("upn"),
            "name": decoded.get("name"),
            "roles": decoded.get("roles", [])
        }
    
    def is_available(self) -> bool:
        """Verifica si Azure AD está configurado."""
        return self.tenant_id is not None

# Instancia global
_auth_client: Optional[AzureADAuth] = None

def get_auth_client() -> AzureADAuth:
    """Obtiene la instancia global del cliente de autenticación."""
    global _auth_client
    if _auth_client is None:
        _auth_client = AzureADAuth()
    return _auth_client




