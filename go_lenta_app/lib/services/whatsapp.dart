import 'package:url_launcher/url_launcher.dart';

import '../data/catalog.dart';

/// Открывает WhatsApp с готовым сообщением менеджеру.
Future<bool> openWhatsApp(String message) async {
  final uri = Uri.https('wa.me', '/$whatsAppNumber', {'text': message});
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// Открывает любую ссылку во внешнем приложении.
Future<bool> openUrl(String url) async {
  try {
    return await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}

Future<bool> callManager() async {
  final uri = Uri.parse('tel:+$whatsAppNumber');
  try {
    return await launchUrl(uri);
  } catch (_) {
    return false;
  }
}

/// Текст заявки точно как на сайте:
/// товар, цена со старой ценой, состав, количество и примерная сумма.
String productOrderMessage({
  String? category,
  required String title,
  int? price,
  int? oldPrice,
  List<String> includes = const [],
  required int quantity,
}) {
  // На сайте в суммах неразрывный пробел, повторяем.
  String money(int value) => tenge(value).replaceAll(' ', '\u00A0');
  final head =
      (category == null || category.isEmpty) ? title : '$category — $title';
  final lines = <String>[
    'Здравствуйте! Хочу заказать с сайта GO LENTA:',
    '✅ $head',
    if (price != null)
      oldPrice != null && oldPrice > price
          ? '💰 ${money(price)} (вместо ${money(oldPrice)}) / за выпускника'
          : '💰 ${money(price)}',
    if (includes.isNotEmpty) 'Входит: ${includes.join(', ')}',
    'Количество выпускников: $quantity',
    if (price != null && quantity > 1)
      'Примерная сумма: ${money(price * quantity)}',
  ];
  return lines.join('\n');
}

String orderMessage({
  required String product,
  int? price,
  required int quantity,
  required String name,
  required String city,
  required String phone,
  String? comment,
  String? design,
}) {
  final lines = <String>[
    'Здравствуйте! Хочу заказать с GO LENTA:',
    '',
    '• $product',
    if (price != null) '• ${tenge(price)} за выпускника',
    '',
    'Количество выпускников: $quantity',
    if (price != null) 'Примерная сумма: ${tenge(price * quantity)}',
    '',
    'Имя: $name',
    'Город: $city',
    'Телефон: $phone',
    if (design != null && design.trim().isNotEmpty) ...[
      'Дизайн:',
      ...design.split('\n').map((line) => '• ${line.trim()}'),
    ],
    if (comment != null && comment.trim().isNotEmpty) 'Комментарий: $comment',
  ];
  return lines.join('\n');
}
