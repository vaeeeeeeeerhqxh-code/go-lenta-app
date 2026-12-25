/// Каталог GO LENTA: товары, категории и бонусы.
/// Данные взяты с сайта go-lenta.kz (цены на декабрь 2026).
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.category,
    required this.image,
    required this.price,
    required this.oldPrice,
    required this.includes,
    this.gifts = const [],
    this.note,
  });

  final String id;
  final String title;
  final String category;
  final String image;
  final int price;
  final int oldPrice;
  final List<String> includes;
  final List<String> gifts;
  final String? note;

  int get discount => (((oldPrice - price) / oldPrice) * 100).round();

  String get priceText => tenge(price);
  String get oldPriceText => tenge(oldPrice);
}

String tenge(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '${buffer.toString()} ₸';
}

const categories = <String>[
  'Выпускники 9–11 классов',
  'Выпускники 4 класса',
  'Сатиновые шарф-ленты',
  'Тканевые шарф-ленты',
];

const categoryHints = <String, String>{
  'Выпускники 9–11 классов': 'Комбо с лентой, колокольчиком и погоном',
  'Выпускники 4 класса': 'Комбо с бантами или бабочкой',
  'Сатиновые шарф-ленты': 'Блестящие и лёгкие, доступнее по цене',
  'Тканевые шарф-ленты': 'Плотная ткань, премиальный вид',
};

const commonBonuses = <String>[
  'По 2 булавки к каждой ленте',
  'Доставка бесплатно по Казахстану',
  'Подарок в зависимости от комбо',
  'Бесплатный макет до печати',
];

