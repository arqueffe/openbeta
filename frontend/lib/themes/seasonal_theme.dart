import 'package:flutter/material.dart';

import '../generated/l10n/app_localizations.dart';
import '../widgets/halloween_artwork.dart';
import '../widgets/winter_artwork.dart';

typedef SeasonalSeededWidgetBuilder = Widget Function(
  BuildContext context,
  int seed,
);

@immutable
class SeasonalPalette {
  final Color scaffoldBackground;
  final List<Color> backgroundGradient;
  final Color surface;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color cardColor;
  final Color cardBorder;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color outline;
  final Color outlineVariant;
  final Color appBarBackground;
  final Color appBarForeground;
  final Color appBarAccent;
  final Color navBarBackground;
  final Color navBarSelected;
  final Color navBarUnselected;
  final List<Color> bannerGradient;
  final Color onBanner;
  final Color bannerBorder;

  const SeasonalPalette({
    required this.scaffoldBackground,
    required this.backgroundGradient,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.cardColor,
    required this.cardBorder,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.outline,
    required this.outlineVariant,
    required this.appBarBackground,
    required this.appBarForeground,
    required this.appBarAccent,
    required this.navBarBackground,
    required this.navBarSelected,
    required this.navBarUnselected,
    required this.bannerGradient,
    required this.onBanner,
    required this.bannerBorder,
  });

  ColorScheme toColorScheme(Brightness brightness, Color seedColor) {
    final base = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    return base.copyWith(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiary: tertiary,
      onTertiary: onTertiary,
      tertiaryContainer: tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      surfaceContainerLow: surfaceContainerLow,
      surfaceContainer: surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh,
      surfaceContainerHighest: surfaceContainerHighest,
      outline: outline,
      outlineVariant: outlineVariant,
    );
  }
}

