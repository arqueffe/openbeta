import 'package:flutter/material.dart';
import '../generated/l10n/app_localizations.dart';
import '../models/route_models.dart' as models;
import '../themes/seasonal_theme.dart';
import '../utils/color_utils.dart';
import 'grade_chip.dart';
import 'send_badge.dart';

class RouteCard extends StatelessWidget {
  final models.Route route;
  final VoidCallback onTap;
  final bool hasLeadSent;

  const RouteCard({
    super.key,
    required this.route,
    required this.onTap,
    this.hasLeadSent = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final seasonal = SeasonalTheme.of(context);
    final palette = seasonal?.paletteFor(theme.brightness);
    final cornerDecoration = seasonal?.cardCornerBuilder;
    final holdColor = ColorUtils.parseHexColor(route.colorHex ?? '#9E9E9E');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: seasonal == null ? 2 : 3,
      color: palette?.cardColor,
      shadowColor: palette != null
          ? palette.secondary.withValues(alpha: 0.25)
          : holdColor.withValues(alpha: 0.2),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: palette != null
              ? Color.lerp(holdColor, palette.cardBorder, 0.55)!
                  .withValues(alpha: 0.65)
              : holdColor.withValues(alpha: 0.35),
          width: palette != null ? 1.3 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            if (palette != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          palette.cardColor,
                          Color.lerp(
                            palette.cardColor,
                            palette.secondaryContainer,
                            0.28,
                          )!,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (hasLeadSent)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomRight,
                        end: Alignment.topLeft,
                        colors: [
                          const Color(0x1F34D399),
                          holdColor.withValues(alpha: 0.08),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.35, 0.85],
                      ),
                    ),
                  ),
                ),
              ),
            if (hasLeadSent)
              Positioned(
                bottom: -34,
                right: -28,
                child: IgnorePointer(
                  child: Container(
                    width: 128,
                    height: 128,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0x2F34D399), Color(0x0034D399)],
                        stops: [0.0, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            if (cornerDecoration != null)
              Positioned(
                right: 4,
                bottom: 2,
                child: cornerDecoration(context, route.id),
              ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 8,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      holdColor.withValues(alpha: 0.95),
                      holdColor.withValues(alpha: 0.55),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                route.displayName(
                                    unnamedFallback: l10n.unnamed),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _RouteCardGradeChip(route: route),
                                  if (hasLeadSent) const SendBadge(),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.favorite,
                                  color: Colors.red,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text('${route.likesCount}'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.comment,
                                  color: Colors.blue,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text('${route.commentsCount}'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text('${route.ticksCount}'),
                              ],
                            ),
                            if (route.warningsCount > 0) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.warning,
                                    color: Colors.orange,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text('${route.warningsCount}'),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.person,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          l10n.setBy(route.routeSetter),
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 16,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              route.wallSection,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.format_list_numbered,
                            size: 16,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              l10n.laneNumber(route.lane),
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (route.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      route.description!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteCardGradeChip extends StatelessWidget {
  final models.Route route;

  const _RouteCardGradeChip({required this.route});

  @override
  Widget build(BuildContext context) {
    return GradeChip(
      grade: route.gradeName ?? '-',
      gradeColorHex: route.colorHex,
    );
  }
}
