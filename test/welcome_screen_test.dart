import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuzm_flutter_client/src/core/localization/app_locale_mode.dart';
import 'package:nuzm_flutter_client/src/core/localization/app_localizations.dart';
import 'package:nuzm_flutter_client/src/features/onboarding/presentation/welcome_screen.dart';

void main() {
  testWidgets('Welcome screen goes to features page after tapping next', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ar'),
        home: WelcomeScreen(
          localeMode: AppLocaleMode.system,
          onLocaleModeChanged: _noopLocale,
          onNext: _noopAction,
          onSkip: _noopAction,
        ),
      ),
    );

    expect(find.text('مرحباً بك في نُظم'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.text('مميزات التطبيق'), findsOneWidget);
    expect(find.text('ابدأ الآن'), findsOneWidget);
  });
}

Future<void> _noopLocale(AppLocaleMode _) async {}

Future<void> _noopAction() async {}
