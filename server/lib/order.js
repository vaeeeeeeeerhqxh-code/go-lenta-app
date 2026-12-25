// Ядро приёма заявок: одна логика для сервера и для проверки на компьютере.
//
// Переменные окружения:
//   APP_KEY     — ключ, который приложение и сайт шлют в заголовке x-app-key
//   MANAGER_WA  — номер менеджера для ссылки WhatsApp (по умолчанию 77020041465)
//
// Заявка возвращает номер и ссылку на PDF. Дальше клиент открывает
// WhatsApp с менеджером — сообщение отправляет сам клиент, как на сайте.

const { put } = require('@vercel/blob');

const WA_MANAGER = process.env.MANAGER_WA || '77020041465';

const DESIGN_LABELS = {
  name: 'Надпись',
  name_person: 'Имя на ленте',
  title: 'Товар',
  bottom: 'Нижняя надпись',
  klass: 'Класс',
  klass2: 'Класс 2',
  font: 'Шрифт',
  fill: 'Цвет ленты',
  fill_name: 'Цвет ленты',
  tcolor: 'Цвет надписи',
  orn_l: 'Узор слева',
  orn_r: 'Узор справа',
  flourish: 'Росчерк',
  border: 'Кайма',
  preset: 'Пресет',
};

function orderCode() {
  const d = new Date();
  const p = (n) => String(n).padStart(2, '0');
  const stamp = `${d.getFullYear()}${p(d.getMonth() + 1)}${p(d.getDate())}`;
  const rnd = Math.floor(1000 + Math.random() * 9000);
  return `GO-${stamp}-${rnd}`;
}

function digits(value) {
  return String(value || '').replace(/\D/g, '');
}

function designLines(design) {
  if (!design || typeof design !== 'object') return '—';
  const rows = [];
  for (const key of Object.keys(DESIGN_LABELS)) {
    const value = design[key];
    if (value === undefined || value === null || value === '') continue;
    if (key === 'fill_name' && design.fill !== undefined) continue;
    rows.push(`• ${DESIGN_LABELS[key]}: ${value}`);
  }
  return rows.length ? rows.join('\n') : '—';
}

// Кладёт PDF в хранилище Vercel Blob и отдаёт ссылку. Без хранилища — null.
async function savePdf(code, pdf, headers) {
  const oidcToken =
    headers['x-vercel-oidc-token'] || process.env.VERCEL_OIDC_TOKEN;
  const storeId = process.env.BLOB_STORE_ID;
  if (!oidcToken || !storeId) return null;
  try {
    const { url } = await put(
      `orders/${code}.pdf`,
      Buffer.from(pdf, 'base64'),
      {
        access: 'public',
        contentType: 'application/pdf',
        addRandomSuffix: true,
        oidcToken,
        storeId,
      }
    );
    return url;
  } catch (e) {
    console.error('blob error:', e.message);
    return null;
  }
}

// Возвращает { status, payload }.
async function handleOrder({ headers = {}, body = {} }) {
  if (!process.env.APP_KEY) {
    return { status: 500, payload: { ok: false, error: 'Сервер не настроен.' } };
  }
  if (headers['x-app-key'] !== process.env.APP_KEY) {
    return { status: 401, payload: { ok: false, error: 'Нет доступа.' } };
  }

  const name = String(body.name || '').trim().slice(0, 80);
  const city = String(body.city || '').trim().slice(0, 60);
  const phone = digits(body.phone);
  const comment = String(body.comment || '').trim().slice(0, 1500);
  const design = body.design || null;
  const pdf = typeof body.pdfBase64 === 'string' ? body.pdfBase64 : '';

  if (name.length < 2) {
    return { status: 400, payload: { ok: false, error: 'Укажите имя.' } };
  }
  if (phone.length !== 11) {
    return {
      status: 400,
      payload: { ok: false, error: 'Телефон должен быть из 11 цифр.' },
    };
  }
  const code = orderCode();
  const title = String(body.title || '').trim().slice(0, 120);
  const pdfUrl = pdf ? await savePdf(code, pdf, headers) : null;

  // Текст, который клиент отправит менеджеру в WhatsApp.
  const waText = [
    `Заявка ${code} с GO LENTA`,
    `Товар: ${title || '—'}`,
    `Имя: ${name}`,
    `Телефон: +${phone}`,
    city ? `Город: ${city}` : '',
    comment ? `Комментарий: ${comment}` : '',
    '',
    'Дизайн:',
    designLines(design),
    pdfUrl ? `\nМакет PDF: ${pdfUrl}` : '',
  ]
    .filter((line) => line !== '')
    .join('\n');

  return {
    status: 200,
    payload: {
      ok: true,
      code,
      pdf: pdfUrl,
      wa: `https://wa.me/${WA_MANAGER}?text=${encodeURIComponent(waText)}`,
    },
  };
}

module.exports = { handleOrder, orderCode, digits, designLines };
