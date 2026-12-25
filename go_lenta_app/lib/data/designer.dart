import 'package:flutter/material.dart';

/// Данные конструктора ленты — как на сайте go-lenta.kz.
/// 26 цветов, 5 готовых дизайнов, 8 шрифтов, узоры по краям и кайма.

class RibbonColor {
  const RibbonColor(this.number, this.name, this.color);
  final int number;
  final String name;
  final Color color;

  String get label => '№$number $name';
}

const ribbonColors = <RibbonColor>[
  RibbonColor(1, 'Белый', Color(0xFFFFFFFF)),
  RibbonColor(2, 'Молочный', Color(0xFFF3EAD8)),
  RibbonColor(3, 'Шампань', Color(0xFFE8D3A9)),
  RibbonColor(4, 'Золотой', Color(0xFFD4A63C)),
  RibbonColor(5, 'Серебряный', Color(0xFFC7C9CC)),
  RibbonColor(6, 'Серый', Color(0xFF8C8F94)),
  RibbonColor(7, 'Чёрный', Color(0xFF1C1C1C)),
  RibbonColor(8, 'Красный', Color(0xFFC8102E)),
  RibbonColor(9, 'Тёмно-красный', Color(0xFF8B0D1D)),
  RibbonColor(10, 'Бордо', Color(0xFF6E1530)),
  RibbonColor(11, 'Вишнёвый', Color(0xFF7B1238)),
  RibbonColor(12, 'Малиновый', Color(0xFFB0175B)),
  RibbonColor(13, 'Розовый', Color(0xFFF4A6C0)),
  RibbonColor(14, 'Пудровый', Color(0xFFE8C4BC)),
  RibbonColor(15, 'Персиковый', Color(0xFFF6C1A0)),
  RibbonColor(16, 'Лавандовый', Color(0xFFC9B6E4)),
  RibbonColor(17, 'Фиолетовый', Color(0xFF6A2C91)),
  RibbonColor(18, 'Тёмно-фиолетовый', Color(0xFF3F1D63)),
  RibbonColor(19, 'Голубой', Color(0xFF8FC5EA)),
  RibbonColor(20, 'Тиффани', Color(0xFF81D8D0)),
  RibbonColor(21, 'Синий', Color(0xFF1F4FA3)),
  RibbonColor(22, 'Тёмно-синий', Color(0xFF172A55)),
  RibbonColor(23, 'Изумрудный', Color(0xFF0F7A5A)),
  RibbonColor(24, 'Тёмно-зелёный', Color(0xFF1D4D2C)),
  RibbonColor(25, 'Шоколад', Color(0xFF5A3A24)),
  RibbonColor(26, 'Арабская ночь', Color(0xFF262A5C)),
];

/// Цвет надписи: чёрный, золото, серебро.
class InkColor {
  const InkColor(this.key, this.name, this.color);
  final String key;
  final String name;
  final Color color;
}

const inkColors = <InkColor>[
  InkColor('black', 'Чёрный', Color(0xFF111111)),
  InkColor('gold', 'Золото', Color(0xFFC9A227)),
  InkColor('silver', 'Серебро', Color(0xFFB9C0C8)),
];

class RibbonFont {
  const RibbonFont(this.name, this.family);
  final String name;
  final String family;
}

const ribbonFonts = <RibbonFont>[
  RibbonFont('Mon Amour KZ', 'MarckScript'),
  RibbonFont('Mon Amour One', 'GreatVibes'),
  RibbonFont('Mon Amour Two', 'BadScript'),
  RibbonFont('Belissimo Script', 'Parisienne'),
  RibbonFont('Snell Roundhand', 'Sacramento'),
  RibbonFont('Snell Roundhand Black', 'AlexBrush'),
  RibbonFont('AnastasiaScriptC', 'CormorantGaramond'),
  RibbonFont('PopularScript', 'Lobster'),
];

const mainTextPresets = <String>[
  'Jas tulek 2027',
  'Graduate 2027',
  'Tulek 2027',
  'Түлек 2027',
  'Выпускник 2027',
  'Synyp jetekshi 2027',
  'Class teacher 2027',
];

/// Текст, который печатается внутри узора.
class OrnamentSlot {
  const OrnamentSlot({
    required this.x,
    required this.y,
    required this.size,
    required this.maxWidth,
    this.rotated = false,
    this.bold = false,
    this.names = false,
  });

  final double x;
  final double y;
  final double size;
  final double maxWidth;
  final bool rotated;
  final bool bold;

  /// Надпись на ленточке узора (второй текст).
  final bool names;
}

class Ornament {
  const Ornament(this.key, this.label, this.width, this.height,
      [this.slots = const []]);

  final String key;
  final String label;
  final double width;
  final double height;
  final List<OrnamentSlot> slots;

  bool get isEmpty => key.isEmpty;
  bool get hasNameSlot => slots.any((s) => s.names);
}

