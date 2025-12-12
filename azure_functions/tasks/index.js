const jwt = require('jsonwebtoken');
const fs = require('fs');
const path = require('path');

const DATA_FILE = path.join(__dirname, '..', 'data', 'tasks.json');
const DATA_DIR = path.dirname(DATA_FILE);
if (!fs.existsSync(DATA_DIR)) fs.mkdirSync(DATA_DIR, { recursive: true });

let useCosmos = false;
let cosmosClient = null;
let cosmosContainer = null;
if (process.env.COSMOS_DB_ENDPOINT && process.env.COSMOS_DB_KEY && process.env.COSMOS_DB_DATABASE && process.env.COSMOS_DB_CONTAINER) {
  try {
    const { CosmosClient } = require('@azure/cosmos');
    cosmosClient = new CosmosClient({ endpoint: process.env.COSMOS_DB_ENDPOINT, key: process.env.COSMOS_DB_KEY });
    const db = cosmosClient.database(process.env.COSMOS_DB_DATABASE);
    cosmosContainer = db.container(process.env.COSMOS_DB_CONTAINER);
    useCosmos = true;
    console.log('Using Cosmos DB for tasks persistence');
  } catch (e) { console.warn('Cosmos init failed, falling back to file storage', e); useCosmos = false; }
}

// In-memory cache to improve local latency for demo
let CACHE = { tasks: [] };
try {
  if (fs.existsSync(DATA_FILE)) {
    CACHE = JSON.parse(fs.readFileSync(DATA_FILE, 'utf8')) || { tasks: [] };
  } else {
    fs.writeFileSync(DATA_FILE, JSON.stringify(CACHE, null, 2));
  }
} catch (e) { CACHE = { tasks: [] }; }

function persistAsync() {
  fs.writeFile(DATA_FILE, JSON.stringify(CACHE, null, 2), (err) => { if (err) console.error('Persist error', err); });
}

async function getTasksForUser(user){
  if (useCosmos && cosmosContainer) {
    const querySpec = { query: 'SELECT * FROM c WHERE c.owner=@owner OR c.owner="demo"', parameters: [{ name: '@owner', value: user }] };
    const { resources } = await cosmosContainer.items.query(querySpec).fetchAll();
    return resources;
  }
  return CACHE.tasks.filter(t => t.owner === user || t.owner === 'demo');
}

async function createTaskForUser(user, item){
  item.id = item.id || Date.now().toString(36);
  item.owner = user;
  if (useCosmos && cosmosContainer) {
    const { resource } = await cosmosContainer.items.create(item);
    return resource;
  }
  CACHE.tasks.push(item); persistAsync(); return item;
}

async function deleteTaskById(id){
  if (useCosmos && cosmosContainer) {
    // in Cosmos you need partition key; this demo assumes id is unique and container is set up without strict PK enforcement
    const q = { query: 'SELECT * FROM c WHERE c.id=@id', parameters:[{name:'@id',value:id}] };
    const { resources } = await cosmosContainer.items.query(q).fetchAll();
    for (const r of resources) {
      await cosmosContainer.item(r.id, r.id).delete();
    }
    return true;
  }
  CACHE.tasks = CACHE.tasks.filter(t => t.id !== id); persistAsync(); return true;
}

module.exports = async function (context, req) {
  // Determine user: prefer x-azuread-sub added by api_shim when validating tokens, else demo fallback
  const user = (req.headers && (req.headers['x-azuread-sub'] || req.headers['x-azuread-sub'.toLowerCase()])) || 'demo';
  const method = (req.method || 'GET').toUpperCase();
  if (method === 'GET') {
    const tasks = await getTasksForUser(user);
    context.res = { status: 200, body: { tasks } }; return;
  }
  if (method === 'POST') {
    const item = req.body || {};
    const created = await createTaskForUser(user, item);
    context.res = { status: 201, body: created }; return;
  }
  if (method === 'DELETE') {
    const id = req.query.id;
    await deleteTaskById(id);
    context.res = { status: 200, body: { ok: true } }; return;
  }
  context.res = { status: 400, body: { error: 'Unknown method' } };
};
