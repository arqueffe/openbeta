import 'package:flutter/material.dart';
import '../screens/secret_arcade_screen.dart';
import '../themes/seasonal_theme.dart';
import 'winter_artwork.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final Widget? leading;
  final double? elevation;
  final Color? backgroundColor;
  final bool centerTitle;
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key,
    this.title,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.leading,
    this.elevation,
    this.backgroundColor,
    this.centerTitle = true,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final seasonal = SeasonalTheme.of(context);
    final palette = seasonal?.paletteFor(theme.brightness);
    final effectiveBg =
        backgroundColor ?? palette?.appBarBackground ?? theme.colorScheme.surface;
    final useWhiteLogo = palette != null ||
        ThemeData.estimateBrightnessForColor(effectiveBg) == Brightness.dark;
    final appBarDecoration = seasonal?.appBarDecorationBuilder;

    return AppBar(
      flexibleSpace: palette == null
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    palette.appBarBackground,
                    Color.lerp(palette.appBarBackground, palette.secondary, 0.28)!,
                    Color.lerp(palette.appBarBackground, palette.primary, 0.22)!,
                  ],
                ),
                border: Border(
                  bottom: BorderSide(
                    color: palette.appBarAccent.withValues(alpha: 0.65),
                    width: 1.5,
                  ),
                ),
              ),
              child: appBarDecoration?.call(context),
            ),
      title: _SecretArcadeLogoTrigger(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logo that adapts to theme (5 rapid taps unlock the secret arcade game)
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 36, minHeight: 32),
                child: Image.asset(
                  useWhiteLogo
                      ? 'assets/logo/logo_white.png'
                      : 'assets/logo/logo_black.png',
                  height: 32,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            if (title != null) ...[
              const SizedBox(width: 12),
              Flexible(
                child:
                    Text(title!, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
            if (seasonal != null) ...[
              const SizedBox(width: 8),
              SizedBox(
                width: 44,
                height: 36,
                child: seasonal.artworkBuilder(context),
              ),
            ],
          ],
        ),
      ),
      actions: actions,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      elevation: elevation,
      backgroundColor: backgroundColor ?? palette?.appBarBackground,
      foregroundColor: palette?.appBarForeground,
      centerTitle: centerTitle,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0.0),
      );
}

/// A variant of CustomAppBar that only shows the logo without any title text
class LogoOnlyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final Widget? leading;
  final double? elevation;
  final Color? backgroundColor;
  final bool centerTitle;
  final PreferredSizeWidget? bottom;

  const LogoOnlyAppBar({
    super.key,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.leading,
    this.elevation,
    this.backgroundColor,
    this.centerTitle = true,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final seasonal = SeasonalTheme.of(context);
    final palette = seasonal?.paletteFor(theme.brightness);
    final effectiveBg =
        backgroundColor ?? palette?.appBarBackground ?? theme.colorScheme.surface;
    final useWhiteLogo = palette != null ||
        ThemeData.estimateBrightnessForColor(effectiveBg) == Brightness.dark;
    final appBarDecoration = seasonal?.appBarDecorationBuilder;

    return AppBar(
      flexibleSpace: palette == null
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    palette.appBarBackground,
                    Color.lerp(palette.appBarBackground, palette.secondary, 0.28)!,
                    Color.lerp(palette.appBarBackground, palette.primary, 0.22)!,
                  ],
                ),
                border: Border(
                  bottom: BorderSide(
                    color: palette.appBarAccent.withValues(alpha: 0.65),
                    width: 1.5,
                  ),
                ),
              ),
              child: appBarDecoration?.call(context),
            ),
      title: _SecretArcadeLogoTrigger(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                child: Image.asset(
                  useWhiteLogo
                      ? 'assets/logo/logo_white.png'
                      : 'assets/logo/logo_black.png',
                  height: 36,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            if (seasonal != null) ...[
              const SizedBox(width: 8),
              SizedBox(
                width: 44,
                height: 36,
                child: seasonal.artworkBuilder(context),
              ),
            ],
          ],
        ),
      ),
      actions: actions,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      elevation: elevation,
      backgroundColor: backgroundColor ?? palette?.appBarBackground,
      foregroundColor: palette?.appBarForeground,
      centerTitle: centerTitle,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0.0),
      );
}

class _SecretArcadeLogoTrigger extends StatefulWidget {
  final Widget child;

  const _SecretArcadeLogoTrigger({required this.child});

  @override
  State<_SecretArcadeLogoTrigger> createState() =>
      _SecretArcadeLogoTriggerState();
}

class _SecretArcadeLogoTriggerState extends State<_SecretArcadeLogoTrigger> {
  static const int _tapsToUnlock = 5;
  static const Duration _tapWindow = Duration(seconds: 3);

  int _tapCount = 0;
  DateTime? _lastTapAt;

  Future<void> _handleTap() async {
    final now = DateTime.now();
    if (_lastTapAt == null || now.difference(_lastTapAt!) > _tapWindow) {
      _tapCount = 1;
    } else {
      _tapCount++;
    }
    _lastTapAt = now;

    if (_tapCount >= _tapsToUnlock) {
      _tapCount = 0;
      _lastTapAt = null;
      // The game has its own characters, so the parachutist stays out of it.
      WinterAmbientOverlay.penguinHidden.value = true;
      try {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const SecretArcadeScreen(),
          ),
        );
      } finally {
        WinterAmbientOverlay.penguinHidden.value = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('appbar_secret_arcade_logo'),
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: widget.child,
    );
  }
}
