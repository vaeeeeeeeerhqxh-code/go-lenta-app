import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config.dart';
import '../data/catalog.dart';
import '../l10n.dart';
import '../services/design_pdf.dart';
import '../services/whatsapp.dart';
import '../theme.dart';
import 'ribbon_preview.dart';

/// Форма заявки. После отправки открывает WhatsApp с готовым текстом
/// или окно «Поделиться» с PDF-макетом ленты.
Future<void> showOrderSheet(
  BuildContext context, {
  required String orderTitle,
  int? price,
  int initialQty = 15,
  String? design,
  RibbonDesign? pdfDesign,
  Uint8List? pdfRibbon,
  bool productOrder = false,
  String? category,
  int? oldPrice,
  List<String> includes = const [],
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => OrderSheet(
      orderTitle: orderTitle,
      price: price,
      initialQty: initialQty,
      design: design,
      pdfDesign: pdfDesign,
      pdfRibbon: pdfRibbon,
      productOrder: productOrder,
      category: category,
      oldPrice: oldPrice,
      includes: includes,
    ),
  );
}

class OrderSheet extends StatefulWidget {
  const OrderSheet({
    super.key,
    required this.orderTitle,
    this.price,
    required this.initialQty,
    this.design,
    this.pdfDesign,
    this.pdfRibbon,
    this.productOrder = false,
    this.category,
    this.oldPrice,
    this.includes = const [],
  });

  final String orderTitle;
  final int? price;
  final int initialQty;
  final String? design;
  final RibbonDesign? pdfDesign;
  final Uint8List? pdfRibbon;

  /// Заказ товара как на сайте: без анкеты, только количество.
  final bool productOrder;
  final String? category;
  final int? oldPrice;
  final List<String> includes;

