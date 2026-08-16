import 'package:flutter_test/flutter_test.dart';

import 'package:my_frist_app/main.dart';

void main() {
  testWidgets('muestra las tareas del asset', (WidgetTester tester) async {
    await tester.pumpWidget(const MiApp());
    await tester.pumpAndSettle();

    expect(find.text('Terminar sección de React sobre hooks'), findsOneWidget);
  });
}
