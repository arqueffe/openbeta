import 'package:flutter/material.dart';

import '../generated/l10n/app_localizations.dart';

class SendBadge extends StatelessWidget {
  static const leadIcon = Icons.trending_up;
  static const topRopeIcon = Icons.vertical_align_top;

  final bool lead;
  final bool flash;

  const SendBadge({super.key, this.lead = true, this.flash = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = lead ? Colors.green : Colors.blue;
    final label = lead ? l10n.leadSent : l10n.topRopeSent;

    return Tooltip(
      message: flash ? '$label · ${l10n.flashLabel}' : label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(lead ? leadIcon : topRopeIcon, color: color, size: 18),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            if (flash)
              Icon(Icons.bolt, color: Colors.orange.shade800, size: 16),
          ],
        ),
      ),
    );
  }
}
