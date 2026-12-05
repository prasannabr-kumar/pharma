// DigiPharma on the local network: serves the web app (web\) on port 8080 and passes /api/* to the API on this PC (http://localhost:5199).
// The API itself stays on localhost; other devices only need port 8080. No extra packages needed: node serve-web.js
const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = Number(process.env.WEB_PORT || 8080);
const API = { host: '127.0.0.1', port: Number(process.env.API_PORT || 5199) };
const ROOT = path.join(__dirname, 'web');
const TYPES = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml',
  '.png': 'image/png', '.jpg': 'image/jpeg', '.ico': 'image/x-icon', '.woff2': 'font/woff2', '.woff': 'font/woff', '.ttf': 'font/ttf', '.map': 'application/json' };

http.createServer((req, res) => {
  if (req.url.startsWith('/api/') || req.url === '/api') {
    const headers = { ...req.headers, 'x-forwarded-for': req.socket.remoteAddress, 'x-forwarded-proto': 'http' };
    const up = http.request({ ...API, method: req.method, path: req.url, headers }, (r) => { res.writeHead(r.statusCode, r.headers); r.pipe(res); });
    up.on('error', () => { if (!res.headersSent) res.writeHead(502, { 'content-type': 'application/json' }); res.end('{"message":"The DigiPharma API is not running on this PC."}'); });
    req.pipe(up);
    return;
  }
  const clean = decodeURIComponent(req.url.split('?')[0]);
  let file = path.normalize(path.join(ROOT, clean));
  if (!file.startsWith(ROOT)) { res.writeHead(400); return res.end(); }
  fs.stat(file, (err, st) => {
    if (err || st.isDirectory()) file = path.join(ROOT, 'index.html');        // every app address opens the app
    const ext = path.extname(file).toLowerCase();
    const cache = ext === '.html' || file.endsWith('config.js') ? 'no-cache' : 'public, max-age=31536000, immutable';
    res.writeHead(200, { 'content-type': TYPES[ext] || 'application/octet-stream', 'cache-control': cache });
    fs.createReadStream(file).pipe(res);
  });
}).listen(PORT, '0.0.0.0', () => console.log(`DigiPharma web on http://0.0.0.0:${PORT} (API -> http://localhost:${API.port})`));