/// Self-contained definition of a seasonal app skin.
///
/// To add a new seasonal event (e.g. `'christmas'`), register a [SeasonalTheme]
/// in [SeasonalTheme.registry] and add its ID to `Crux_App_Appearance::themes()`
/// in the WordPress plugin. All screens, cards, headers, climbing wall, and
/// ambient overlays automatically pick up the active theme.
class SeasonalTheme {
  final String id;
  final Color seedColor;
  final Color accentColor;
  final Color lightBackground;
  final Color darkBackground;
  final SeasonalPalette lightPalette;
  final SeasonalPalette darkPalette;
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) subtitle;
  final WidgetBuilder artworkBuilder;
  final WidgetBuilder? ambientOverlayBuilder;
  final WidgetBuilder? appBarDecorationBuilder;
  final WidgetBuilder? wallDecorationBuilder;
  final SeasonalSeededWidgetBuilder? cardCornerBuilder;

  const SeasonalTheme({
    required this.id,
    required this.seedColor,
    required this.accentColor,
    required this.lightBackground,
    required this.darkBackground,
    required this.lightPalette,
    required this.darkPalette,
    required this.title,
    required this.subtitle,
    required this.artworkBuilder,
    this.ambientOverlayBuilder,
    this.appBarDecorationBuilder,
    this.wallDecorationBuilder,
    this.cardCornerBuilder,
  });

  SeasonalPalette paletteFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkPalette : lightPalette;

  static SeasonalTheme? of(BuildContext context) =>
      Theme.of(context).extension<SeasonalThemeStyle>()?.theme;

  static final Map<String, SeasonalTheme> registry = Map.unmodifiable({
    'halloween': SeasonalTheme(
      id: 'halloween',
      seedColor: const Color(0xFFE05600),
      accentColor: const Color(0xFF7C3AED),
      lightBackground: const Color(0xFFF3E5F8),
      darkBackground: const Color(0xFF13091F),
      lightPalette: const SeasonalPalette(
        scaffoldBackground: Color(0xFFF3E5F8),
        backgroundGradient: [
          Color(0xFFE5CFF2),
          Color(0xFFF5E6F8),
          Color(0xFFFCE6D2),
        ],
        surface: Color(0xFFFFF6EE),
        onSurface: Color(0xFF28123A),
        onSurfaceVariant: Color(0xFF5D3B75),
        cardColor: Color(0xFFFFF8F1),
        cardBorder: Color(0xFFE2AD82),
        surfaceContainerLow: Color(0xFFFDF0E4),
        surfaceContainer: Color(0xFFF7E3F7),
        surfaceContainerHigh: Color(0xFFEDD4F3),
        surfaceContainerHighest: Color(0xFFE3C2EE),
        primary: Color(0xFFD95000),
        onPrimary: Color(0xFFFFFFFF),
        primaryContainer: Color(0xFFFFD8B5),
        onPrimaryContainer: Color(0xFF3A1200),
        secondary: Color(0xFF6D28D9),
        onSecondary: Color(0xFFFFFFFF),
        secondaryContainer: Color(0xFFEAD7FF),
        onSecondaryContainer: Color(0xFF2B0E59),
        tertiary: Color(0xFF15803D),
        onTertiary: Color(0xFFFFFFFF),
        tertiaryContainer: Color(0xFFD8F8E3),
        onTertiaryContainer: Color(0xFF073818),
        outline: Color(0xFFA77DC2),
        outlineVariant: Color(0xFFD7B9EB),
        appBarBackground: Color(0xFF29133E),
        appBarForeground: Color(0xFFFFF4E8),
        appBarAccent: Color(0xFFFF8533),
        navBarBackground: Color(0xFF29133E),
        navBarSelected: Color(0xFFFF8533),
        navBarUnselected: Color(0xFFCBB2E2),
        bannerGradient: [
          Color(0xFF2D1444),
          Color(0xFF542066),
          Color(0xFFB84514),
        ],
        onBanner: Color(0xFFFFF6EC),
        bannerBorder: Color(0xFFFF9642),
      ),
      darkPalette: const SeasonalPalette(
        scaffoldBackground: Color(0xFF13091F),
        backgroundGradient: [
          Color(0xFF0E0617),
          Color(0xFF1B0D2C),
          Color(0xFF2B1238),
        ],
        surface: Color(0xFF1D102E),
        onSurface: Color(0xFFFAF0FF),
        onSurfaceVariant: Color(0xFFD2B8E8),
        cardColor: Color(0xFF25153B),
        cardBorder: Color(0xFF6B3FA0),
        surfaceContainerLow: Color(0xFF211234),
        surfaceContainer: Color(0xFF291741),
        surfaceContainerHigh: Color(0xFF331D50),
        surfaceContainerHighest: Color(0xFF3E2460),
        primary: Color(0xFFFF7B24),
        onPrimary: Color(0xFF2B0E00),
        primaryContainer: Color(0xFF592306),
        onPrimaryContainer: Color(0xFFFFDCC2),
        secondary: Color(0xFFC084FC),
        onSecondary: Color(0xFF270B4A),
        secondaryContainer: Color(0xFF451E73),
        onSecondaryContainer: Color(0xFFF3E8FF),
        tertiary: Color(0xFF4ADE80),
        onTertiary: Color(0xFF062E14),
        tertiaryContainer: Color(0xFF104927),
        onTertiaryContainer: Color(0xFFCBFAD9),
        outline: Color(0xFF8358B5),
        outlineVariant: Color(0xFF523278),
        appBarBackground: Color(0xFF190A29),
        appBarForeground: Color(0xFFFFF4E8),
        appBarAccent: Color(0xFFFF8C3B),
        navBarBackground: Color(0xFF190A29),
        navBarSelected: Color(0xFFFF8C3B),
        navBarUnselected: Color(0xFFA68AC4),
        bannerGradient: [
          Color(0xFF220E36),
          Color(0xFF471A59),
          Color(0xFF9E3A10),
        ],
        onBanner: Color(0xFFFFF6EC),
        bannerBorder: Color(0xFFFF8C3B),
      ),
      title: (l10n) => l10n.halloweenTitle,
      subtitle: (l10n) => l10n.halloweenSubtitle,
      artworkBuilder: (_) => const HalloweenArtwork(),
      ambientOverlayBuilder: (_) => const HalloweenAmbientOverlay(),
      appBarDecorationBuilder: (_) => const HalloweenAppBarDecoration(),
      wallDecorationBuilder: (_) => const HalloweenWallDecoration(),
      cardCornerBuilder: (_, seed) => HalloweenCardCorner(seed: seed),
    ),
    'winter': SeasonalTheme(
      id: 'winter',
      seedColor: const Color(0xFF0B679B),
      accentColor: const Color(0xFF7DD3FC),
      lightBackground: const Color(0xFFE6F2FB),
      darkBackground: const Color(0xFF071422),
      lightPalette: const SeasonalPalette(
        scaffoldBackground: Color(0xFFE6F2FB),
        backgroundGradient: [
          Color(0xFFCFE6F7),
          Color(0xFFEAF5FC),
          Color(0xFFF4F1FB),
        ],
        surface: Color(0xFFF8FCFF),
        onSurface: Color(0xFF10253D),
        onSurfaceVariant: Color(0xFF44607C),
        cardColor: Color(0xFFFBFDFF),
        cardBorder: Color(0xFFA9CFEA),
        surfaceContainerLow: Color(0xFFF0F8FE),
        surfaceContainer: Color(0xFFE2F0FA),
        surfaceContainerHigh: Color(0xFFD3E7F6),
        surfaceContainerHighest: Color(0xFFC3DDF0),
        primary: Color(0xFF0B679B),
        onPrimary: Color(0xFFFFFFFF),
        primaryContainer: Color(0xFFCBE8FB),
        onPrimaryContainer: Color(0xFF04283F),
        secondary: Color(0xFF4F56C4),
        onSecondary: Color(0xFFFFFFFF),
        secondaryContainer: Color(0xFFE0E2FF),
        onSecondaryContainer: Color(0xFF171B5C),
        tertiary: Color(0xFF0F766E),
        onTertiary: Color(0xFFFFFFFF),
        tertiaryContainer: Color(0xFFCCF3EC),
        onTertiaryContainer: Color(0xFF053B37),
        outline: Color(0xFF7FA3C0),
        outlineVariant: Color(0xFFBDD6E9),
        appBarBackground: Color(0xFF0F2A47),
        appBarForeground: Color(0xFFF2FAFF),
        appBarAccent: Color(0xFF7DD3FC),
        navBarBackground: Color(0xFF0F2A47),
        navBarSelected: Color(0xFF7DD3FC),
        navBarUnselected: Color(0xFFA9C4DC),
        bannerGradient: [
          Color(0xFF0F2A47),
          Color(0xFF23508A),
          Color(0xFF3E9BB8),
        ],
        onBanner: Color(0xFFF4FBFF),
        bannerBorder: Color(0xFF9BD8F7),
      ),
      darkPalette: const SeasonalPalette(
        scaffoldBackground: Color(0xFF071422),
        backgroundGradient: [
          Color(0xFF050E1A),
          Color(0xFF0B2036),
          Color(0xFF123347),
        ],
        surface: Color(0xFF0E1F33),
        onSurface: Color(0xFFEAF5FF),
        onSurfaceVariant: Color(0xFFAAC7E0),
        cardColor: Color(0xFF13283F),
        cardBorder: Color(0xFF2F5F87),
        surfaceContainerLow: Color(0xFF102338),
        surfaceContainer: Color(0xFF162E48),
        surfaceContainerHigh: Color(0xFF1D3955),
        surfaceContainerHighest: Color(0xFF254563),
        primary: Color(0xFF7DD3FC),
        onPrimary: Color(0xFF04273B),
        primaryContainer: Color(0xFF0F4668),
        onPrimaryContainer: Color(0xFFD3EFFF),
        secondary: Color(0xFFA5B4FC),
        onSecondary: Color(0xFF1A1F5C),
        secondaryContainer: Color(0xFF343B86),
        onSecondaryContainer: Color(0xFFE3E7FF),
        tertiary: Color(0xFF5EEAD4),
        onTertiary: Color(0xFF04332E),
        tertiaryContainer: Color(0xFF0F4F49),
        onTertiaryContainer: Color(0xFFCFFBF3),
        outline: Color(0xFF5F87A8),
        outlineVariant: Color(0xFF2D4B68),
        appBarBackground: Color(0xFF0A1B2E),
        appBarForeground: Color(0xFFF2FAFF),
        appBarAccent: Color(0xFF7DD3FC),
        navBarBackground: Color(0xFF0A1B2E),
        navBarSelected: Color(0xFF7DD3FC),
        navBarUnselected: Color(0xFF8AA9C6),
        bannerGradient: [
          Color(0xFF0B2036),
          Color(0xFF1E3F73),
          Color(0xFF1F7A8C),
        ],
        onBanner: Color(0xFFF4FBFF),
        bannerBorder: Color(0xFF7DD3FC),
      ),
      title: (l10n) => l10n.winterTitle,
      subtitle: (l10n) => l10n.winterSubtitle,
      artworkBuilder: (_) => const WinterArtwork(),
      ambientOverlayBuilder: (_) => const WinterAmbientOverlay(),
      appBarDecorationBuilder: (_) => const WinterAppBarDecoration(),
      wallDecorationBuilder: (_) => const WinterWallDecoration(),
      cardCornerBuilder: (_, seed) => WinterCardCorner(seed: seed),
    ),
  });
}

