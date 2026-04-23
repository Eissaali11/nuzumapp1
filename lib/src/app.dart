import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/localization/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/error_view.dart';
import 'core/widgets/loading_view.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';
import 'features/onboarding/presentation/welcome_screen.dart';
import 'features/setup/presentation/setup_screen.dart';
import 'state/app_state.dart';

class NuzmApp extends StatefulWidget {
  const NuzmApp({super.key});

  @override
  State<NuzmApp> createState() => _NuzmAppState();
}

class _NuzmAppState extends State<NuzmApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => context.l10n.appTitle,
          theme: AppTheme.light(),
          locale: appState.selectedLocale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          localeResolutionCallback: (deviceLocale, _) {
            return AppLocalizations.resolveLocale(deviceLocale);
          },
          home: _buildHome(context, appState),
        );
      },
    );
  }

  Widget _buildHome(BuildContext context, AppState appState) {
    switch (appState.flow) {
      case AppFlow.loading:
        return const LoadingView();
      case AppFlow.onboarding:
        return WelcomeScreen(
          localeMode: appState.localeMode,
          onLocaleModeChanged: appState.setLocaleMode,
          onNext: appState.completeOnboarding,
          onSkip: appState.completeOnboarding,
        );
      case AppFlow.setup:
        return SetupScreen(
          initialUrl: appState.baseUrl,
          isLoading: appState.busy,
          errorMessage: appState.setupError,
          onSave: appState.saveBaseUrl,
          localeMode: appState.localeMode,
          onLocaleModeChanged: appState.setLocaleMode,
        );
      case AppFlow.unauthenticated:
        return LoginScreen(
          isLoading: appState.busy,
          baseUrl: appState.baseUrl,
          onChangeBaseUrl: appState.editBaseUrl,
          errorMessage: appState.authError,
          onLogin: ({required username, required password}) =>
              appState.login(username: username, password: password),
          localeMode: appState.localeMode,
          onLocaleModeChanged: appState.setLocaleMode,
        );
      case AppFlow.authenticated:
        return DashboardScreen(
          userName:
              appState.profile?.displayName ??
              appState.profile?.username ??
              context.l10n.defaultUserName,
          employeeBadge: appState.profile?.username ?? '',
          userRole: appState.profile?.role,
          summary: appState.dashboard,
          tracking: appState.tracking,
          isBusy: appState.busy,
          errorMessage: appState.dashboardError,
          onLoadVehicles: appState.loadVehiclesOverview,
          onLoadTracking: appState.loadTrackingSummary,
          todayAttendance: appState.todayAttendance,
          onLoadTodayAttendance: appState.loadTodayAttendance,
          onCheckInWithCurrentLocation: appState.checkInWithCurrentLocation,
          onCheckOutWithCurrentLocation: appState.checkOutWithCurrentLocation,
          onSyncCurrentLocation: appState.syncCurrentLocation,
          onRefresh: appState.refreshDashboard,
          onLogout: appState.logout,
          onResetSetup: appState.resetSetup,
          localeMode: appState.localeMode,
          onLocaleModeChanged: appState.setLocaleMode,
          vehiclesOverview: appState.vehiclesOverview,
          isFaceEnrolled: appState.isFaceEnrolled,
          onLoadFaceStatus: () => appState.loadFaceStatus(force: true),
        );
      case AppFlow.error:
        return ErrorView(
          message: appState.error ?? context.l10n.unexpectedError,
          onRetry: appState.retry,
        );
    }
  }
}