const products = <Product>[
  Product(
    id: 's-lenta',
    title: 'Именная лента',
    category: 'Выпускники 9–11 классов',
    image: 'assets/img/combo-atauly.webp',
    price: 990,
    oldPrice: 1890,
    includes: ['Лента (именная)'],
    gifts: ['От 15 шт — учителю лента'],
  ),
  Product(
    id: 's-std1',
    title: 'STANDART 1',
    category: 'Выпускники 9–11 классов',
    image: 'assets/img/combo-standart-1.webp',
    price: 1390,
    oldPrice: 2190,
    includes: ['Лента (именная)', 'Колокольчик (стандарт)'],
    gifts: ['От 15 шт — учителю лента и колокольчик'],
  ),
  Product(
    id: 's-std2',
    title: 'STANDART 2',
    category: 'Выпускники 9–11 классов',
    image: 'assets/img/combo-standart-2.webp',
    price: 1890,
    oldPrice: 2490,
    includes: ['Лента (именная)', 'Погон с цепью (стандарт)'],
    gifts: ['От 15 шт — учителю лента'],
  ),
  Product(
    id: 's-easy',
    title: 'EASY',
    category: 'Выпускники 9–11 классов',
    image: 'assets/img/combo-easy.webp',
    price: 2090,
    oldPrice: 2790,
    includes: [
      'Лента (именная)',
      'Колокольчик (стандарт)',
      'Погон с цепью (стандарт)',
    ],
    gifts: ['От 15 шт — учителю лента, колокольчик и погон'],
  ),
  Product(
    id: 's-vip',
    title: 'VIP',
    category: 'Выпускники 9–11 классов',
    image: 'assets/img/combo-vip.webp',
    price: 2490,
    oldPrice: 3990,
    includes: [
      'Лента (именная)',
      'Колокольчик с цепью',
      'Погон с цепью (стандарт)',
    ],
    gifts: ['От 15 шт — учителю лента, колокольчик с цепью и погон'],
  ),
  Product(
    id: 's-premium',
    title: 'PREMIUM',
    category: 'Выпускники 9–11 классов',
    image: 'assets/img/combo-premium.webp',
    price: 2990,
    oldPrice: 4790,
    includes: [
      'Лента (именная)',
      'Колокольчик с цепью',
      'Погон с цепью (стандарт)',
      'Стразы в подарок (на всю надпись)',
    ],
    gifts: [
      'От 15 шт — учителю полное комбо',
      'Подарок: статуэтка или брелок-пазл',
    ],
  ),
  Product(
    id: 's-luxury',
    title: 'LUXURY',
    category: 'Выпускники 9–11 классов',
    image: 'assets/img/combo-luxury.webp',
    price: 4190,
    oldPrice: 6390,
    includes: [
      'Лента (именная)',
      'Колокольчик с цепью',
      'Погон с цепью (стандарт)',
      'Стразы в подарок (на всю надпись)',
      'Банты со стразами и бабочка',
    ],
    gifts: [
      'От 15 шт — учителю полное комбо',
      'Подарок: флаг класса или сердца на память',
    ],
  ),
  Product(
    id: 'j-lenta',
    title: 'Именная лента',
    category: 'Выпускники 4 класса',
    image: 'assets/img/c4-atauly.webp',
    price: 890,
    oldPrice: 1790,
    includes: ['Лента (именная)'],
    gifts: ['От 15 шт — учителю лента'],
  ),
  Product(
    id: 'j-1',
    title: 'Комбо 1',
    category: 'Выпускники 4 класса',
    image: 'assets/img/c4-1.webp',
    price: 1090,
    oldPrice: 2240,
    includes: ['Лента (именная)', 'Колокольчик (стандарт)'],
    gifts: ['От 15 шт — учителю лента и колокольчик'],
  ),
  Product(
    id: 'j-2',
    title: 'Комбо 2',
    category: 'Выпускники 4 класса',
    image: 'assets/img/c4-2.webp',
    price: 1790,
    oldPrice: 2790,
    includes: [
      'Лента (именная)',
      'Пышные банты (2 шт) или бабочка',
    ],
    gifts: ['От 15 шт — учителю лента и колокольчик'],
  ),
  Product(
    id: 'j-3',
    title: 'Комбо 3',
    category: 'Выпускники 4 класса',
    image: 'assets/img/c4-3.webp',
    price: 1990,
    oldPrice: 3790,
    includes: [
      'Лента (именная)',
      'Колокольчик (стандарт)',
      'Пышные банты (2 шт) или бабочка',
    ],
    gifts: ['От 15 шт — учителю лента и колокольчик'],
  ),
  Product(
    id: 'j-4',
    title: 'Комбо 4',
    category: 'Выпускники 4 класса',
    image: 'assets/img/c4-4.webp',
    price: 2390,
    oldPrice: 4190,
    includes: [
      'Лента (именная)',
      'Колокольчик с цепью',
      'Пышные банты (2 шт) или бабочка',
      'Стразы (на всю надпись)',
    ],
    gifts: ['От 15 шт — учителю лента и колокольчик с цепью'],
  ),
  Product(
    id: 'j-5',
    title: 'Комбо 5',
    category: 'Выпускники 4 класса',
    image: 'assets/img/c4-5.webp',
    price: 2790,
    oldPrice: 4790,
    includes: [
      'Лента (именная)',
      'Колокольчик с цепью',
      'Погон с цепью (стандарт)',
      'Пышные банты (2 шт) или бабочка',
      'Стразы (на всю надпись)',
    ],
    gifts: ['От 15 шт — учителю полное комбо', 'Подарок: статуэтка'],
  ),
  Product(
    id: 'sat-1',
    title: 'Комплект 1',
    category: 'Сатиновые шарф-ленты',
    image: 'assets/img/satin-1.webp',
    price: 1690,
    oldPrice: 3090,
    includes: [
      'Сатиновая шарф-лента (именная)',
      'Классический колокольчик',
    ],
  ),
  Product(
    id: 'sat-2',
    title: 'Комплект 2',
    category: 'Сатиновые шарф-ленты',
    image: 'assets/img/satin-2.webp',
    price: 1890,
    oldPrice: 3790,
    includes: [
      'Сатиновая шарф-лента с бахромой (именная)',
      'Классический колокольчик',
    ],
  ),
  Product(
    id: 'sat-3',
    title: 'Комплект 3',
    category: 'Сатиновые шарф-ленты',
    image: 'assets/img/satin-3.webp',
    price: 2290,
    oldPrice: 4090,
    includes: [
      'Сатиновая шарф-лента с кисточкой (именная)',
      'Колокольчик с клипсой (с цепью)',
    ],
  ),
  Product(
    id: 'sat-4',
    title: 'Комплект 4',
    category: 'Сатиновые шарф-ленты',
    image: 'assets/img/satin-4.webp',
    price: 2490,
    oldPrice: 4390,
    includes: [
      'Сатиновая шарф-лента с бахромой и окантовкой (именная)',
      'Классический колокольчик',
    ],
  ),
  Product(
    id: 'sat-5',
    title: 'Комплект 5',
    category: 'Сатиновые шарф-ленты',
    image: 'assets/img/satin-5.webp',
    price: 2690,
    oldPrice: 4790,
    includes: [
      'Сатиновая шарф-лента с кисточкой (именная)',
      'Ленточный бант / бабочка',
    ],
  ),
  Product(
    id: 'fab-fringe',
    title: 'Тканевая лента с бахромой',
    category: 'Тканевые шарф-ленты',
    image: 'assets/img/fabric-fringe.webp',
    price: 3790,
    oldPrice: 7490,
    includes: ['Тканевая лента (именная)', 'Бахрома'],
    note: 'Бахрома отдельно: 1 390 ₸',
  ),
  Product(
    id: 'fab-style',
    title: 'Комплект STYLE',
    category: 'Тканевые шарф-ленты',
    image: 'assets/img/fabric-style.webp',
    price: 3790,
    oldPrice: 7390,
    includes: ['Тканевая шарф-лента с кисточкой (именная)'],
  ),
  Product(
    id: 'fab-elegance',
    title: 'Комплект ELEGANCE',
    category: 'Тканевые шарф-ленты',
    image: 'assets/img/fabric-elegance.webp',
    price: 3850,
    oldPrice: 7590,
    includes: ['Тканевая шарф-лента с бахромой (именная)'],
  ),
  Product(
    id: 'fab-premium',
    title: 'Комплект PREMIUM',
    category: 'Тканевые шарф-ленты',
    image: 'assets/img/fabric-premium.webp',
    price: 4290,
    oldPrice: 8790,
    includes: [
      'Тканевая шарф-лента с кисточкой (именная)',
      'Колокольчик с клипсой (с цепью)',
    ],
  ),
  Product(
    id: 'fab-classic',
    title: 'Комплект CLASSIC',
    category: 'Тканевые шарф-ленты',
    image: 'assets/img/fabric-classic.webp',
    price: 4790,
    oldPrice: 9190,
    includes: [
      'Тканевая шарф-лента с бахромой и окантовкой (именная)',
    ],
  ),
];

