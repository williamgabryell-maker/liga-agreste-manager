import 'package:flutter_test/flutter_test.dart';

import 'package:liga_agreste_manager/src/app/app.dart';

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
}
