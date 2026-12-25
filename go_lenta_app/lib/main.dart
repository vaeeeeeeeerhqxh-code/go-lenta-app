import 'package:flutter/material.dart';

import 'app_state.dart';
import 'l10n.dart';
import 'screens/accessories_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/designer_screen.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.instance.load();
  runApp(const GoLentaApp());
}

class GoLentaApp extends StatelessWidget {
  const GoLentaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: AppState.instance,
      child: Builder(
        builder: (context) {
          final state = AppState.of(context);
          return MaterialApp(
            title: 'GO LENTA',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: state.themeMode,
            locale: state.language == AppLanguage.kk
                ? const Locale('kk')
                : const Locale('ru'),
            home: const RootShell(),
          );
        },
      ),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  late int _index = widget.initialIndex;

  void _openDesigner() => setState(() => _index = 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          CatalogScreen(onOpenDesigner: _openDesigner),
          const DesignerScreen(),
          const AccessoriesScreen(),
          const ContactsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view_rounded),
            label: L10n.t(context, 'Каталог'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.brush_outlined),
            selectedIcon: const Icon(Icons.brush_rounded),
            label: L10n.t(context, 'Свой дизайн'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.sell_outlined),
            selectedIcon: const Icon(Icons.sell_rounded),
            label: L10n.t(context, 'Аксессуары'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.call_outlined),
            selectedIcon: const Icon(Icons.call_rounded),
            label: L10n.t(context, 'Контакты'),
          ),
        ],
      ),
    );
  }
}