import 'package:flutter_test/flutter_test.dart';
import 'package:liga_agreste_manager/src/app/app.dart';
import 'package:liga_agreste_manager/src/core/ui/buttons/la_button.dart';
import 'package:flutter/material.dart';
import 'package:liga_agreste_manager/src/features/championships/presentation/pages/championships_page.dart';

void main() {
  testWidgets('exibe o Dashboard inicial', (WidgetTester tester) async {
    await tester.pumpWidget(const App());

    expect(find.text('Olá, Administrador!'), findsOneWidget);
    expect(find.text('Campeonatos'), findsWidgets);
    expect(find.text('Equipes'), findsWidgets);
    expect(find.text('Atletas'), findsWidgets);
    expect(find.text('Jogos de Hoje'), findsOneWidget);
    expect(find.text('Ações rápidas'), findsOneWidget);
    expect(find.text('Novo Campeonato'), findsOneWidget);
    expect(find.text('Nova Equipe'), findsOneWidget);
    expect(find.text('Novo Jogo'), findsOneWidget);
    expect(find.text('Últimos Campeonatos'), findsOneWidget);
  });

  testWidgets('abre CreateChampionshipPage via botão Novo Campeonato', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const App());

    // Ensure the Novo Campeonato quick action is visible and tap it
    final novoBtn = find.widgetWithText(LaButton, 'Novo Campeonato');
    await tester.ensureVisible(novoBtn);
    await tester.tap(novoBtn);
    await tester.pumpAndSettle();

    expect(find.text('Nome do campeonato'), findsOneWidget);
  });

  testWidgets('exibe a ChampionshipsPage', (WidgetTester tester) async {
    // Pump the ChampionshipsView inside a MediaQuery+Scaffold to provide bounded constraints
    await tester.pumpWidget(
      MediaQuery(
        // Use the test harness default size (800x600) to avoid conflicting constraints
        data: const MediaQueryData(size: Size(800, 600), devicePixelRatio: 1.0),
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 800,
                height: 600,
                child: ChampionshipsView(
                  mock: [
                    {
                      'name': 'Copa Agreste Fut7 2026',
                      'modality': 'Fut7',
                      'category': 'Adulto',
                      'city': 'Caruaru',
                      'start': '2026-03-10',
                      'status': 'Ativo',
                      'teams': 16,
                    },
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Validate page renders and key controls are present
    expect(find.text('Campeonatos'), findsWidgets);
    expect(find.text('Novo Campeonato'), findsOneWidget);

    // No tester.view changes to reset when using MediaQuery
  });
}
