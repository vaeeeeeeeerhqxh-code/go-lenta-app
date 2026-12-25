// Проверка настройки сервера: GET /api/health
// Секреты не показывает — только «настроено / не настроено».

module.exports = async function handler(req, res) {
  res.setHeader('Cache-Control', 'no-store');
  if (req.method !== 'GET') {
    res.status(405).json({ ok: false, error: 'Только GET.' });
    return;
  }
  res.status(200).json({
    ok: true,
    appKey: Boolean(process.env.APP_KEY),
    manager: process.env.MANAGER_WA || '77020041465',
  });
};
