import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_flutter/main.dart';

void main() {
  testWidgets('Carga pantalla principal de LavanderiaApp', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LavanderiaApp());
    expect(find.text('Lavandería Industrial'), findsOneWidget);
  });
}
