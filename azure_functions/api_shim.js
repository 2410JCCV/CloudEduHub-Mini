// Simple Express shim to expose the same endpoints as the Azure Functions above
const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const path = require('path');

const app = express();
app.use(cors());
app.use(bodyParser.json());

// mount the function handlers
const loginFn = require('./login/index.js');
const tasksFn = require('./tasks/index.js');
const teamsFn = require('./teams_sync/index.js');
const coursesFn = require('./courses/index.js');

const REQUIRE_AZURE_AUTH = (process.env.REQUIRE_AZURE_AUTH === 'true');

function toReqResExpress(req, res, fn) {
  const context = { log: (...args) => console.log(...args) };
  const azureReq = { body: req.body, headers: req.headers, method: req.method, query: req.query };
  fn(context, azureReq).then(() => {
    if (context.res) res.status(context.res.status || 200).json(context.res.body);
    else res.status(204).end();
  }).catch(err => {
    console.error(err); res.status(500).json({ error: 'internal' });
  });
}

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    service: 'CloudEduHub Backend (Node.js Shim)',
    version: '1.0.0'
  });
});

app.post('/api/login', (req,res)=> toReqResExpress(req,res,loginFn));

// If REQUIRE_AZURE_AUTH=true, validate incoming Bearer token using Azure AD JWKS.
async function maybeAuth(req,res,next){
  if (!REQUIRE_AZURE_AUTH) return next();
  const authz = req.headers.authorization;
  if (!authz || !authz.startsWith('Bearer ')) return res.status(401).json({ error: 'No token' });
  const token = authz.slice(7);
  let authModule = null;
  try {
    authModule = require('./auth');
  } catch(e){
    console.error('Auth module not available:', e);
    return res.status(500).json({ error: 'Auth module not available on this environment' });
  }
  try{
    const decoded = await authModule.verifyToken(token);
    // attach decoded for functions via headers
    req.headers['x-azuread-sub'] = decoded.sub || decoded.oid || decoded.upn || decoded.email;
    next();
  } catch(e) { console.error('auth failed', e); return res.status(401).json({ error: 'invalid token' }); }
}

app.get('/api/tasks', maybeAuth, (req,res)=> toReqResExpress(req,res,tasksFn));
app.post('/api/tasks', maybeAuth, (req,res)=> toReqResExpress(req,res,tasksFn));
app.delete('/api/tasks', maybeAuth, (req,res)=> toReqResExpress(req,res,tasksFn));
app.post('/api/teams_sync', maybeAuth, (req,res)=> toReqResExpress(req,res,teamsFn));

// Courses endpoints
app.get('/api/courses', (req,res)=> toReqResExpress(req,res,coursesFn));
app.post('/api/courses', (req,res)=> toReqResExpress(req,res,coursesFn));

// Stats endpoint
app.get('/api/stats', maybeAuth, (req,res)=> {
  const fs = require('fs');
  const path = require('path');
  
  try {
    const tasksFile = path.join(__dirname, 'data', 'tasks.json');
    const coursesFile = path.join(__dirname, 'data', 'courses.json');
    
    let tasks = [];
    let courses = [];
    
    if (fs.existsSync(tasksFile)) {
      const tasksData = JSON.parse(fs.readFileSync(tasksFile, 'utf8'));
      tasks = tasksData.tasks || [];
    }
    
    if (fs.existsSync(coursesFile)) {
      courses = JSON.parse(fs.readFileSync(coursesFile, 'utf8')) || [];
    }
    
    const user = req.headers['x-user-id'] || req.headers['x-azuread-sub'] || 'default';
    const userTasks = tasks.filter(t => t.owner === user || t.owner === 'demo' || !t.owner);
    
    const stats = {
      totalTasks: userTasks.length,
      completedTasks: userTasks.filter(t => t.done === true || t.done === 'true').length,
      totalCourses: courses.length,
      databaseStatus: 'disconnected' // Node.js shim doesn't use Cosmos by default
    };
    
    res.json({
      status: 'success',
      data: stats
    });
  } catch (e) {
    console.error('Error getting stats:', e);
    res.status(500).json({
      status: 'error',
      error: {
        code: 'INTERNAL_ERROR',
        message: e.message || 'Error al obtener estadísticas'
      }
    });
  }
});

const port = process.env.PORT || 8001;
app.listen(port, ()=> console.log(`API shim listening on http://localhost:${port}`));
