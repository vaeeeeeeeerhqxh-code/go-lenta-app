import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n.dart';

class ThemeLangButtons extends StatelessWidget {
  const ThemeLangButtons({super.key, this.color});

  /// Цвет иконок. По умолчанию — цвет текста темы.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final iconColor = color ?? Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(state.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
          color: iconColor,
          tooltip: L10n.t(context, state.isDark ? 'Светлая тема' : 'Тёмная тема'),
          onPressed: () => state.toggleDark(),
        ),
        PopupMenuButton<AppLanguage>(
          icon: Icon(Icons.language_rounded, color: iconColor),
          tooltip: L10n.t(context, 'Язык'),
          onSelected: (lang) => state.setLanguage(lang),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: AppLanguage.ru,
              child: Text(L10n.t(context, 'Русский')),
            ),
            PopupMenuItem(
              value: AppLanguage.kk,
              child: Text('Қазақша'),
            ),
          ],
        ),
      ],
    );
  }
}