import 'package:flutter/material.dart';

import '../generated/l10n/app_localizations.dart';
import '../themes/seasonal_theme.dart';

class SeasonalBanner extends StatelessWidget {
  final EdgeInsetsGeometry margin;

  const SeasonalBanner({
    super.key,
    this.margin = const EdgeInsets.fromLTRB(16, 12, 16, 4),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final seasonal = SeasonalTheme.of(context);
    if (seasonal == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final palette = seasonal.paletteFor(theme.brightness);
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
    final appBarDecor = seasonal.appBarDecorationBuilder;

    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palette.bannerGradient,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: palette.bannerBorder.withValues(alpha: 0.75),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.secondary.withValues(alpha: 0.24),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(23),
          child: Stack(
            children: [
              if (appBarDecor != null)
                Positioned.fill(child: appBarDecor(context)),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            seasonal.title(l10n),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: palette.onBanner,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            seasonal.subtitle(l10n),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: palette.onBanner.withValues(alpha: 0.92),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!largeText) ...[
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 108,
                        child: seasonal.artworkBuilder(context),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

