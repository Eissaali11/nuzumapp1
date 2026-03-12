import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuzm_flutter_client/src/features/setup/presentation/setup_screen.dart';

void main() {
  testWidgets('Setup screen renders base url input', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: SetupScreen(
            initialUrl: '',
            isLoading: false,
            onSave: _noopSave,
          ),
        ),
      ),
    );

    expect(find.text('إعداد الاتصال'), findsOneWidget);
    expect(find.text('Base URL'), findsOneWidget);
    expect(find.text('حفظ ومتابعة'), findsOneWidget);
  });
}

Future<void> _noopSave(String _) async {}
