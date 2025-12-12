const fs = require('fs');
const path = require('path');

const DATA_FILE = path.join(__dirname, '..', 'data', 'courses.json');
const DATA_DIR = path.dirname(DATA_FILE);
if (!fs.existsSync(DATA_DIR)) fs.mkdirSync(DATA_DIR, { recursive: true });

// In-memory cache
let CACHE = { courses: [] };
try {
  if (fs.existsSync(DATA_FILE)) {
    CACHE = { courses: JSON.parse(fs.readFileSync(DATA_FILE, 'utf8')) || [] };
  } else {
    fs.writeFileSync(DATA_FILE, JSON.stringify(CACHE.courses, null, 2));
  }
} catch (e) {
  CACHE = { courses: [] };
  console.error('Error loading courses:', e);
}

function persistAsync() {
  fs.writeFile(DATA_FILE, JSON.stringify(CACHE.courses, null, 2), (err) => {
    if (err) console.error('Persist error', err);
  });
}

function formatResponse(data) {
  return {
    status: 'success',
    data: data
  };
}

function formatError(message, code = 'INTERNAL_ERROR') {
  return {
    status: 'error',
    error: {
      code: code,
      message: message
    }
  };
}

module.exports = async function (context, req) {
  const method = (req.method || 'GET').toUpperCase();
  
  try {
    if (method === 'GET') {
      // Obtener todos los cursos, ordenados por fecha de creación
      const courses = CACHE.courses.sort((a, b) => {
        const dateA = new Date(a.createdAt || 0);
        const dateB = new Date(b.createdAt || 0);
        return dateB - dateA; // Más recientes primero
      });
      
      context.res = {
        status: 200,
        body: formatResponse({ courses })
      };
      return;
    }
    
    if (method === 'POST') {
      const body = req.body || {};
      
      // Validar que tenga el campo name
      if (!body.name || !body.name.trim()) {
        context.res = {
          status: 400,
          body: formatError('El campo "name" es requerido', 'VALIDATION_ERROR')
        };
        return;
      }
      
      // Crear nuevo curso
      const courseId = `course_${Date.now()}`;
      const now = new Date().toISOString();
      
      const course = {
        id: courseId,
        name: body.name.trim(),
        description: body.description || '',
        instructor: body.instructor || '',
        duration: body.duration || '',
        level: body.level || 'beginner',
        createdAt: now,
        updatedAt: now
      };
      
      CACHE.courses.push(course);
      persistAsync();
      
      context.res = {
        status: 201,
        body: formatResponse(course)
      };
      return;
    }
    
    context.res = {
      status: 405,
      body: formatError('Método no permitido', 'METHOD_NOT_ALLOWED')
    };
  } catch (e) {
    console.error('Error in courses handler:', e);
    context.res = {
      status: 500,
      body: formatError(e.message || 'Error interno del servidor', 'INTERNAL_ERROR')
    };
  }
};

