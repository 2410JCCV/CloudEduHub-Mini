const fs = require('fs');
const path = require('path');

module.exports = async function (context, req) {
  // Demo: write a log entry to simulate Teams sync
  const payload = req.body || {};
  const dir = path.join(__dirname,'..','data');
  if (!fs.existsSync(dir)) fs.mkdirSync(dir,{recursive:true});
  const log = { time: new Date().toISOString(), payload };
  fs.appendFileSync(path.join(dir,'teams_sync.log'), JSON.stringify(log)+"\n");
  context.res = { status: 200, body: { ok: true, message: 'Simulación de sincronización con Teams completada (demo).' } };
};