class SeasonalThemeStyle extends ThemeExtension<SeasonalThemeStyle> {
  final SeasonalTheme? theme;

  const SeasonalThemeStyle(this.theme);

  @override
  SeasonalThemeStyle copyWith({SeasonalTheme? theme}) =>
      SeasonalThemeStyle(theme ?? this.theme);

  @override
  SeasonalThemeStyle lerp(covariant SeasonalThemeStyle? other, double t) =>
      SeasonalThemeStyle(t < 0.5 ? theme : other?.theme);
}

class _SeasonalStageScope extends InheritedWidget {
  const _SeasonalStageScope({required super.child});

  static bool isActive(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SeasonalStageScope>() != null;

  @override
  bool updateShouldNotify(covariant _SeasonalStageScope oldWidget) => false;
}

/// Wraps app content with the active seasonal atmospheric backdrop and
/// non-interactive flying ambient decorations when a [SeasonalTheme] is active.
class SeasonalStage extends StatelessWidget {
  final Widget child;

  const SeasonalStage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final seasonal = SeasonalTheme.of(context);
    if (seasonal == null || _SeasonalStageScope.isActive(context)) {
      return child;
    }
    final brightness = Theme.of(context).brightness;
    final palette = seasonal.paletteFor(brightness);
    final ambient = seasonal.ambientOverlayBuilder;

    return _SeasonalStageScope(
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: palette.backgroundGradient,
                ),
              ),
            ),
          ),
          child,
          if (ambient != null) Positioned.fill(child: ambient(context)),
        ],
      ),
    );
  }
}

