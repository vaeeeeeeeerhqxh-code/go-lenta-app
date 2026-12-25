import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../l10n.dart';
import '../services/whatsapp.dart';
import '../theme.dart';
import '../widgets/order_sheet.dart';
import '../widgets/theme_lang_buttons.dart';

/// Раздел «Контакты»: как проходит заказ, условия, вопросы и связь.
class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.t(context, 'Контакты')),
        actions: const [ThemeLangButtons()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Text(
            L10n.t(context, 'Как проходит заказ'),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            L10n.t(context, '5 шагов — от выбора до получения'),
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          const _StepsList(),
          const SizedBox(height: 24),
          const _BonusesCard(),
          const SizedBox(height: 24),
          _Tile(
            icon: Icons.local_shipping_outlined,
            title: L10n.t(context, 'Доставка'),
            lines: const [
              'Бесплатно по всему Казахстану: 27 городов и 109 районов.',
              'Перед отправкой присылаем фото и видео готовых лент.',
            ],
          ),
          const SizedBox(height: 12),
          _Tile(
            icon: Icons.payments_outlined,
            title: L10n.t(context, 'Оплата'),
            lines: const [
              'Kaspi.kz (Kaspi Pay).',
              'Предоплата 2 000 ₸ бронирует заказ.',
              'Остаток — после фотоотчёта готовых лент.',
            ],
          ),
          const SizedBox(height: 12),
          _Tile(
            icon: Icons.schedule_outlined,
            title: L10n.t(context, 'Сроки'),
            lines: const [
              'Точный срок менеджер назовёт после согласования макета.',
              'Май — горячий сезон. Заказывайте заранее.',
              'Срочные заказы — по договорённости.',
            ],
          ),
          const SizedBox(height: 24),
          Text(
            L10n.t(context, 'Частые вопросы'),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < faq.length; i++) ...[
                  ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 2,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    iconColor: AppColors.navy,
                    collapsedIconColor: AppColors.muted,
                    shape: const Border(),
                    collapsedShape: const Border(),
                    title:                       Text(
                      L10n.t(context, faq[i].$1),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    children: [
                      Text(
                        L10n.t(context, faq[i].$2),
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  if (i != faq.length - 1)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.t(context, 'Контакты'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  L10n.t(context, 'Ответим в WhatsApp каждый день с 9:00 до 21:00.'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                _ContactRow(
                  icon: Icons.chat_bubble_outline_rounded,
                  text: '${L10n.t(context, 'WhatsApp')} ${L10n.t(context, phoneDisplay)}',
                ),
                _ContactRow(icon: Icons.place_outlined, text: L10n.t(context, address)),
                _ContactRow(icon: Icons.schedule_outlined, text: L10n.t(context, workingHours)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.navyDeep,
                        ),
                        onPressed: () => showOrderSheet(
                          context,
                          orderTitle: 'Вопрос по заказу',
                        ),
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: Text(L10n.t(context, 'Написать')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ),
                        onPressed: callManager,
                        icon: const Icon(Icons.call_outlined, size: 18),
                        label: Text(L10n.t(context, 'Позвонить')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Tile(
            icon: Icons.verified_outlined,
            title: L10n.t(context, 'О GO LENTA'),
            lines: const [
              'Зарегистрированный товарный знак в Казахстане '
                  '(свидетельство № 115158).',
              '6 лет опыта, 772 520+ лент, 925+ школ, 27 городов.',
              'Бесплатный макет до печати и фотоотчёт после.',
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              L10n.t(context, 'GO LENTA · выпускные ленты по всему Казахстану\n'
                  '© 2026 · Товарный знак № 115158'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.muted.withValues(alpha: 0.9),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepsList extends StatelessWidget {
  const _StepsList();

  @override
  Widget build(BuildContext context) {
    final entries = steps.entries.toList();
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        L10n.t(context, entries[i].key),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        L10n.t(context, entries[i].value),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BonusesCard extends StatelessWidget {
  const _BonusesCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            L10n.t(context, 'К любому заказу'),
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...commonBonuses.map(
            (bonus) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.goldLight,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      L10n.t(context, bonus),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text(
            'Комбо для учителя — бесплатно от 15 лент',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.lines,
  });

  final IconData icon;
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.gold, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                ...lines.map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child:                 Text(
                      L10n.t(context, line),
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.goldLight, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
