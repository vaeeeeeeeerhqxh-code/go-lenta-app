import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/designer.dart';

/// Что нарисовано на ленте. Размеры в миллиметрах, как на сайте: 900 × 100.
class RibbonDesign {
  const RibbonDesign({
    this.mainText = 'Jas tulek 2027',
    this.name = 'Armankyzy Alua',
    this.school = '',
    this.klass = '11 «А»',
    this.klass2 = 'КЛАСС',
    this.fillIndex = 9,
    this.fontIndex = 0,
    this.inkIndex = 1,
    this.ornLeft = 'e7',
    this.ornRight = 'r_feather',
    this.flourish = '',
    this.border = 'lines',
  });

  final String mainText;
  final String name;
  final String school;
  final String klass;
  final String klass2;
  final int fillIndex;
  final int fontIndex;
  final int inkIndex;
  final String ornLeft;
  final String ornRight;
  final String flourish;
  final String border;

  RibbonColor get fill => ribbonColors[fillIndex];
  RibbonFont get font => ribbonFonts[fontIndex];
  InkColor get ink => inkColors[inkIndex];

  RibbonDesign copyWith({
    String? mainText,
    String? name,
    String? school,
    String? klass,
    String? klass2,
    int? fillIndex,
    int? fontIndex,
    int? inkIndex,
    String? ornLeft,
    String? ornRight,
    String? flourish,
    String? border,
  }) {
    return RibbonDesign(
      mainText: mainText ?? this.mainText,
      name: name ?? this.name,
      school: school ?? this.school,
      klass: klass ?? this.klass,
      klass2: klass2 ?? this.klass2,
      fillIndex: fillIndex ?? this.fillIndex,
      fontIndex: fontIndex ?? this.fontIndex,
      inkIndex: inkIndex ?? this.inkIndex,
      ornLeft: ornLeft ?? this.ornLeft,
      ornRight: ornRight ?? this.ornRight,
      flourish: flourish ?? this.flourish,
      border: border ?? this.border,
    );
  }

  /// Полное описание дизайна для заявки в WhatsApp.
  String get summary {
    final flourishLabel = flourish.isEmpty
        ? 'без узора'
        : flourishes.firstWhere((f) => f.key == flourish).label;
    final borderLabel =
        borderStyles.firstWhere((b) => b.key == border).label;
    return [
      'Цвет ленты: ${fill.label}',
      'Шрифт: ${font.name}',
      'Цвет надписи: ${ink.name}',
      'Узор слева: ${ornamentByKey(ornLeft).label}',
      'Узор справа: ${ornamentByKey(ornRight).label}',
      'Внешний узор: $flourishLabel',
      'Кайма: $borderLabel',
      'Главная надпись: «$mainText»',
      if (name.trim().isNotEmpty) 'Имя на ленте: «$name»',
      if (school.trim().isNotEmpty) 'Школа на ленте: «$school»',
      if (klass.trim().isNotEmpty) 'Класс в узоре: $klass',
      if (klass2.trim().isNotEmpty) 'Надпись на ленточке: $klass2',
    ].join('\n');
  }

  /// Значения для полей формы на сайте go-lenta.kz.
  Map<String, String> get fields => {
        'd_preset': '',
        'd_fill': fill.color.toARGB32().toRadixString(16).padLeft(8, '0'),
        'd_tcolor': ink.key,
        'd_font': 'f${fontIndex + 1}',
        'd_orn_l': ornLeft,
        'd_orn_r': ornRight,
        'd_flourish': flourish,
        'd_border': border,
        'd_text': mainText,
        'd_name': name,
        'd_bottom': school,
        'd_klass': klass,
        'd_klass2': klass2,
      };
}

class _Layout {
  const _Layout(this.top, this.bottom, this.nameY, this.bottomY);
  final double top;
  final double bottom;
  final double nameY;
  final double bottomY;
}

const _lineLayout = _Layout(10.5, 89.5, 20, 86.5);
const _ornLayout = _Layout(19, 81, 19, 91);
const _freeLayout = _Layout(5, 95, 19, 92);

/// Лента 900 × 100 мм, нарисованная как в конструкторе на сайте.
class RibbonPreview extends StatelessWidget {
  const RibbonPreview({super.key, required this.design, this.width});

  final RibbonDesign design;
  final double? width;