List<Product> productsOf(String category) =>
    products.where((p) => p.category == category).toList();

/// Товары по отдельности: можно добавить к комбо или купить отдельно.
class Accessory {
  const Accessory({
    required this.id,
    required this.title,
    required this.image,
    required this.price,
    required this.oldPrice,
  });

  final String id;
  final String title;
  final String image;
  final int price;
  final int oldPrice;

  int get discount => (((oldPrice - price) / oldPrice) * 100).round();
}

const accessories = <Accessory>[
  Accessory(
    id: 'a-lenta',
    title: 'Именная лента',
    image: 'assets/img/item-atauly-lenta.webp',
    price: 990,
    oldPrice: 1890,
  ),
  Accessory(
    id: 'a-bell-std',
    title: 'Колокольчик (стандарт)',
    image: 'assets/img/item-bell-std.webp',
    price: 390,
    oldPrice: 690,
  ),
  Accessory(
    id: 'a-bell-clip',
    title: 'Колокольчик на клипсе',
    image: 'assets/img/item-bell-clip.webp',
    price: 600,
    oldPrice: 990,
  ),
  Accessory(
    id: 'a-bell-chain-std',
    title: 'Колокольчик цепь (стандарт)',
    image: 'assets/img/item-bell-chain-std.webp',
    price: 400,
    oldPrice: 990,
  ),
  Accessory(
    id: 'a-bell-chain',
    title: 'Колокольчик с цепью',
    image: 'assets/img/item-bell-chain.webp',
    price: 750,
    oldPrice: 1290,
  ),
  Accessory(
    id: 'a-bell-chain-name',
    title: 'Колокольчик с цепью (с именем)',
    image: 'assets/img/item-bell-chain-name.webp',
    price: 850,
    oldPrice: 1390,
  ),
  Accessory(
    id: 'a-pogon-std',
    title: 'Погон с цепью (стандарт)',
    image: 'assets/img/item-pogon-std.webp',
    price: 990,
    oldPrice: 1890,
  ),
  Accessory(
    id: 'a-pogon-name',
    title: 'Погон с цепью (с именем)',
    image: 'assets/img/item-pogon-name.webp',
    price: 1190,
    oldPrice: 2090,
  ),
  Accessory(
    id: 'a-bant-pair',
    title: 'Бантики парные (2 шт)',
    image: 'assets/img/item-bant-pair.webp',
    price: 1190,
    oldPrice: 2090,
  ),
  Accessory(
    id: 'a-babochka',
    title: 'Бабочка / галстук',
    image: 'assets/img/item-babochka.webp',
    price: 1190,
    oldPrice: 2190,
  ),
  Accessory(
    id: 'a-bant',
    title: 'Бант обычный',
    image: 'assets/img/item-bant.webp',
    price: 1090,
    oldPrice: 1990,
  ),
  Accessory(
    id: 'a-bant-stone',
    title: 'Бант с камнями',
    image: 'assets/img/item-bant-stone.webp',
    price: 1290,
    oldPrice: 2290,
  ),
  Accessory(
    id: 'a-bant-strass',
    title: 'Бант со стразами',
    image: 'assets/img/item-bant-strass.webp',
    price: 1490,
    oldPrice: 2490,
  ),
  Accessory(
    id: 'a-bant-swarovski',
    title: 'Бант «Сваровски»',
    image: 'assets/img/item-bant-swarovski.webp',
    price: 1590,
    oldPrice: 2590,
  ),
];

