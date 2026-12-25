import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/designer.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/order_sheet.dart';
import '../widgets/ribbon_preview.dart';
import '../widgets/theme_lang_buttons.dart';

/// Конструктор ленты — как раздел «Создайте дизайн ленты сами» на сайте.
class DesignerScreen extends StatefulWidget {
  const DesignerScreen({super.key});

  @override
  State<DesignerScreen> createState() => _DesignerScreenState();
}

class _DesignerScreenState extends State<DesignerScreen> {
  final _main = TextEditingController(text: 'Jas tulek 2027');
  final _name = TextEditingController(text: 'Armankyzy Alua');
  final _school = TextEditingController();
  final _klass = TextEditingController(text: '11 «А»');
  final _klass2 = TextEditingController(text: 'КЛАСС');
  final _previewScroll = ScrollController();
  final _previewKey = GlobalKey();
  final _ribbonKey = GlobalKey();

  RibbonDesign _design = const RibbonDesign();
  int _preset = 0;
  bool _textTouched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerPreview());
  }

  @override
  void dispose() {
    _main.dispose();
    _name.dispose();
    _school.dispose();
    _klass.dispose();
    _klass2.dispose();
    _previewScroll.dispose();
    super.dispose();
  }

  void _centerPreview() {
    if (!_previewScroll.hasClients) return;
    final position = _previewScroll.position;
    if (position.maxScrollExtent <= 0) return;
    _previewScroll.jumpTo(position.maxScrollExtent * 0.52);
  }

  void _pickPreset(int index) {
    final preset = designPresets[index];
    setState(() {
      _preset = index;
      _design = _design.copyWith(
        ornLeft: preset.left,
        ornRight: preset.right,
        fontIndex: preset.fontIndex,
        fillIndex: preset.fillIndex,
        inkIndex: preset.inkIndex,
        border: preset.border,
        flourish: preset.flourish,
      );
      if (!_textTouched) {
        _main.text = preset.text;
        _design = _design.copyWith(mainText: preset.text);
      }
    });
  }

  /// Миниатюра показывает весь дизайн целиком: цвет, узоры, кайму и надписи.
  RibbonDesign _presetDesign(DesignPreset preset) => _design.copyWith(
        ornLeft: preset.left,
        ornRight: preset.right,
        fontIndex: preset.fontIndex,
        fillIndex: preset.fillIndex,
        inkIndex: preset.inkIndex,
        border: preset.border,
        flourish: preset.flourish,
        mainText: _textTouched ? _design.mainText : preset.text,
      );

  /// Снимает превью ленты в картинку для PDF.
  /// Сначала пробует превью на экране, потом рисует ленту отдельно.
  Future<Uint8List?> _captureRibbon() async {
    final direct = await _captureBoundary(_ribbonKey);
    if (direct != null) return direct;
    return _captureOffscreen();
  }

  Future<Uint8List?> _captureBoundary(GlobalKey key) async {
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    try {
      final image = await boundary.toImage(pixelRatio: 5);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  /// Рисует ленту поверх экрана невидимой и снимает картинку.
  /// Так работает, даже если превью в списке прокручено и не рисуется.
  Future<Uint8List?> _captureOffscreen() async {
    final key = GlobalKey();
    OverlayEntry? entry;
    try {
      entry = OverlayEntry(
        builder: (_) => Positioned(
          left: 0,
          top: 0,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.01,
              child: SizedBox(
                width: 420,
                child: RepaintBoundary(
                  key: key,
                  child: RibbonPreview(design: _design, width: 420),
                ),
              ),
            ),
          ),
        ),
      );
      Overlay.of(context, rootOverlay: true).insert(entry);
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await WidgetsBinding.instance.endOfFrame;
      return await _captureBoundary(key);
    } catch (_) {
      return null;
    } finally {
      entry?.remove();
    }
  }

  Future<void> _openOrder() async {
    final ribbon = await _captureRibbon();
    if (!mounted) return;
    showOrderSheet(
      context,
      orderTitle: 'Именная лента — свой дизайн',
      price: 990,
      initialQty: 15,
      design: _design.summary,
      pdfDesign: _design,
      pdfRibbon: ribbon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final leftOrnament = ornamentByKey(_design.ornLeft);

    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.t(context, 'Свой дизайн')),
        actions: const [ThemeLangButtons()],
      ),
      body: Column(
        children: [
          _previewCard(),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                Text(
                  L10n.t(context, 'Создайте дизайн ленты сами'),
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            L10n.t(context, 'Выберите готовый дизайн, измените надписи — лента меняется сразу. '
                'Понравилось — оставьте заявку.'),
            style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.35),
          ),
          const SizedBox(height: 14),
          _Section(
            number: 1,
            title: L10n.t(context, 'Выберите дизайн'),
            trailing: _pill(L10n.t(context, 'ТОП 5')),
            child: Column(
              children: [
                for (var index = 0; index < designPresets.length; index++)
                  _presetRow(index),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            number: 2,
            title: L10n.t(context, 'Надписи'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(L10n.t(context, 'Главная надпись по центру'),
                    style: TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final text in mainTextPresets)
                      _Chip(
                        label: text,
                        selected: _main.text == text,
                        onTap: () {
                          _textTouched = true;
                          _main.text = text;
                          _set(() => _design = _design.copyWith(mainText: text));
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _field(
                  controller: _main,
                  label: L10n.t(context, 'Главная надпись'),
                  onChanged: (value) {
                    _textTouched = true;
                    _set(() => _design = _design.copyWith(mainText: value));
                  },
                ),
                const SizedBox(height: 10),
                _field(
                  controller: _name,
                  label: L10n.t(context, 'Верхняя строка — имя выпускника'),
                  onChanged: (value) =>
                      _set(() => _design = _design.copyWith(name: value)),
                ),
                const SizedBox(height: 10),
                _field(
                  controller: _school,
                  label: L10n.t(context, 'Нижняя строка — школа'),
                  onChanged: (value) =>
                      _set(() => _design = _design.copyWith(school: value)),
                ),
                const SizedBox(height: 10),
                _field(
                  controller: _klass,
                  label: L10n.t(context, 'Класс — пишется в узоре слева'),
                  onChanged: (value) =>
                      _set(() => _design = _design.copyWith(klass: value)),
                ),
                if (leftOrnament.hasNameSlot) ...[
                  const SizedBox(height: 10),
                  _field(
                    controller: _klass2,
                    label: L10n.t(context, 'Надпись на ленточке узора'),
                    onChanged: (value) =>
                        _set(() => _design = _design.copyWith(klass2: value)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            number: 3,
            title: L10n.t(context, 'Шрифт главной надписи'),
            child: Column(
              children: [
                for (var i = 0; i < ribbonFonts.length; i++)
                  _fontRow(i, ribbonFonts[i]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            number: 4,
            title: L10n.t(context, 'Цвет надписи'),
            child: Row(
              children: [
                for (var i = 0; i < inkColors.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: _inkTile(i)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            number: 5,
            title: L10n.t(context, 'Цвет ленты'),
            trailing: Text(
              _design.fill.label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < ribbonColors.length; i++) _swatch(i),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            number: 6,
            title: L10n.t(context, 'Узоры по краям'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Hint(L10n.t(context, 'Слева (вместе с классом)')),
                const SizedBox(height: 8),
                _ornamentRow(leftOrnaments, _design.ornLeft, true),
                const SizedBox(height: 14),
                _Hint(L10n.t(context, 'Справа')),
                const SizedBox(height: 8),
                _ornamentRow(rightOrnaments, _design.ornRight, false),
                const SizedBox(height: 14),
                _Hint(L10n.t(context, 'Узор с внешней стороны боковых узоров')),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final f in flourishes)
                      _Chip(
                        label: f.label,
                        selected: _design.flourish == f.key,
                        onTap: () => _set(
                            () => _design = _design.copyWith(flourish: f.key)),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                _Hint(L10n.t(context, 'Кайма сверху и снизу')),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final b in borderStyles)
                      _Chip(
                        label: b.label,
                        selected: _design.border == b.key,
                        onTap: () => _set(
                            () => _design = _design.copyWith(border: b.key)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            number: 7,
            title: L10n.t(context, 'Оставить заявку'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.t(context, 'Ваш дизайн придёт менеджеру в таком виде. Цену и сроки '
                      'сообщим в WhatsApp.'),
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 6),
                Text(
                  _design.summary,
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _openOrder,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: Text(L10n.t(context, 'Отправить заявку')),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    L10n.t(context, 'Макет бесплатно. 990 ₸ за выпускника.'),
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
      ],
    ),
    );
  }

  void _set(VoidCallback change) => setState(change);

  Widget _previewCard() {
    return Container(
      key: _previewKey,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.navyDeep,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                L10n.t(context, 'ПРЕВЬЮ ЛЕНТЫ'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _design.fill.label,
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 66,
            child: LayoutBuilder(
              builder: (context, constraints) {
                const width = 544.0;
                return SingleChildScrollView(
                  controller: _previewScroll,
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.45),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: RepaintBoundary(
                        key: _ribbonKey,
                        child: RibbonPreview(design: _design, width: width),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            L10n.t(context, 'Размер ленты 900 × 100 мм · листайте в сторону'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _presetRow(int index) {
    final preset = designPresets[index];
    final selected = index == _preset;
    return GestureDetector(
      onTap: () => _pickPreset(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.navy : Theme.of(context).dividerColor,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.navy : Theme.of(context).colorScheme.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.navy : Theme.of(context).dividerColor,
                ),
              ),
              child: Text(
                '${preset.number}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : AppColors.muted,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RibbonPreview(design: _presetDesign(preset)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fontRow(int index, RibbonFont font) {
    final selected = _design.fontIndex == index;
    return GestureDetector(
      onTap: () => _set(() => _design = _design.copyWith(fontIndex: index)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy.withValues(alpha: 0.06) : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.navy : Theme.of(context).dividerColor,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Jas tulek',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: font.family,
                  fontSize: 22,
                  height: 1.2,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              font.name,
              style: TextStyle(
                fontSize: 10.5,
                color: selected ? AppColors.navy : AppColors.muted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inkTile(int index) {
    final item = inkColors[index];
    final selected = _design.inkIndex == index;
    return GestureDetector(
      onTap: () => _set(() => _design = _design.copyWith(inkIndex: index)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.navy : Theme.of(context).dividerColor,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 6,
              width: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  colors: [
                    Color.lerp(item.color, Colors.white, 0.4)!,
                    item.color,
                    Color.lerp(item.color, Colors.black, 0.2)!,
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.navy : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _swatch(int index) {
    final item = ribbonColors[index];
    final selected = _design.fillIndex == index;
    final numberColor =
        item.color.computeLuminance() > 0.55 ? AppColors.navy : Colors.white;
    return GestureDetector(
      onTap: () => _set(() => _design = _design.copyWith(fillIndex: index)),
      child: SizedBox(
        width: 44,
        height: 44,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: item.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.gold : Theme.of(context).dividerColor,
              width: selected ? 3 : 1,
            ),
          ),
          child: Text(
            '${item.number}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: numberColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _ornamentRow(List<Ornament> items, String selectedKey, bool isLeft) {
    return SizedBox(
      height: 78,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final selected = item.key == selectedKey;
          return GestureDetector(
            onTap: () => _set(() => isLeft
                ? _design = _design.copyWith(ornLeft: item.key)
                : _design = _design.copyWith(ornRight: item.key)),
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 50,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.navy.withValues(alpha: 0.06)
                        : Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? AppColors.navy : Theme.of(context).dividerColor,
                      width: selected ? 1.8 : 1,
                    ),
                  ),
                  child: Center(
                    child: item.isEmpty
                        ? Icon(Icons.block,
                            size: 20, color: AppColors.muted.withValues(alpha: 0.6))
                        : SvgPicture.asset(
                            'assets/orn/orn-${item.key}.svg',
                            width: 40,
                            height: 38,
                            colorFilter: ColorFilter.mode(
                              selected ? AppColors.navy : AppColors.muted,
                              BlendMode.srcIn,
                            ),
                            fit: BoxFit.contain,
                          ),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 66,
                  height: 24,
                  child: Text(
                    item.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 8.5,
                      height: 1.15,
                      color: selected ? AppColors.navy : AppColors.muted,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          onChanged: onChanged,
          style: const TextStyle(fontSize: 14),
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: AppColors.gold,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.number,
    required this.title,
    required this.child,
    this.trailing,
  });

  final int number;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.navy,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 12, color: AppColors.muted),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? AppColors.navy : Theme.of(context).dividerColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
