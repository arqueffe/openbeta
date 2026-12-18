import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'generated/l10n/app_localizations.dart';
import 'providers/route_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/role_provider.dart';
import 'services/weekly_announcement_service.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_arcade_leaderboard_service.dart';
import 'services/arcade_leaderboard_service.dart';
import 'themes/seasonal_theme.dart';
import 'widgets/weekly_update_dialog.dart';
import 'utils/lane_deep_link.dart';

bool _shouldForwardLog(String message) {
  if (kDebugMode) {
    return true;
  }

  final normalized = message.toLowerCase();
  return normalized.contains('error') ||
      normalized.contains('failed') ||
      normalized.contains('exception') ||
      normalized.contains('stack trace') ||
      normalized.contains('❌') ||
      normalized.contains('💥');
}

void _configureLoggingGuards() {
  final originalDebugPrint = debugPrint;
  debugPrint = (String? message, {int? wrapWidth}) {
    if (message != null && _shouldForwardLog(message)) {
      originalDebugPrint(message, wrapWidth: wrapWidth);
    }
  };
}

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();
      _configureLoggingGuards();

      // Initialize InAppWebView for flutter_3d_controller
      if (InAppWebViewPlatform.instance is InAppWebViewPlatform) {
        // Platform is already initialized
      }

      runApp(const ClimbingGymApp());
    },
    (error, stackTrace) {
      debugPrint('Uncaught app error: $error');
      debugPrint('Stack trace: $stackTrace');
    },
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) {
        if (_shouldForwardLog(line)) {
          parent.print(zone, line);
        }
      },
    ),
  );
}

class ClimbingGymApp extends StatelessWidget {
  const ClimbingGymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => LocaleProvider()),
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        Provider<ArcadeLeaderboardService>(
          create: (context) =>
              ApiArcadeLeaderboardService(context.read<AuthProvider>()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, RouteProvider>(
          create: (context) => RouteProvider(
            authProvider: context.read<AuthProvider>(),
          ),
          update: (context, auth, previous) =>
              previous ?? RouteProvider(authProvider: auth),
        ),
        ChangeNotifierProxyProvider<AuthProvider, RoleProvider>(
          create: (context) => RoleProvider(
            authProvider: context.read<AuthProvider>(),
          ),
          update: (context, auth, previous) =>
              previous ?? RoleProvider(authProvider: auth),
        ),
        ChangeNotifierProxyProvider2<AuthProvider, RouteProvider,
            ProfileProvider>(
          create: (context) => ProfileProvider(
            authProvider: context.read<AuthProvider>(),
            routeProvider: context.read<RouteProvider>(),
          ),
          update: (context, auth, route, previous) => previous ??
              ProfileProvider(
                authProvider: auth,
                routeProvider: route,
              ),
        ),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, themeProvider, localeProvider, child) {
          return MaterialApp(
            title: 'Climbing Gym Routes',
            debugShowCheckedModeBanner: false,
            theme: themeProvider.themeData,
            locale: localeProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: LocaleProvider.supportedLocales,
            builder: (context, appChild) => SeasonalStage(
              child: appChild ?? const SizedBox.shrink(),
            ),
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _hasCheckedWeeklyUpdate = false;
  bool _isCheckingWeeklyUpdate = false;

  @override
  void initState() {
    super.initState();
    // Initialize authentication when app starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().initialize();
    });
  }

  void _resetWeeklyUpdateCheck() {
    _hasCheckedWeeklyUpdate = false;
    _isCheckingWeeklyUpdate = false;
  }

  Future<void> _checkAndShowWeeklyUpdateIfNeeded() async {
    if (!mounted || _hasCheckedWeeklyUpdate || _isCheckingWeeklyUpdate) {
      return;
    }

    _isCheckingWeeklyUpdate = true;

    try {
      final service = WeeklyAnnouncementService();
      final shouldShow = await service.shouldShowCurrentVersion();

      if (!mounted) {
        return;
      }

      if (shouldShow) {
        await showWeeklyUpdateDialog(context);
        await service.markCurrentVersionShown();
      }

      _hasCheckedWeeklyUpdate = true;
    } finally {
      _isCheckingWeeklyUpdate = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Show loading screen during initialization
        if (authProvider.isInitializing) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context).initializing),
                ],
              ),
            ),
          );
        }

        // Show login screen if not authenticated
        if (!authProvider.isAuthenticated) {
          _resetWeeklyUpdateCheck();
          return const LoginScreen();
        }

        // Show main app if authenticated
        if (!_hasCheckedWeeklyUpdate && !_isCheckingWeeklyUpdate) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _checkAndShowWeeklyUpdateIfNeeded();
          });
        }

        return MainNavigationScreen(initialLaneId: laneIdFromUri(Uri.base));
      },
    );
  }
}
