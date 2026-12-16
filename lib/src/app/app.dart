import 'package:flutter/material.dart';

import '../core/data/app_controller.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/common.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/home/home_page.dart';
import '../features/plans/plans_page.dart';

class LigaAgresteApp extends StatefulWidget {
  const LigaAgresteApp({super.key});

  @override
  State<LigaAgresteApp> createState() => _LigaAgresteAppState();
}

class _LigaAgresteAppState extends State<LigaAgresteApp> {
  final AppController _controller = AppController();

  @override
  void initState() {
    super.initState();
    _controller.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: _controller,
      child: MaterialApp(
        title: 'Liga Agreste Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const _ShellPage(),
      ),
    );
  }
}

class _ShellPage extends StatefulWidget {
  const _ShellPage();

  @override
  State<_ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<_ShellPage> {
  int _index = 0;

  static const _pages = [
    HomePage(),
    DashboardPage(),
    PlansPage(),
  ];

  static const _destinations = [
    (Icons.home_outlined, Icons.home, 'Início'),
    (Icons.person_outline, Icons.person, 'Minha área'),
    (Icons.workspace_premium_outlined, Icons.workspace_premium, 'Planos'),
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    // Site e aplicativo são o mesmo app, mesma conta e mesmos dados:
    // em tela larga (site/painel do organizador) a navegação vira
    // barra lateral e o conteúdo fica numa largura confortável.
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final content = app.loading
        ? const Center(child: CircularProgressIndicator())
        : IndexedStack(index: _index, children: _pages);
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Icon(Icons.emoji_events,
                    color: Color(0xFFD4AF37), size: 30),
              ),
              destinations: [
                for (final d in _destinations)
                  NavigationRailDestination(
                    icon: Icon(d.$1),
                    selectedIcon: Icon(d.$2),
                    label: Text(d.$3),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: content,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      body: content,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final d in _destinations)
            NavigationDestination(
              icon: Icon(d.$1),
              selectedIcon: Icon(d.$2),
              label: d.$3,
            ),
        ],
      ),
    );
  }
}
