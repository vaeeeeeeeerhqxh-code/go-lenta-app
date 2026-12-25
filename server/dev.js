// Локальный сервер для проверки на компьютере: node dev.js
// Работает так же, как на хостинге: POST /api/order
// Переменные берутся из файла .env в этой папке (если он есть).

const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');

const envFile = path.join(__dirname, '.env');
if (fs.existsSync(envFile)) {
  for (const line of fs.readFileSync(envFile, 'utf8').split('\n')) {
    const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
    if (m && !process.env[m[1]]) process.env[m[1]] = m[2].replace(/^"|"$/g, '');
  }
}

const { handleOrder } = require('./lib/order');

const PORT = Number(process.env.PORT || 8080);

const server = http.createServer((req, res) => {
  const send = (status, payload) => {
    res.writeHead(status, {
      'Content-Type': 'application/json; charset=utf-8',
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': 'content-type, x-app-key',
      'Access-Control-Allow-Methods': 'POST, OPTIONS',
    });
    res.end(JSON.stringify(payload));
  };

  if (req.method === 'OPTIONS') return send(204, {});

  if (req.method === 'GET' && req.url === '/health') {
    return send(200, {
      ok: true,
      key: Boolean(process.env.APP_KEY),
      manager: process.env.MANAGER_WA || '77020041465',
    });
  }

  if (req.method !== 'POST' || !req.url.startsWith('/api/order')) {
    return send(404, { ok: false, error: 'Не найдено.' });
  }

  let raw = '';
  req.on('data', (chunk) => {
    raw += chunk;
    if (raw.length > 12 * 1024 * 1024) req.destroy();
  });
  req.on('end', async () => {
    let body = {};
    if (raw) {
      try {
        body = JSON.parse(raw);
      } catch (_) {
        return send(400, { ok: false, error: 'Ожидается JSON.' });
      }
    }
    const result = await handleOrder({ headers: req.headers, body });
    send(result.status, result.payload);
  });
});

server.listen(PORT, '127.0.0.1', () => {
  console.log(`Сервер заявок слушает http://127.0.0.1:${PORT}`);
});
