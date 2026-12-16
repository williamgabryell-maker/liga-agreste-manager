import 'package:flutter_test/flutter_test.dart';
import 'package:liga_agreste_manager/src/app/app.dart';

void main() {
  testWidgets('abre em modo demonstração e mostra campeonato de exemplo',
      (tester) async {
    await tester.pumpWidget(const LigaAgresteApp());
    await tester.pumpAndSettle();

    expect(find.text('Liga Agreste'), findsOneWidget);
    expect(find.textContaining('Modo demonstração'), findsWidgets);
    expect(find.textContaining('Copa Agreste de Fut7'), findsOneWidget);
    expect(find.text('Minha área'), findsOneWidget);
    expect(find.text('Planos'), findsOneWidget);
  });
}