  static const _leftCenter = 175.0;
  static const _leftMax = 180.0;
  static const _rightCenter = 760.0;
  static const _rightMax = 150.0;
  static const _textCenter = 470.0;
  static const _textMax = 380.0;

  _Layout get _layout => switch (design.border) {
        'lines' => _lineLayout,
        'orn' => _ornLayout,
        _ => _freeLayout,
      };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = width ?? constraints.maxWidth;
        final s = w / 900;
        final layout = _layout;
        final fill = design.fill.color;
        final ink = design.ink.color;

        final children = <Widget>[
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(fill, Colors.white, 0.10)!,
                    fill,
                    Color.lerp(fill, Colors.black, 0.10)!,
                  ],
                  stops: const [0, 0.45, 1],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.center,
                    colors: [
                      Colors.white.withValues(alpha: 0.22),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ];

        children.addAll(_border(ink, s));
        children.addAll(_ornament(
          key: design.ornLeft,
          center: _leftCenter,
          maxWidth: _leftMax,
          layout: layout,
          ink: ink,
          fill: fill,
          s: s,
          klass: design.klass,
          klass2: design.klass2,
        ));
        children.addAll(_ornament(
          key: design.ornRight,
          center: _rightCenter,
          maxWidth: _rightMax,
          layout: layout,
          ink: ink,
          fill: fill,
          s: s,
          klass: '',
          klass2: '',
        ));
        children.addAll(_flourish(ink, layout, s));
        children.addAll(_texts(layout, ink, s));

