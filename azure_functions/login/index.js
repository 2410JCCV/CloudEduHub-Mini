const jwt = require('jsonwebtoken');
const fs = require('fs');

module.exports = async function (context, req) {
  context.log('Login function processed a request.');
  const { username, password } = req.body || {};
  // Demo: single test user
  if (username === 'demo' && password === 'demo') {
    const secret = process.env.JWT_SECRET || 'dev-secret-change-me';
    const token = jwt.sign({ sub: 'demo', name: 'Demo User' }, secret, { expiresIn: '12h' });
    context.res = {
      status: 200,
      body: { token }
    };
  } else {
    context.res = { status: 401, body: { error: 'Credenciales inválidas (usar demo/demo)' } };
  }
};
