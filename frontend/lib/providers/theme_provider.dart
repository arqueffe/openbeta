import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/app_appearance_service.dart';
import '../themes/seasonal_theme.dart';
import '../utils/app_semantic_colors.dart';

class ThemeProvider with ChangeNotifier, WidgetsBindingObserver {
  static const String _themeKey = 'theme_mode';
  final AppAppearanceService _appearanceService;
  late final Timer _appearanceTimer;
  Future<void>? _appearanceLoad;
  SeasonalTheme? _seasonalTheme;
  bool _disposed = false;
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;
  SeasonalTheme? get seasonalTheme => _seasonalTheme;

  ThemeProvider({AppAppearanceService? appearanceService})
      : _appearanceService = appearanceService ?? AppAppearanceService() {
    _loadThemeMode();
    refreshAppearance();
    WidgetsBinding.instance.addObserver(this);
    _appearanceTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      final state = WidgetsBinding.instance.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) {
        refreshAppearance();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshAppearance();
    }
  }

  Future<void> refreshAppearance() async {
    if (_disposed) return;
    final ongoing = _appearanceLoad;
    if (ongoing != null) return ongoing;
    final load = _loadAppearance();
    _appearanceLoad = load;
    try {
      await load;
    } finally {
      _appearanceLoad = null;
    }
  }

  Future<void> _loadAppearance() async {
    SeasonalTheme? seasonal;
    try {
      final id = await _appearanceService.loadTheme();
      seasonal = SeasonalTheme.registry[id];
      if (id != 'none' && seasonal == null) {
        throw FormatException('Unsupported app theme: $id');
      }
    } catch (error) {
      debugPrint('Failed to load app appearance: $error');
    }
    if (!_disposed && _seasonalTheme != seasonal) {
      _seasonalTheme = seasonal;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _appearanceTimer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _appearanceService.dispose();
    super.dispose();
  }

  /// Load the saved theme mode from shared preferences
  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) return;
      _isDarkMode = prefs.getBool(_themeKey) ?? false;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load theme preference: $e');
      _isDarkMode = false;
    }
  }

  /// Toggle between light and dark mode
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    await _saveThemeMode();
  }

  /// Save the current theme mode to shared preferences
  Future<void> _saveThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_themeKey, _isDarkMode);
    } catch (e) {
      // If there's an error saving preferences, continue without saving
      debugPrint('Error saving theme preference: $e');
    }
  }

  /// Get the current theme data based on the mode
  ThemeData get themeData {
    final seasonal = _seasonalTheme;
    final brightness = _isDarkMode ? Brightness.dark : Brightness.light;
    final palette = seasonal?.paletteFor(brightness);
    final colorScheme = palette != null
        ? palette.toColorScheme(brightness, seasonal!.seedColor)
        : ColorScheme.fromSeed(
            seedColor: const Color(0xFFFCB900),
            brightness: brightness,
          );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: palette?.scaffoldBackground,
      cardColor: palette?.cardColor,
      dividerTheme: palette == null
          ? null
          : DividerThemeData(
              color: palette.outlineVariant,
              thickness: 1,
            ),
      extensions: <ThemeExtension<dynamic>>[
        _isDarkMode
            ? AppSemanticColors.dark(colorScheme)
            : AppSemanticColors.light(colorScheme),
        SeasonalThemeStyle(seasonal),
      ],
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: palette?.appBarBackground,
        foregroundColor: palette?.appBarForeground,
        surfaceTintColor: palette != null ? Colors.transparent : null,
        iconTheme: palette == null
            ? null
            : IconThemeData(color: palette.appBarForeground),
        actionsIconTheme: palette == null
            ? null
            : IconThemeData(color: palette.appBarForeground),
      ),
      bottomNavigationBarTheme: palette == null
          ? null
          : BottomNavigationBarThemeData(
              backgroundColor: palette.navBarBackground,
              selectedItemColor: palette.navBarSelected,
              unselectedItemColor: palette.navBarUnselected,
              selectedIconTheme:
                  IconThemeData(color: palette.navBarSelected, size: 26),
              unselectedIconTheme:
                  IconThemeData(color: palette.navBarUnselected, size: 22),
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
              type: BottomNavigationBarType.fixed,
              elevation: 8,
            ),
      tabBarTheme: palette == null
          ? null
          : TabBarThemeData(
              labelColor: palette.appBarAccent,
              unselectedLabelColor:
                  palette.appBarForeground.withValues(alpha: 0.72),
              indicatorColor: palette.appBarAccent,
              dividerColor: palette.outlineVariant.withValues(alpha: 0.25),
            ),
      drawerTheme: palette == null
          ? null
          : DrawerThemeData(
              backgroundColor: palette.surface,
              surfaceTintColor: Colors.transparent,
            ),
      dialogTheme: palette == null
          ? null
          : DialogThemeData(
              backgroundColor: palette.cardColor,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: palette.cardBorder, width: 1.5),
              ),
            ),
      chipTheme: palette == null
          ? null
          : ChipThemeData(
              backgroundColor: palette.surfaceContainer,
              selectedColor: palette.primaryContainer,
              side: BorderSide(color: palette.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
      inputDecorationTheme: palette == null
          ? null
          : InputDecorationTheme(
              filled: true,
              fillColor: palette.cardColor.withValues(alpha: 0.88),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: palette.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: palette.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: palette.primary, width: 2),
              ),
            ),
      cardTheme: CardThemeData(
        color: palette?.cardColor,
        surfaceTintColor: palette != null ? Colors.transparent : null,
        shadowColor: palette?.secondary.withValues(alpha: 0.25),
        elevation: seasonal == null ? 2 : 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(seasonal == null ? 12 : 20),
          side: palette == null
              ? BorderSide.none
              : BorderSide(color: palette.cardBorder, width: 1.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette?.primary,
          foregroundColor: palette?.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(seasonal == null ? 8 : 16),
          ),
        ),
      ),
      switchTheme: palette == null
          ? null
          : SwitchThemeData(
              thumbColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return palette.primary;
                }
                return null;
              }),
              trackColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return palette.primaryContainer;
                }
                return null;
              }),
            ),
    );
  }
}