        return SizedBox(
          width: w,
          height: 100 * s,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2 * s.clamp(0.4, 2)),
            child: Stack(clipBehavior: Clip.hardEdge, children: children),
          ),
        );
      },
    );
  }

  List<Widget> _border(Color ink, double s) {
    if (design.border == 'lines') {
      const rows = [
        [4.0, 2.3],
        [7.7, 1.3],
        [91.0, 1.3],
        [93.7, 2.3],
      ];
      return [
        for (final row in rows)
          Positioned(
            left: 10 * s,
            top: row[0] * s,
            width: 880 * s,
            height: row[1] * s,
            child: ColoredBox(color: ink),
          ),
      ];
    }
    if (design.border == 'orn') {
      const w = 295.7;
      const h = 15.87;
      final xs = [12.0, 888 - w];
      return [
        for (final y in [2.6, 100 - 2.6 - h])
          for (final x in xs)
            Positioned(
              left: x * s,
              top: y * s,
              width: w * s,
              height: h * s,
              child: SvgPicture.asset(
                'assets/orn/orn-border_orn.svg',
                colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
                fit: BoxFit.fill,
              ),
            ),
      ];
    }
    return const [];
  }

  List<Widget> _ornament({
    required String key,
    required double center,
    required double maxWidth,
    required _Layout layout,
    required Color ink,
    required Color fill,
    required double s,
    required String klass,
    required String klass2,
  }) {
    if (key.isEmpty) return const [];
    final o = ornamentByKey(key);
    final boxH = layout.bottom - layout.top;
    final scale = math.min(maxWidth / o.width, boxH / o.height);
    final w = o.width * scale;
    final h = o.height * scale;
    final mid = (layout.top + layout.bottom) / 2;
    final x0 = center - w / 2;
    final y0 = mid - h / 2;

    final out = <Widget>[
      Positioned(
        left: x0 * s,
        top: y0 * s,
        width: w * s,
        height: h * s,
        child: SvgPicture.asset(
          'assets/orn/orn-$key.svg',
          colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
          fit: BoxFit.fill,
        ),
      ),
    ];

    for (final slot in o.slots) {
      final text = slot.names ? klass2 : klass;
      if (text.trim().isEmpty) continue;
      var size = slot.size * scale;
      final painter = _painter(
        text,
        size,
        ink,
        bold: slot.bold,
        italic: true,
      );
      final maxW = slot.maxWidth * scale;
      if (painter.width > maxW && painter.width > 0) {
        size = size * maxW / painter.width;
      }
      out.add(
        Positioned(
          left: (x0 + slot.x * scale) * s,
          top: (y0 + slot.y * scale) * s,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -0.72),
            child: Transform.rotate(
              angle: slot.rotated ? -math.pi / 2 : 0,
              child: _inkText(
                text,
                ink,
                TextStyle(
                  fontSize: size * s,
                  fontFamily: 'serif',
                  fontWeight: slot.bold ? FontWeight.w700 : FontWeight.w600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return out;
  }

  List<Widget> _flourish(Color ink, _Layout layout, double s) {
    if (design.flourish.isEmpty) return const [];
    final f = flourishes.firstWhere((f) => f.key == design.flourish);
    final flH = design.flourish == 'big' ? 24.0 : 11.0;
    final flW = f.width * flH / f.height;
    final mid = (layout.top + layout.bottom) / 2;
    final y = (mid - flH / 2) * s;
    final h = flH * s;
    return [
      Positioned(
        left: 11 * s,
        top: y,
        width: flW * s,
        height: h,
        child: SvgPicture.asset('assets/orn/orn-fl_${f.key}_l.svg',
            colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
            fit: BoxFit.fill),
      ),
      Positioned(
        left: (900 - 11 - flW) * s,
        top: y,
        width: flW * s,
        height: h,
        child: SvgPicture.asset('assets/orn/orn-fl_${f.key}_r.svg',
            colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
            fit: BoxFit.fill),
      ),
    ];
  }

  TextPainter _painter(String text, double size, Color ink,
      {bool bold = false, bool italic = false, String? family}) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: ink,
          fontFamily: family,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          height: 1.1,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return painter;
  }

  Widget _inkText(String text, Color ink, TextStyle style) {
    final child = Text(text, textAlign: TextAlign.center, style: style);
    if (design.inkIndex == 0) return child;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (rect) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(ink, Colors.white, 0.45)!,
          ink,
          Color.lerp(ink, Colors.white, 0.30)!,
          Color.lerp(ink, Colors.black, 0.15)!,
        ],
        stops: const [0, 0.35, 0.7, 1],
      ).createShader(rect),
      child: child,
    );
  }

  Widget _fit({
    required String text,
    required double center,
    required double baseline,
    required double size,
    required double maxWidth,
    required Color ink,
    required double s,
    TextStyle style = const TextStyle(),
  }) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    final base = style.copyWith(fontSize: size, color: ink);
    var painter = TextPainter(
      text: TextSpan(text: text, style: base),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    var finalStyle = base;
    if (painter.width > maxWidth && painter.width > 0) {
      finalStyle = base.copyWith(fontSize: size * maxWidth / painter.width);
      painter = TextPainter(
        text: TextSpan(text: text, style: finalStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
    }
    final ascent = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    final scaled = finalStyle.copyWith(fontSize: finalStyle.fontSize! * s);
    return Positioned(
      left: (center - maxWidth / 2) * s,
      top: (baseline - ascent) * s,
      width: maxWidth * s,
      child: _inkText(text, ink, scaled),
    );
  }

  List<Widget> _texts(_Layout layout, Color ink, double s) {
    final hasName = design.name.trim().isNotEmpty;
    final hasSchool = design.school.trim().isNotEmpty;
    final len = math.max(1, design.mainText.length);
    var size = len <= 12
        ? 44.0
        : len <= 16
            ? 38.0
            : len <= 20
                ? 32.0
                : len <= 26
                    ? 26.0
                    : 21.0;
    size = size.clamp(14.0, 44.0);
    final yMain = 50 +
        size * 0.32 +
        (hasName && !hasSchool ? 6 : (!hasName && hasSchool ? -6 : 0));

    return [
      _fit(
        text: design.mainText,
        center: _textCenter,
        baseline: yMain,
        size: size,
        maxWidth: _textMax,
        ink: ink,
        s: s,
        style: TextStyle(fontFamily: design.font.family, height: 1.0),
      ),
      _fit(
        text: design.name,
        center: _textCenter,
        baseline: layout.nameY,
        size: 14,
        maxWidth: _textMax,
        ink: ink,
        s: s,
        style: const TextStyle(
          fontFamily: 'serif',
          fontWeight: FontWeight.w700,
          fontStyle: FontStyle.italic,
        ),
      ),
      _fit(
        text: design.school,
        center: _textCenter,
        baseline: layout.bottomY,
        size: 12.5,
        maxWidth: _textMax,
        ink: ink,
        s: s,
        style: const TextStyle(
          fontFamily: 'serif',
          fontWeight: FontWeight.w700,
          fontStyle: FontStyle.italic,
        ),
      ),
    ];
  }
}
