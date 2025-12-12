"""Application Insights monitoring for CloudEduHub backend."""
import os
import logging
from typing import Dict, Any, Optional

logger = logging.getLogger(__name__)

# Try to import Application Insights (optional)
try:
    from opencensus.ext.azure.log_exporter import AzureLogHandler
    from opencensus.ext.azure.trace_exporter import AzureExporter
    from opencensus.trace import tracer as trace_module
    from opencensus.trace.samplers import ProbabilitySampler
    OPENCENSUS_AVAILABLE = True
except ImportError:
    OPENCENSUS_AVAILABLE = False
    logger.warning("OpenCensus not available. Application Insights monitoring disabled.")

class ApplicationInsights:
    """Cliente para Application Insights."""
    
    def __init__(self):
        """Inicializa Application Insights."""
        self.instrumentation_key = os.getenv("APPLICATIONINSIGHTS_INSTRUMENTATION_KEY")
        self.connection_string = os.getenv("APPLICATIONINSIGHTS_CONNECTION_STRING")
        self.enabled = False
        
        if self.connection_string or self.instrumentation_key:
            try:
                self._setup_logging()
                self._setup_tracing()
                self.enabled = True
                logger.info("Application Insights initialized")
            except Exception as e:
                logger.error(f"Failed to initialize Application Insights: {str(e)}")
        else:
            logger.warning("Application Insights not configured. Monitoring disabled.")
    
    def _setup_logging(self):
        """Configura el logging para Application Insights."""
        if not OPENCENSUS_AVAILABLE:
            return
            
        try:
            if self.connection_string:
                handler = AzureLogHandler(connection_string=self.connection_string)
            elif self.instrumentation_key:
                handler = AzureLogHandler(instrumentation_key=self.instrumentation_key)
            else:
                return
            
            handler.setFormatter(logging.Formatter('%(message)s'))
            logger.addHandler(handler)
        except Exception as e:
            logger.error(f"Failed to setup logging: {str(e)}")
    
    def _setup_tracing(self):
        """Configura el tracing para Application Insights."""
        if not OPENCENSUS_AVAILABLE:
            return
            
        try:
            if self.connection_string:
                exporter = AzureExporter(connection_string=self.connection_string)
            elif self.instrumentation_key:
                exporter = AzureExporter(instrumentation_key=self.instrumentation_key)
            else:
                return
            
            sampler = ProbabilitySampler(1.0)
            trace_module.tracer = trace_module.Tracer(
                exporter=exporter,
                sampler=sampler
            )
        except Exception as e:
            logger.error(f"Failed to setup tracing: {str(e)}")
    
    def track_event(self, name: str, properties: Optional[Dict[str, Any]] = None):
        """Registra un evento personalizado."""
        if not self.enabled:
            return
        
        try:
            logger.info(f"Event: {name}", extra={"custom_dimensions": properties or {}})
        except Exception as e:
            logger.error(f"Error tracking event: {str(e)}")
    
    def track_metric(self, name: str, value: float, properties: Optional[Dict[str, Any]] = None):
        """Registra una métrica personalizada."""
        if not self.enabled:
            return
        
        try:
            logger.info(f"Metric: {name}={value}", extra={"custom_dimensions": properties or {}})
        except Exception as e:
            logger.error(f"Error tracking metric: {str(e)}")
    
    def track_exception(self, exception: Exception, properties: Optional[Dict[str, Any]] = None):
        """Registra una excepción."""
        if not self.enabled:
            return
        
        try:
            logger.exception(str(exception), extra={"custom_dimensions": properties or {}})
        except Exception as e:
            logger.error(f"Error tracking exception: {str(e)}")

# Instancia global
_monitoring: Optional[ApplicationInsights] = None

def get_monitoring() -> ApplicationInsights:
    """Obtiene la instancia global de Application Insights."""
    global _monitoring
    if _monitoring is None:
        _monitoring = ApplicationInsights()
    return _monitoring

