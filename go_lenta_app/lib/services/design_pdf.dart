import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../data/catalog.dart';
import '../data/designer.dart';
import '../widgets/ribbon_preview.dart';

/// Сумма для PDF: в шрифте PDF нет знака ₸, пишем «тг».
String _money(int value) => tenge(value).replaceAll(' ₸', ' тг');

/// Данные заявки для PDF.
class DesignPdfInfo {
  const DesignPdfInfo({
    required this.design,
    required this.ribbon,
    required this.customerName,
    required this.city,
    required this.phone,
    required this.comment,
    required this.quantity,
    required this.price,
  });

  final RibbonDesign design;

  /// Картинка ленты (PNG), снятая с превью. Может быть null,
  /// если телефон не смог снять превью: тогда PDF идёт без картинки.
  final Uint8List? ribbon;
  final String customerName;
  final String city;
  final String phone;
  final String comment;
  final int quantity;
  final int price;
}

/// Делает PDF: лист с лентой и всеми параметрами, затем лента в размер.
Future<Uint8List> buildDesignPdfBytes(DesignPdfInfo info) async {
  final base = pw.Font.ttf(
    await rootBundle.load('assets/fonts/PT_Sans-Web-Regular.ttf'),
  );
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/PT_Sans-Web-Bold.ttf'),
  );

  final design = info.design;
  final ribbonImage =
      info.ribbon == null ? null : pw.MemoryImage(info.ribbon!);

  final rows = <List<String>>[
    ['Цвет ленты', design.fill.label],
    ['Шрифт', design.font.name],
    ['Цвет надписи', design.ink.name],
    ['Узор слева', ornamentByKey(design.ornLeft).label],
    ['Узор справа', ornamentByKey(design.ornRight).label],
    [
      'Внешний узор',
      design.flourish.isEmpty
          ? 'Без узора'
          : flourishes.firstWhere((f) => f.key == design.flourish).label,
    ],
    [
      'Кайма',
      borderStyles.firstWhere((b) => b.key == design.border).label,
    ],
    ['Главная надпись', design.mainText],
    if (design.name.trim().isNotEmpty) ['Имя на ленте', design.name],
    if (design.school.trim().isNotEmpty) ['Школа на ленте', design.school],
    if (design.klass.trim().isNotEmpty) ['Класс в узоре', design.klass],
    if (design.klass2.trim().isNotEmpty)
      ['Надпись на ленточке', design.klass2],
    ['Количество', '${info.quantity} шт'],
    ['Сумма', _money(info.price * info.quantity)],
    ['Заказчик', info.customerName],
    ['Город', info.city],
    ['WhatsApp', info.phone],
    if (info.comment.trim().isNotEmpty) ['Комментарий', info.comment],
  ];

  final doc = pw.Document(
    title: 'GO LENTA — дизайн ленты',
    author: 'GO LENTA',
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      theme: pw.ThemeData.withFont(base: base, bold: bold),
      build: (context) => [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('GO LENTA',
                    style: pw.TextStyle(
                        fontSize: 22, fontWeight: pw.FontWeight.bold)),
                pw.Text('Именные выпускные ленты · go-lenta.kz',
                    style:
                        const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
              ],
            ),
            pw.Text('Заявка на дизайн',
                style: pw.TextStyle(
                    fontSize: 12, fontWeight: pw.FontWeight.bold)),
          ],
        ),
        pw.SizedBox(height: 14),
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey100,
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: ribbonImage == null
              ? pw.Text(
                  'Превью ленты не снято — менеджер соберёт макет по параметрам ниже',
                  style: const pw.TextStyle(
                      fontSize: 9, color: PdfColors.grey700),
                )
              : pw.Image(ribbonImage, fit: pw.BoxFit.contain, height: 74),
        ),
        pw.SizedBox(height: 6),
        pw.Text('Размер ленты 900 × 100 мм · область печати 880 × 95 мм',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
        pw.SizedBox(height: 14),
        pw.Text('Параметры дизайна',
            style: pw.TextStyle(
                fontSize: 13, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          columnWidths: const {
            0: pw.FlexColumnWidth(1),
            1: pw.FlexColumnWidth(1.6),
          },
          children: [
            for (var i = 0; i < rows.length; i++)
              pw.TableRow(
                decoration: pw.BoxDecoration(
                  color: i.isEven ? PdfColors.white : PdfColors.grey50,
                ),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8, vertical: 5),
                    child: pw.Text(rows[i][0],
                        style: const pw.TextStyle(
                            fontSize: 10, color: PdfColors.grey800)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8, vertical: 5),
                    child: pw.Text(rows[i][1],
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  ),
                ],
              ),
          ],
        ),
        pw.SizedBox(height: 14),
        pw.Text(
          'Дизайн собран в приложении GO LENTA. Финальный макет и сроки '
          'менеджер согласует в WhatsApp: $phoneDisplay.',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
      ],
    ),
  );

  // Вторая страница — лента в реальном размере 900 × 100 мм.
  if (ribbonImage != null) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          900 * PdfPageFormat.mm,
          100 * PdfPageFormat.mm,
          marginAll: 0,
        ),
        build: (context) => pw.Image(ribbonImage, fit: pw.BoxFit.fill),
      ),
    );
  }

  return doc.save();
}

/// Папка для макетов: документы телефона, чтобы файл не пропадал.
Future<Directory> _outputDir() async {
  try {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/GOLENTA');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  } catch (_) {
    return getTemporaryDirectory();
  }
}

String _fileName() {
  final d = DateTime.now();
  String p(int n) => n.toString().padLeft(2, '0');
  return 'GO-LENTA-maket-${d.year}${p(d.month)}${p(d.day)}-'
      '${p(d.hour)}${p(d.minute)}.pdf';
}

/// Делает PDF и сохраняет его в документы телефона.
Future<File> buildDesignPdf(DesignPdfInfo info) async {
  final dir = await _outputDir();
  final file = File('${dir.path}/${_fileName()}');
  await file.writeAsBytes(await buildDesignPdfBytes(info));
  return file;
}

/// Делает PDF и открывает окно «Поделиться» — оттуда файл уходит в WhatsApp.
/// Возвращает имя файла или null, если окно не открылось.
Future<String?> shareDesignPdf(DesignPdfInfo info) async {
  try {
    final file = await buildDesignPdf(info);
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'GO LENTA — дизайн ленты',
        text: 'Дизайн ленты GO LENTA',
      ),
    );
    if (result.status == ShareResultStatus.unavailable) return null;
    return file.uri.pathSegments.last;
  } catch (_) {
    return null;
  }
}
