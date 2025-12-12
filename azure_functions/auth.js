const jwksClient = require('jwks-rsa');
const jwt = require('jsonwebtoken');

// Minimal Azure AD JWT validation helper.
// Requires environment variables: AZURE_TENANT_ID or OPENID_CONFIG_URI
// If AZURE_TENANT_ID is set, openid config will be derived from it.

function getOpenIdConfigUrl() {
  if (process.env.OPENID_CONFIG_URI) return process.env.OPENID_CONFIG_URI;
  const tid = process.env.AZURE_TENANT_ID;
  if (tid) return `https://login.microsoftonline.com/${tid}/.well-known/openid-configuration`;
  return null;
}

let clientCache = null;
let issuer = null;

async function init() {
  if (clientCache) return clientCache;
  const openid = getOpenIdConfigUrl();
  if (!openid) throw new Error('No OPENID_CONFIG_URI or AZURE_TENANT_ID set');
  // fetch openid config
  const rp = await fetch(openid).then(r=>r.json());
  issuer = rp.issuer;
  clientCache = jwksClient({ jwksUri: rp.jwks_uri, cache: true, cacheMaxEntries: 5, cacheMaxAge: 600000 });
  return clientCache;
}

function getKey(header, callback) {
  clientCache.getSigningKey(header.kid, function(err, key) {
    if (err) return callback(err);
    const signingKey = key.getPublicKey();
    callback(null, signingKey);
  });
}

async function verifyToken(token) {
  await init();
  return new Promise((resolve, reject) => {
    jwt.verify(token, getKey, { algorithms: ['RS256'], issuer }, function(err, decoded){
      if (err) return reject(err);
      resolve(decoded);
    });
  });
}

module.exports = { init, verifyToken };
