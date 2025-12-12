// Ultra-simple Express shim sin dependencias complejas
const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const fs = require('fs');
const path = require('path');

const app = express();
app.use(cors());
app.use(bodyParser.json());

const SECRET = 'dev-secret';
const TASKS_FILE = path.join(__dirname, 'data', 'tasks.json');
const DATA_DIR = path.dirname(TASKS_FILE);
if (!fs.existsSync(DATA_DIR)) fs.mkdirSync(DATA_DIR, { recursive: true });
if (!fs.existsSync(TASKS_FILE)) fs.writeFileSync(TASKS_FILE, JSON.stringify({ tasks: [] }, null, 2));

// Login: devuelve JWT demo
app.post('/api/login', (req, res) => {
  const { username, password } = req.body || {};
  if (username === 'demo' && password === 'demo') {
    const token = jwt.sign({ sub: 'demo', name: 'Demo User' }, SECRET, { expiresIn: '12h' });
    res.json({ token });
  } else {
    res.status(401).json({ error: 'Credenciales inválidas (usar demo/demo)' });
  }
});

// Health check: endpoint para verificar que el backend está activo
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', message: 'Backend is alive', timestamp: new Date().toISOString() });
});

// Tasks: GET, POST, DELETE
app.get('/api/tasks', (req, res) => {
  const data = JSON.parse(fs.readFileSync(TASKS_FILE, 'utf8'));
  res.json({ tasks: data.tasks });
});

app.post('/api/tasks', (req, res) => {
  const item = req.body || {};
  item.id = Date.now().toString(36);
  const data = JSON.parse(fs.readFileSync(TASKS_FILE, 'utf8'));
  data.tasks.push(item);
  fs.writeFileSync(TASKS_FILE, JSON.stringify(data, null, 2));
  res.status(201).json(item);
});

app.delete('/api/tasks', (req, res) => {
  const id = req.query.id;
  const data = JSON.parse(fs.readFileSync(TASKS_FILE, 'utf8'));
  data.tasks = data.tasks.filter(t => t.id !== id);
  fs.writeFileSync(TASKS_FILE, JSON.stringify(data, null, 2));
  res.json({ ok: true });
});

// Teams sync: simulación
app.post('/api/teams_sync', (req, res) => {
  console.log('Teams sync called', req.body);
  res.json({ ok: true, message: 'Sincronización con Teams completada (demo).' });
});

const port = process.env.PORT || 8001;
app.listen(port, () => console.log(`API listening on http://localhost:${port}`));
