import 'package:flutter/material.dart';
import '../generated/l10n/app_localizations.dart';
import '../models/profile_models.dart';
import '../screens/route_detail_screen.dart';
import '../themes/seasonal_theme.dart';
import '../utils/date_formatting.dart';
import '../widgets/grade_chip.dart';
import 'send_badge.dart';

class TicksList extends StatelessWidget {
  final List<UserTick> ticks;
  final Map<int, String>? routeColors;
  final VoidCallback? onRouteSelected;
  final String Function(int routeId, String routeName)? resolveRouteName;

  const TicksList({
    super.key,
    required this.ticks,
    this.routeColors,
    this.onRouteSelected,
    this.resolveRouteName,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ticks.length,
      itemBuilder: (context, index) {
        final tick = ticks[index];
        final displayRouteName =
            resolveRouteName?.call(tick.routeId, tick.routeName) ??
                tick.routeName;
        final cornerBuilder = SeasonalTheme.of(context)?.cardCornerBuilder;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RouteDetailScreen(
                    routeId: tick.routeId,
                  ),
                ),
              );
              // Call the callback when returning from route detail
              onRouteSelected?.call();
            },
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                if (cornerBuilder != null)
                  Positioned(
                    right: 4,
                    bottom: 2,
                    child: cornerBuilder(context, tick.routeId),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          displayRouteName,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatRelativeDate(tick.createdAt, l10n),
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      GradeChip(
                        grade: tick.routeGrade,
                        gradeColorHex: routeColors?[tick.routeId],
                        fontSize: 12,
                      ),
                      Text(
                        tick.wallSection,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (tick.topRopeSend) const SendBadge(lead: false),
                      if (tick.leadSend) SendBadge(flash: tick.isLeadFlash),
                    ],
                  ),
                  if (tick.notes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.notes} ${tick.notes}',
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ],
                ],
              ),
            ),
              ],
            ),
          ),
        );
      },
    );
  }
}
