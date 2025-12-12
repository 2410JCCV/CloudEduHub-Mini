const request = require('supertest');
const path = require('path');
const cp = require('child_process');

let serverProc;
beforeAll((done)=>{
  // start the shim as a child process for tests
  serverProc = cp.spawn('node', ['api_shim.js'], { cwd: path.join(__dirname,'..'), stdio: 'ignore' });
  // wait briefly
  setTimeout(done, 600);
});
afterAll(()=>{ if (serverProc) serverProc.kill(); });

test('GET /api/tasks returns 200', async ()=>{
  const res = await request('http://localhost:8001').get('/api/tasks');
  expect(res.status).toBe(200);
  expect(res.body).toHaveProperty('tasks');
});