  @override
  State<OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends State<OrderSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();
  final _comment = TextEditingController();
  late int _qty = widget.initialQty;
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _phone.dispose();
    _comment.dispose();
    super.dispose();
  }

  bool get _canSendPdf =>
      widget.pdfDesign != null && widget.pdfRibbon != null;

  DesignPdfInfo _pdfInfo() => DesignPdfInfo(
        design: widget.pdfDesign!,
        ribbon: widget.pdfRibbon,
        customerName: _name.text.trim(),
        city: _city.text.trim(),
        phone: _phone.text.trim(),
        comment: _comment.text.trim(),
        quantity: _qty,
        price: widget.price ?? 0,
      );

  /// Сохраняет PDF с макетом в документы телефона.
  Future<void> _savePdf() async {
    final messenger = ScaffoldMessenger.of(context);
    if (widget.pdfDesign == null) return;
    try {
      final file = await buildDesignPdf(_pdfInfo());
      final name = file.uri.pathSegments.last;
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text('${L10n.t(context, 'Макет сохранён:')} $name'),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(L10n.t(context, 'Не удалось сохранить макет.'))),
      );
    }
  }

  Future<void> _submit() async {
    if (!widget.productOrder && !_formKey.currentState!.validate()) return;
    setState(() => _sending = true);

    final message = widget.productOrder
        ? productOrderMessage(
            category: widget.category,
            title: widget.orderTitle,
            price: widget.price,
            oldPrice: widget.oldPrice,
            includes: widget.includes,
            quantity: _qty,
          )
        : orderMessage(
            product: widget.orderTitle,
            price: widget.price,
            quantity: _qty,
            name: _name.text.trim(),
            city: _city.text.trim(),
            phone: _phone.text.trim(),
            comment: _comment.text,
            design: widget.design,
          );

    final ok = await openWhatsApp(message);
    if (!mounted) return;
    setState(() => _sending = false);

    final messenger = ScaffoldMessenger.of(context);
    if (ok) {
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text(L10n.t(context, 'Заявка открыта в WhatsApp'))),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text('${L10n.t(context, 'Не открылся WhatsApp. Напишите на')} $phoneDisplay'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final total = widget.price == null ? null : widget.price! * _qty;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          L10n.t(context, 'Заявка на заказ'),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.orderTitle,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 14,
                          ),
                        ),
                        if (widget.design != null && widget.design!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              widget.design!,
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ),
                        if (AppConfig.buildStamp.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${L10n.t(context, 'Сборка')} ${AppConfig.buildStamp}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 20),
                    visualDensity: VisualDensity.compact,
                    color: AppColors.muted,
                  ),
                ],
              ),
              const SizedBox(height: 18),
                                  _SheetLabel(L10n.t(context, 'Заказ')),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                L10n.t(context, 'Количество выпускников'),
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.price == null
                                    ? L10n.t(context, 'Цену уточнит менеджер')
                                    : '${tenge(widget.price!)} ${L10n.t(context, 'за выпускника')}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _QtyStepper(
                          value: _qty,
                          onChanged: (value) => setState(() => _qty = value),
                        ),
                      ],
                    ),
                    if (total != null) ...[
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            L10n.t(context, 'Итого'),
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.muted,
                            ),
                          ),
                          Text(
                            tenge(total),
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (!widget.productOrder) ...[
                const SizedBox(height: 20),
                                    _SheetLabel(L10n.t(context, 'Контакты')),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 80,
                decoration: InputDecoration(
                  labelText: L10n.t(context, 'Ваше имя'),
                  hintText: L10n.t(context, 'Как к вам обращаться'),
                  prefixIcon: Icon(Icons.person_outline, size: 20),
                  counterText: '',
                ),
                validator: (value) =>
                    (value == null || value.trim().length < 2)
                        ? L10n.t(context, 'Укажите имя')
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _city,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 60,
                decoration: InputDecoration(
                  labelText: L10n.t(context, 'Ваш город'),
                  hintText: L10n.t(context, 'Например, Алматы'),
                  prefixIcon: Icon(Icons.location_city_outlined, size: 20),
                  counterText: '',
                ),
                validator: (value) =>
                    (value == null || value.trim().length < 2)
                        ? L10n.t(context, 'Укажите город')
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                inputFormatters: [PhoneInputFormatter()],
                decoration: InputDecoration(
                  labelText: L10n.t(context, 'Номер WhatsApp'),
                  hintText: '+7 700 123 45 67',
                  helperText: L10n.t(context, 'Начните вводить цифры — +7 добавится сам'),
                  helperMaxLines: 2,
                  prefixIcon: Icon(Icons.chat_outlined, size: 20),
                ),
                validator: (value) =>
                    (value ?? '').replaceAll(RegExp(r'\D'), '').length == 11
                        ? null
                        : L10n.t(context, 'Введите 10 цифр после +7'),
              ),
              const SizedBox(height: 4),
              TextFormField(
                controller: _comment,
                maxLines: 2,
                maxLength: 300,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: L10n.t(context, 'Комментарий'),
                  hintText: L10n.t(context, 'Школа, класс, пожелания'),
                  counterText: '',
                ),
              ),
              ],
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _sending ? null : _submit,
                icon: _sending
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.chat_bubble_outline, size: 18),
                label: Text(
                  _sending ? L10n.t(context, 'Открываем WhatsApp…') : L10n.t(context, 'Отправить в WhatsApp'),
                ),
              ),
              const SizedBox(height: 8),
                              Text(
                L10n.t(context, 'Сразу откроется чат с менеджером и готовый текст заявки. '
                    'Останется нажать «Отправить» в WhatsApp.'),
                style: TextStyle(fontSize: 11, color: AppColors.muted),
              ),
              if (_canSendPdf) ...[
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: _savePdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: Text(L10n.t(context, 'Скачать макет PDF')),
                ),
              ],
              const SizedBox(height: 12),
                              Text(
                L10n.t(context, 'Отправляя заявку, вы соглашаетесь на обработку '
                    'персональных данных.'),
                style: TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Заголовок раздела формы с линией до края.
class _SheetLabel extends StatelessWidget {
  const _SheetLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            text.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(child: Divider(height: 1)),
        ],
      ),
    );
  }
}

/// Маска номера: +7 700 123 45 67. Семь впереди ставится сама,
/// лишние цифры не влезают.
class PhoneInputFormatter extends TextInputFormatter {
  static const int _maxDigits = 11;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue();
    if (digits.startsWith('8')) digits = '7${digits.substring(1)}';
    if (!digits.startsWith('7')) digits = '7$digits';
    if (digits.length > _maxDigits) digits = digits.substring(0, _maxDigits);

    final buffer = StringBuffer('+7');
    final rest = digits.substring(1);
    const cuts = [3, 6, 8, 10];
    var start = 0;
    for (final cut in cuts) {
      if (rest.length <= start) break;
      final end = rest.length < cut ? rest.length : cut;
      buffer.write(' ${rest.substring(start, end)}');
      start = end;
    }

    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove, size: 18),
            visualDensity: VisualDensity.compact,
          ),
          SizedBox(
            width: 34,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            onPressed: () => onChanged(value + 1),
            icon: const Icon(Icons.add, size: 18),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
