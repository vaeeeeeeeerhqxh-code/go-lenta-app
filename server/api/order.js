// Точка входа для Vercel: /api/order
// Логика лежит в ../lib/order.js — её же использует dev.js для проверки.

const { handleOrder } = require('../lib/order');

module.exports = async function handler(req, res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Headers', 'content-type, x-app-key');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');

  if (req.method === 'OPTIONS') return res.status(204).end();
  if (req.method !== 'POST') {
    return res.status(405).json({ ok: false, error: 'Только POST.' });
  }

  let body = req.body || {};
  if (typeof body === 'string') {
    try {
      body = JSON.parse(body || '{}');
    } catch (_) {
      return res.status(400).json({ ok: false, error: 'Ожидается JSON.' });
    }
  }

  const result = await handleOrder({ headers: req.headers, body });
  return res.status(result.status).json(result.payload);
};
