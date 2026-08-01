import 'package:flutter_test/flutter_test.dart';

import 'package:liga_agreste_manager/src/app/app.dart';

void main() {
  testWidgets('exibe a LoginPage', (WidgetTester tester) async {
    await tester.pumpWidget(const App());

    expect(find.text('LIGA AGRESTE'), findsOneWidget);
    expect(find.text('Manager'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Criar conta'), findsOneWidget);
    expect(find.text('Esqueci minha senha'), findsOneWidget);
  });
}
