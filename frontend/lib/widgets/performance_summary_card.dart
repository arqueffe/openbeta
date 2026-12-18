import 'package:flutter/material.dart';

import '../generated/l10n/app_localizations.dart';
import '../models/profile_models.dart';
import '../models/route_models.dart';
import '../themes/seasonal_theme.dart';
import '../utils/grade_sorting.dart';
import 'send_badge.dart';

class PerformanceSummaryCard extends StatelessWidget {
  final List<UserTick> filteredTicks;
  final List<Project> filteredProjects;
  final List<Map<String, dynamic>> gradeDefinitions;

  const PerformanceSummaryCard({
    super.key,
    required this.filteredTicks,
    required this.filteredProjects,
    this.gradeDefinitions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final leadAttempts = filteredTicks
        .where((tick) => tick.leadAttempts > 0 || tick.leadSend)
        .length;
    final flashes = filteredTicks.where((tick) => tick.isLeadFlash).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.performanceSummary,
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth < 600
                ? constraints.maxWidth
                : (constraints.maxWidth - 16) / 2;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: width,
                  child: _styleCard(context, lead: true),
                ),
                SizedBox(
                  width: width,
                  child: _styleCard(context, lead: false),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            Tooltip(
              message: l10n.flashRateInfoDescription,
              triggerMode: TooltipTriggerMode.tap,
              child: Chip(
                avatar: const Icon(Icons.bolt, size: 18),
                label: Text(
                  '${l10n.leadFlash}: $flashes / $leadAttempts'
                  ' (${leadAttempts == 0 ? '-' : '${(100 * flashes / leadAttempts).toStringAsFixed(0)}%'})',
                ),
              ),
            ),
            Chip(
              avatar: const Icon(Icons.flag_outlined, size: 18),
              label: Text('${l10n.projectsTab}: ${filteredProjects.length}'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _styleCard(BuildContext context, {required bool lead}) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sends = filteredTicks
        .where((tick) => lead ? tick.leadSend : tick.topRopeSend)
        .toList();
    final attempts = sends.fold<int>(
      0,
      (sum, tick) => sum + (lead ? tick.leadAttempts : tick.topRopeAttempts),
    );
    final grades = sends.map((tick) => tick.routeGrade).toList()
      ..sort((a, b) => gradeOrderValue(a, gradeDefinitions: gradeDefinitions)
          .compareTo(gradeOrderValue(b, gradeDefinitions: gradeDefinitions)));
    final seasonal = SeasonalTheme.of(context);
    final palette = seasonal?.paletteFor(theme.brightness);
    final cornerBuilder = seasonal?.cardCornerBuilder;
    final color = lead ? Colors.green : Colors.blue;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: palette?.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: palette?.cardBorder ?? theme.colorScheme.outlineVariant,
          width: palette != null ? 1.3 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(lead ? SendBadge.leadIcon : SendBadge.topRopeIcon,
                    color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(lead ? l10n.lead : l10n.topRope,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${sends.length}',
                          style: theme.textTheme.headlineLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      Text(l10n.successfulRoutes,
                          style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                // Beside the total, so it can never cover the metrics.
                if (cornerBuilder != null) cornerBuilder(context, lead ? 1 : 0),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            _metric(
                context, l10n.hardestGrade, grades.isEmpty ? '-' : grades.last),
            const SizedBox(height: 12),
            _metric(
              context,
              l10n.averageAttempts,
              sends.isEmpty
                  ? '-'
                  : (attempts / sends.length).toStringAsFixed(1),
              description: lead
                  ? l10n.leadAverageAttemptsInfoDescription
                  : l10n.trAverageAttemptsInfoDescription,
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(BuildContext context, String label, String value,
      {String? description}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        if (description != null) ...[
          const SizedBox(width: 4),
          Tooltip(
            message: description,
            triggerMode: TooltipTriggerMode.tap,
            child: const Icon(Icons.info_outline, size: 18),
          ),
        ],
        const SizedBox(width: 12),
        Text(value,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
