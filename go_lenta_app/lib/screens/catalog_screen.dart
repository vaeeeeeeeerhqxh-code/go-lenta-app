import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/product_card.dart';
import '../widgets/theme_lang_buttons.dart';
import 'product_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key, required this.onOpenDesigner});

  final VoidCallback onOpenDesigner;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        body: Column(
          children: [
                        const _HeroStrip(),
            const _StatsRow(),
            TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.goldLight
                  : AppColors.navy,
              unselectedLabelColor: AppColors.muted,
              indicatorColor: AppColors.gold,
              indicatorWeight: 3,
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              tabs: [for (final category in categories) Tab(text: L10n.t(context, category))],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  for (final category in categories)
                    _CategoryTab(
                      category: category,
                      onOpenDesigner: onOpenDesigner,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStrip extends StatelessWidget {
  const _HeroStrip();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      child: SizedBox(
        height: 220,
        child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/img/hero-golenta.webp',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: AppColors.navyDeep),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.navyDeep.withValues(alpha: 0.55),
                  AppColors.navyDeep.withValues(alpha: 0.88),
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'GL',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'GO LENTA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                      const ThemeLangButtons(color: Colors.white),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          L10n.t(context, 'Скидки до 51%'),
                          style: TextStyle(
                            color: AppColors.goldLight,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    L10n.t(context, 'ИМЕННЫЕ\nВЫПУСКНЫЕ ЛЕНТЫ'),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    L10n.t(context, 'от 890 ₸ / за выпускника'),
                    style: TextStyle(
                      color: AppColors.goldLight,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: stats.entries
            .map(
              (entry) => Expanded(
                child: Column(
                  children: [
                    Text(
                      L10n.t(context, entry.key),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.goldLight
                            : AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      L10n.t(context, entry.value),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({required this.category, required this.onOpenDesigner});

  final String category;
  final VoidCallback onOpenDesigner;

  @override
  Widget build(BuildContext context) {
    final items = productsOf(category);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
            child: Text(
              L10n.t(context, categoryHints[category] ?? ''),
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.58,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final product = items[index];
              return ProductCard(
                product: product,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProductScreen(product: product),
                  ),
                ),
              );
            }, childCount: items.length),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: FilledButton.icon(
              onPressed: onOpenDesigner,
              icon: const Icon(Icons.brush_outlined, size: 18),
              label: Text(L10n.t(context, 'Создать свой дизайн')),
            ),
          ),
        ),
      ],
    );
  }
}