const stats = <String, String>{
  '6 лет': 'опыта',
  '772 520+': 'лент сделано',
  '925+': 'школ',
  '27': 'городов',
};

const steps = <String, String>{
  'Выбор': 'Выбираете цвет, надпись и количество в приложении.',
  'Макет': 'Готовим бесплатный макет и сверяем каждое имя.',
  'Предоплата': '2 000 ₸ через Kaspi Pay — заказ забронирован.',
  'Фотоотчёт': 'Перед отправкой присылаем фото готовых лент.',
  'Доставка': 'Бесплатно доставляем в любой город Казахстана.',
};

const faq = <(String, String)>[
  (
    'Как сделать заказ?',
    'Выберите комбо в каталоге, нажмите «Заказать» и заполните форму. '
        'Заявка придёт менеджеру в WhatsApp. Затем пришлите список имён '
        'выпускников (Excel, текст или фото), внесите предоплату 2 000 ₸ '
        'и получите фотоотчёт готовых лент.',
  ),
  (
    'Как проходит оплата?',
    'Оплата через Kaspi.kz (Kaspi Pay). Предоплата 2 000 ₸ бронирует заказ. '
        'Остаток — после фото- и видеоотчёта готовых лент.',
  ),
  (
    'Входят ли имена и надписи в цену?',
    'Да, имена и надписи входят в цену. Макет готовим бесплатно и сверяем '
        'с вами до печати.',
  ),
  (
    'Как доставка?',
    'Доставка бесплатная по всему Казахстану: 27 городов и 109 районов. '
        'Когда ленты готовы, присылаем фото- и видеоотчёт в WhatsApp.',
  ),
  (
    'Какие сроки изготовления?',
    'Точный срок менеджер назовёт после согласования макета. Май — горячий '
        'сезон, поэтому заказывайте заранее. Срочные заказы — по договорённости.',
  ),
  (
    'Почему GO LENTA можно доверять?',
    'GO LENTA — зарегистрированный товарный знак в Казахстане '
        '(свидетельство № 115158). За 6 лет изготовили более 772 520 лент '
        'и работали с 925+ школами.',
  ),
];

const whatsAppNumber = '77020041465';
const phoneDisplay = '+7 702 004 14 65';
const address = 'г. Астана, Алматинский район, ул. Шу, 52';
const workingHours = 'Ежедневно 9:00–21:00';
const ribbonSize = '900 × 100 мм, печать 880 × 95 мм';