const leftOrnaments = <Ornament>[
  Ornament('', 'Нет', 1, 1),
  Ornament('e1', 'Корона с классом', 68, 71.37, [
    OrnamentSlot(x: 63.48, y: 34.58, size: 10.58, maxWidth: 55.74, rotated: true),
  ]),
  Ornament('e11', 'Знак бесконечности', 41.12, 58.75, [
    OrnamentSlot(x: 9.07, y: 28.47, size: 10.58, maxWidth: 55.74, rotated: true),
  ]),
  Ornament('e2', 'Герб с короной', 144.37, 79.87, [
    OrnamentSlot(x: 72.87, y: 39.75, size: 16.23, maxWidth: 38.81, rotated: true, bold: true),
    OrnamentSlot(x: 86.13, y: 36.43, size: 7.06, maxWidth: 28.22, rotated: true, bold: true),
    OrnamentSlot(x: 108.68, y: 40.74, size: 9.17, maxWidth: 34.57, rotated: true, names: true),
  ]),
  Ornament('e3', 'Королевская корона', 88.36, 63.55, [
    OrnamentSlot(x: 44.9, y: 57.66, size: 21.17, maxWidth: 85.73),
  ]),
  Ornament('e4', 'Рамка с узором', 92.87, 78.87, [
    OrnamentSlot(x: 44.57, y: 46.75, size: 18.34, maxWidth: 73.73),
  ]),
  Ornament('e5', 'Большая корона', 109.03, 83.02, [
    OrnamentSlot(x: 57.2, y: 78.89, size: 14.11, maxWidth: 43.75),
  ]),
  Ornament('e6', 'Классическая корона', 110.87, 94.62, [
    OrnamentSlot(x: 50.78, y: 88.2, size: 23.28, maxWidth: 81.85),
  ]),
  Ornament('e7', 'Лавр с лентой', 96.2, 75.87, [
    OrnamentSlot(x: 45.68, y: 42.52, size: 17.64, maxWidth: 48.33),
    OrnamentSlot(x: 48.54, y: 66.51, size: 7.76, maxWidth: 29.28, names: true),
  ]),
  Ornament('e8', 'Щит', 86.53, 80.03, [
    OrnamentSlot(x: 41.78, y: 48.5, size: 19.05, maxWidth: 49.39, bold: true),
  ]),
  Ornament('e9', 'Малый герб', 107.03, 64.03, [
    OrnamentSlot(x: 53.6, y: 51.68, size: 11.29, maxWidth: 25.4, bold: true),
  ]),
  Ornament('e10', 'Оливковая ветвь', 102.53, 58.03, [
    OrnamentSlot(x: 50.37, y: 23.02, size: 14.11, maxWidth: 52.92),
  ]),
];

const rightOrnaments = <Ornament>[
  Ornament('', 'Нет', 1, 1),
  Ornament('r_cap', 'Диплом и шапочка', 81.87, 66.7),
  Ornament('r_feather', 'Перо', 64.03, 62.7),
  Ornament('r_bell', 'Колокольчик с бантом', 95.2, 73.7),
  Ornament('r_bells', 'Два колокольчика', 70.87, 67.53),
  Ornament('r_books', 'Книги и глобус', 71.7, 60.03),
];

class Flourish {
  const Flourish(this.key, this.label, this.width, this.height);
  final String key;
  final String label;
  final double width;
  final double height;
}

const flourishes = <Flourish>[
  Flourish('big', 'Большой узор', 70.07, 39.4),
  Flourish('small', 'Малый узор', 39.57, 11.07),
  Flourish('', 'Без узора', 1, 1),
];

class BorderStyle {
  const BorderStyle(this.key, this.label);
  final String key;
  final String label;
}

const borderStyles = <BorderStyle>[
  BorderStyle('lines', 'Двойная линия'),
  BorderStyle('orn', 'Узорная кайма'),
  BorderStyle('', 'Без каймы'),
];

class DesignPreset {
  const DesignPreset({
    required this.number,
    required this.left,
    required this.right,
    required this.fontIndex,
    required this.text,
    required this.fillIndex,
    required this.inkIndex,
    required this.border,
    this.flourish = '',
  });

  final int number;
  final String left;
  final String right;
  final int fontIndex;
  final String text;
  final int fillIndex;
  final int inkIndex;
  final String border;
  final String flourish;
}

/// ТОП-5 готовых дизайнов. У каждого свой цвет, шрифт, узоры и кайма.
const designPresets = <DesignPreset>[
  DesignPreset(
    number: 1,
    left: 'e7',
    right: 'r_feather',
    fontIndex: 0,
    text: 'Jas tulek 2027',
    fillIndex: 0,
    inkIndex: 0,
    border: 'lines',
  ),
  DesignPreset(
    number: 2,
    left: 'e6',
    right: 'r_cap',
    fontIndex: 1,
    text: 'Graduate 2027',
    fillIndex: 21,
    inkIndex: 1,
    border: 'orn',
  ),
  DesignPreset(
    number: 3,
    left: 'e2',
    right: 'r_feather',
    fontIndex: 2,
    text: 'Jas tulek 2027',
    fillIndex: 9,
    inkIndex: 1,
    border: 'lines',
    flourish: 'small',
  ),
  DesignPreset(
    number: 4,
    left: 'e11',
    right: 'r_bells',
    fontIndex: 3,
    text: 'Jas tulek 2027',
    fillIndex: 22,
    inkIndex: 2,
    border: 'orn',
  ),
  DesignPreset(
    number: 5,
    left: 'e10',
    right: 'r_bell',
    fontIndex: 4,
    text: 'Jas tulek 2027',
    fillIndex: 25,
    inkIndex: 1,
    border: 'lines',
    flourish: 'big',
  ),
];

Ornament ornamentByKey(String key) {
  for (final o in leftOrnaments) {
    if (o.key == key) return o;
  }
  for (final o in rightOrnaments) {
    if (o.key == key) return o;
  }
  return const Ornament('', 'Нет', 1, 1);
}

/// Тёмный или светлый цвет ленты — для контраста каймы.
bool isLightColor(Color color) => color.computeLuminance() > 0.6;
