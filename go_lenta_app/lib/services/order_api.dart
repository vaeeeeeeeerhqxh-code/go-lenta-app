import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../config.dart';
import '../data/designer.dart';
import '../widgets/ribbon_preview.dart';

/// Ответ сервера на заявку.
class OrderResult {
  const OrderResult({this.code, this.waUrl, this.error});

  final String? code;
  final String? waUrl;
  final String? error;

  bool get ok => code != null;

  factory OrderResult.error(String message) => OrderResult(error: message);
}

/// Параметры дизайна в понятном виде — менеджер читает их в Telegram.
Map<String, String> designPayload(RibbonDesign design) {
  final flourishLabel = design.flourish.isEmpty
      ? 'Без узора'
      : flourishes.firstWhere((f) => f.key == design.flourish).label;
  final borderLabel = borderStyles.firstWhere((b) => b.key == design.border).label;

  return {
    'name': design.mainText,
    if (design.name.trim().isNotEmpty) 'name_person': design.name,
    if (design.school.trim().isNotEmpty) 'bottom': design.school,
    if (design.klass.trim().isNotEmpty) 'klass': design.klass,
    if (design.klass2.trim().isNotEmpty) 'klass2': design.klass2,
    'font': design.font.name,
    'fill': design.fill.label,
    'tcolor': design.ink.name,
    'orn_l': ornamentByKey(design.ornLeft).label,
    'orn_r': ornamentByKey(design.ornRight).label,
    'flourish': flourishLabel,
    'border': borderLabel,
  };
}

/// Отправляет заявку на сервер. Сервер пересылает её менеджеру
/// вместе с PDF и возвращает номер заказа и ссылку на WhatsApp.
Future<OrderResult> sendOrder({
  required String title,
  required String name,
  required String city,
  required String phone,
  String? comment,
  RibbonDesign? design,
  Uint8List? pdf,
}) async {
  if (!AppConfig.orderApiReady) {
    return OrderResult.error('Сервер заявок не задан.');
  }

  final base = AppConfig.orderApi.replaceAll(RegExp(r'/+$'), '');
  final uri = Uri.parse('$base/api/order');

  final body = <String, dynamic>{
    'name': name,
    'city': city,
    'phone': phone,
    'comment': comment ?? '',
    'title': title,
    'lang': 'ru',
    if (design != null) 'design': designPayload(design),
    if (pdf != null) 'pdfBase64': base64Encode(pdf),
  };

  HttpClient? client;
  try {
    client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    final request = await client.postUrl(uri);
    request.headers.contentType = ContentType('application', 'json', charset: 'utf-8');
    request.headers.set('x-app-key', AppConfig.orderApiKey);
    request.add(utf8.encode(jsonEncode(body)));

    final response = await request.close().timeout(const Duration(seconds: 60));
    final text = await utf8.decoder.bind(response).join();
    final data = text.isEmpty ? <String, dynamic>{} : jsonDecode(text);

    if (response.statusCode == 200 && data['ok'] == true) {
      return OrderResult(
        code: data['code']?.toString(),
        waUrl: data['wa']?.toString(),
      );
    }
    return OrderResult.error(
      (data['error'] as String?) ?? 'Сервер ответил ошибкой. Попробуйте позже.',
    );
  } catch (_) {
    return OrderResult.error('Нет связи с сервером. Проверьте интернет.');
  } finally {
    client?.close(force: true);
  }
}
