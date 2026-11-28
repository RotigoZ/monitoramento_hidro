import 'package:flutter_test/flutter_test.dart';
import 'package:monitoramento_hidro/main.dart';

void main() {
  testWidgets('MyApp renderiza AppShell e navegacao inicial', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Início'), findsOneWidget);
  });
}
