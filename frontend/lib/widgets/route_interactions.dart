import 'package:flutter/material.dart';
import 'send_badge.dart';
import 'package:provider/provider.dart';
import '../generated/l10n/app_localizations.dart';
import '../models/profile_models.dart';
import '../models/route_models.dart' as models;
import '../providers/route_provider.dart';
import '../utils/app_semantic_colors.dart';
import '../widgets/route_interaction_dialogs.dart';
import '../widgets/route_interaction_feedback.dart';
import 'route_social_actions.dart';

class RouteInteractions extends StatefulWidget {
  final models.Route route;
  final bool compact;

  const RouteInteractions({
    super.key,
    required this.route,
    this.compact = false,
  });

  @override
  State<RouteInteractions> createState() => _RouteInteractionsState();
}

class _RouteInteractionsState extends State<RouteInteractions> {
  bool _isTicked = false;
  bool _isProject = false;
  UserTick? _tickData;

  @override
  void initState() {
    super.initState();
    _checkIfTicked();
    _checkIfProject();
  }

  // {id: 2, user_id: 1, route_id: 4, top_rope_send: 1, lead_send: 0, top_rope_attempts: 0, lead_attempts: 0, notes: , created_at: 2025-09-10 13:50:52, updated_at: 2025-09-10 13:50:52}

  void _checkIfTicked() async {
    if (!mounted) return;
    final routeProvider = context.read<RouteProvider>();
    final tickStatus = await routeProvider.getUserTickStatus(widget.route.id);
    final userTicks = tickStatus != null ? UserTick.fromJson(tickStatus) : null;
    if (mounted) {
      setState(() {
        _tickData = userTicks; // Store the tick data
        _isTicked =
            userTicks != null && (userTicks.topRopeSend || userTicks.leadSend);
        // Debug logging
        print('Debug - Route ${widget.route.id}:');
        print('  tickStatus: $tickStatus');
        print('  _isTicked: $_isTicked');
        print('  _tickData: $_tickData');
        if (userTicks != null) {
          print(
              '  top_rope_send: ${userTicks.topRopeSend} (${userTicks.topRopeSend.runtimeType})');
          print(
              '  lead_send: ${userTicks.leadSend} (${userTicks.leadSend.runtimeType})');
        }
      });
    }
  }

  void _checkIfProject() async {
    if (!mounted) return;
    final routeProvider = context.read<RouteProvider>();
    final projectsStatus = await routeProvider.getUserProjects();
    if (mounted) {
      setState(() {
        _isProject =
            projectsStatus.any((project) => project.routeId == widget.route.id);
      });
    }
  }

  // Helper methods to check send status
  bool _isTopRopeSent() {
    return _tickData != null && _tickData!.topRopeSend == true;
  }

  bool _isLeadSent() {
    return _tickData != null && _tickData!.leadSend == true;
  }

  @override
  void didUpdateWidget(RouteInteractions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.route.id != widget.route.id) {
      _checkIfTicked();
      _checkIfProject();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (widget.compact) {
      return _buildCompact(context, l10n);
    }

    return SizedBox(
      width: double.infinity,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.interactions,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              // Progress Tracking Section
              Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.trending_up,
                            size: 18,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.progressTracking,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _isLeadSent()
                                ? null
                                : () => _addAttemptOptimized(),
                            icon: Icon(
                              Icons.add_circle_outline,
                              size: 18,
                              color: _isLeadSent() ? Colors.grey : null,
                            ),
                            label: Text(
                              _isLeadSent()
                                  ? l10n.alreadySent
                                  : l10n.addAttempts,
                              style: TextStyle(
                                color: _isLeadSent() ? Colors.grey : null,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isLeadSent()
                                  ? Colors.grey.shade200
                                  : Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _toggleTopRopeSend(),
                            icon: Icon(
                              SendBadge.topRopeIcon,
                              color: _isTopRopeSent() ? Colors.green : null,
                              size: 18,
                            ),
                            label: Text(_isTopRopeSent()
                                ? l10n.topRopeSent
                                : l10n.topRope),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isTopRopeSent()
                                  ? Colors.green.shade50
                                  : Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _toggleLeadSend(),
                            icon: Icon(
                              SendBadge.leadIcon,
                              color: _isLeadSent() ? Colors.green : null,
                              size: 18,
                            ),
                            label:
                                Text(_isLeadSent() ? l10n.leadSent : l10n.lead),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isLeadSent()
                                  ? Colors.green.shade50
                                  : Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Social Actions Section
              Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 18,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.socialPlanning,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          RouteSocialActions(
                            key: ValueKey(widget.route.id),
                            route: widget.route,
                          ),
                          ElevatedButton.icon(
                            onPressed: (_isLeadSent() && !_isProject)
                                ? null
                                : () => _toggleProject(),
                            icon: Icon(
                              _isProject
                                  ? Icons.flag
                                  : (_isLeadSent()
                                      ? Icons.block
                                      : Icons.flag_outlined),
                              color: _isProject
                                  ? Colors.blue
                                  : (_isLeadSent() ? Colors.grey : null),
                              size: 18,
                            ),
                            label: Text(
                              _isProject
                                  ? l10n.project
                                  : (_isLeadSent()
                                      ? l10n.alreadySent
                                      : l10n.addProject),
                              style: TextStyle(
                                color: (_isLeadSent() && !_isProject)
                                    ? Colors.grey
                                    : null,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isProject
                                  ? Colors.blue.shade50
                                  : (_isLeadSent()
                                      ? Colors.grey.shade200
                                      : Theme.of(context)
                                          .colorScheme
                                          .primaryContainer),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Feedback Section
              Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 18,
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.feedbackReporting,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Theme.of(context).colorScheme.tertiary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _showNotesDialog(),
                            icon: const Icon(Icons.sticky_note_2_outlined,
                                size: 18),
                            label: Text(l10n.note),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _showGradeProposalDialog(),
                            icon: const Icon(Icons.grade, size: 18),
                            label: Text(l10n.suggestGrade),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _showWarningDialog(),
                            icon: const Icon(Icons.warning, size: 18),
                            label: Text(l10n.reportIssue),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange.shade50,
                              foregroundColor: Colors.orange.shade700,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Progress information - always show, even without activity
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.1)
                      : Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.05),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.3),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.analytics_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.yourProgress,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        // Attempts - Show separate counts if available
                        Column(
                          children: [
                            Icon(
                              Icons.repeat,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            // Show separate attempt counts if we have the data
                            if (_tickData != null)
                              Column(
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(SendBadge.topRopeIcon,
                                          size: 14, color: Colors.blue),
                                      const SizedBox(width: 2),
                                      Text(
                                        '${_tickData!.topRopeAttempts}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(SendBadge.leadIcon,
                                          size: 14, color: Colors.green),
                                      const SizedBox(width: 2),
                                      Text(
                                        '${_tickData!.leadAttempts}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Total: ${_tickData!.attempts}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              )
                            else
                              // Fallback to total attempts display
                              Text(
                                '${_tickData?.attempts ?? 0}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            Text(
                              l10n.attemptsLabel,
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        // Top Rope Status
                        Column(
                          children: [
                            Icon(
                              SendBadge.topRopeIcon,
                              color: _isTopRopeSent()
                                  ? Colors.green
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.topRopeLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _isTopRopeSent()
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: _isTopRopeSent()
                                    ? Colors.green
                                    : Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        // Lead Status
                        Column(
                          children: [
                            Icon(
                              SendBadge.leadIcon,
                              color: _isLeadSent()
                                  ? Colors.green
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.lead,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _isLeadSent()
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: _isLeadSent()
                                    ? Colors.green
                                    : Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                              ),
                            ),
                            if (_tickData?.isLeadFlash == true)
                              Text(
                                l10n.flashLabel,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    if ((_tickData?.notes ?? '').isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.sticky_note_2_outlined,
                              size: 16,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _tickData?.notes ?? '',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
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

  Widget _buildCompact(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final isLeadSent = _isLeadSent();
    final isTopRopeSent = _isTopRopeSent();
    final canToggleProject = !isLeadSent || _isProject;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _interactionSection(
          title: l10n.yourProgress,
          icon: SendBadge.leadIcon,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _CompactActionButton(
                  icon: SendBadge.leadIcon,
                  label: isLeadSent ? l10n.leadSent : l10n.lead,
                  isSelected: isLeadSent,
                  onPressed: _toggleLeadSend,
                ),
                _CompactActionButton(
                  icon: SendBadge.topRopeIcon,
                  label: isTopRopeSent ? l10n.topRopeSent : l10n.topRope,
                  isSelected: isTopRopeSent,
                  onPressed: _toggleTopRopeSend,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${l10n.attemptsLabel}: '
              '${l10n.lead} ${_tickData?.leadAttempts ?? 0} · '
              '${l10n.topRope} ${_tickData?.topRopeAttempts ?? 0}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: isLeadSent ? null : _addAttemptOptimized,
                  icon: const Icon(Icons.add_circle_outline),
                  label: Text(isLeadSent ? l10n.alreadySent : l10n.addAttempts),
                ),
                _CompactActionButton(
                  icon: _isProject ? Icons.flag : Icons.flag_outlined,
                  label: _isProject ? l10n.project : l10n.addProject,
                  isSelected: _isProject,
                  onPressed: canToggleProject ? _toggleProject : null,
                ),
                OutlinedButton.icon(
                  onPressed: _showNotesDialog,
                  icon: const Icon(Icons.sticky_note_2_outlined),
                  label: Text(l10n.note),
                ),
              ],
            ),
            if ((_tickData?.notes ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(_tickData!.notes, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
        const SizedBox(height: 16),
        _interactionSection(
          title: l10n.feedbackReporting,
          icon: Icons.feedback_outlined,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _showGradeProposalDialog,
                  icon: const Icon(Icons.grade_outlined),
                  label: Text(l10n.suggestGrade),
                ),
                OutlinedButton.icon(
                  onPressed: _showWarningDialog,
                  icon: const Icon(Icons.warning_amber_outlined),
                  label: Text(
                      '${l10n.reportIssue} (${widget.route.warningsCount})'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _interactionSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(title, style: theme.textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  // Optimized attempt tracking that doesn't reload the entire page
  Future<void> _addAttemptOptimized() async {
    final l10n = AppLocalizations.of(context);
    // Check if user has already lead sent this route
    if (_isLeadSent()) {
      if (mounted) {
        showRouteInteractionSuccess(
          context,
          l10n.cannotAddAttempts,
          backgroundColor: Colors.orange,
        );
      }
      return;
    }

    // Show dialog to select attempt type
    if (!mounted) return;

    final attemptType = await showAttemptTypeDialog(context, l10n);

    if (attemptType == null) return;
    if (!mounted) return;

    final routeProvider = context.read<RouteProvider>();
    try {
      final success = await routeProvider.addAttemptsOptimized(
          widget.route.id, 1,
          notes: '', attemptType: attemptType);
      if (!success) {
        if (mounted) {
          showRouteInteractionError(context, l10n.failedToAddAttempt);
        }
        return;
      }
      // Refresh only the tick data to get updated attempt count
      await _refreshTickData();
      if (mounted) {
        showRouteInteractionSuccess(context, l10n.attemptAdded);
      }
    } catch (_) {
      if (mounted) {
        showRouteInteractionError(context, l10n.failedToAddAttempt);
      }
    }
  }

  Future<void> _toggleTopRopeSend() async {
    final l10n = AppLocalizations.of(context);
    final routeProvider = context.read<RouteProvider>();

    if (_isTopRopeSent()) {
      // Remove the top rope send
      try {
        final success = await routeProvider.unmarkSendOptimized(
            widget.route.id, 'top_rope');
        if (!success) {
          if (mounted) {
            showRouteInteractionError(context, l10n.failedToRemoveTopRopeSend);
          }
          return;
        }
        await _refreshTickData();
        if (mounted) {
          showRouteInteractionSuccess(context, l10n.topRopeSendRemoved);
        }
      } catch (_) {
        if (mounted) {
          showRouteInteractionError(
            context,
            l10n.failedToRemoveTopRopeSend,
          );
        }
      }
    } else {
      // Add the send
      try {
        final success =
            await routeProvider.markSendOptimized(widget.route.id, 'top_rope');
        if (!success) {
          if (mounted) {
            showRouteInteractionError(context, l10n.failedToMarkTopRopeSend);
          }
          return;
        }
        await _refreshTickData();
        _checkIfProject();
        if (mounted) {
          showRouteInteractionSuccess(
            context,
            l10n.topRopeSendMarked,
            duration: const Duration(seconds: 4),
            actionLabel: l10n.undo,
            onAction: _undoTopRopeSend,
            showDurationProgress: true,
          );
        }
      } catch (_) {
        if (mounted) {
          showRouteInteractionError(
            context,
            l10n.failedToMarkTopRopeSend,
          );
        }
      }
    }
  }

  Future<void> _toggleLeadSend() async {
    final l10n = AppLocalizations.of(context);
    final routeProvider = context.read<RouteProvider>();

    if (_isLeadSent()) {
      // Remove the lead send
      try {
        final success =
            await routeProvider.unmarkSendOptimized(widget.route.id, 'lead');
        if (!success) {
          if (mounted) {
            showRouteInteractionError(context, l10n.failedToRemoveLeadSend);
          }
          return;
        }
        await _refreshTickData();
        _checkIfProject(); // Also check project status as it may have changed
        if (mounted) {
          showRouteInteractionSuccess(context, l10n.leadSendRemoved);
        }
      } catch (_) {
        if (mounted) {
          showRouteInteractionError(
            context,
            l10n.failedToRemoveLeadSend,
          );
        }
      }
    } else {
      // Add the send
      try {
        final success =
            await routeProvider.markSendOptimized(widget.route.id, 'lead');
        if (!success) {
          if (mounted) {
            showRouteInteractionError(context, l10n.failedToMarkLeadSend);
          }
          return;
        }
        await _refreshTickData();
        _checkIfProject(); // Also check project status as it may have changed
        if (mounted) {
          showRouteInteractionSuccess(
            context,
            l10n.leadSendMarked,
            duration: const Duration(seconds: 4),
            actionLabel: l10n.undo,
            onAction: _undoLeadSend,
            showDurationProgress: true,
          );
        }
      } catch (_) {
        if (mounted) {
          showRouteInteractionError(
            context,
            l10n.failedToMarkLeadSend,
          );
        }
      }
    }
  }

  Future<void> _undoTopRopeSend() async {
    final l10n = AppLocalizations.of(context);
    final routeProvider = context.read<RouteProvider>();

    try {
      final success =
          await routeProvider.unmarkSendOptimized(widget.route.id, 'top_rope');
      if (!success) {
        if (mounted) {
          showRouteInteractionError(context, l10n.failedToRemoveTopRopeSend);
        }
        return;
      }

      await _refreshTickData();
      if (mounted) {
        showRouteInteractionSuccess(context, l10n.topRopeSendRemoved);
      }
    } catch (_) {
      if (mounted) {
        showRouteInteractionError(context, l10n.failedToRemoveTopRopeSend);
      }
    }
  }

  Future<void> _undoLeadSend() async {
    final l10n = AppLocalizations.of(context);
    final routeProvider = context.read<RouteProvider>();

    try {
      final success =
          await routeProvider.unmarkSendOptimized(widget.route.id, 'lead');
      if (!success) {
        if (mounted) {
          showRouteInteractionError(context, l10n.failedToRemoveLeadSend);
        }
        return;
      }

      await _refreshTickData();
      _checkIfProject();
      if (mounted) {
        showRouteInteractionSuccess(context, l10n.leadSendRemoved);
      }
    } catch (_) {
      if (mounted) {
        showRouteInteractionError(context, l10n.failedToRemoveLeadSend);
      }
    }
  }

  // Optimized method to refresh only tick data without full page reload
  Future<void> _refreshTickData() async {
    if (!mounted) return;
    final routeProvider = context.read<RouteProvider>();
    try {
      final tickStatus = await routeProvider.getUserTickStatus(widget.route.id);
      final userTicks =
          tickStatus != null ? UserTick.fromJson(tickStatus) : null;
      if (mounted) {
        setState(() {
          _tickData = userTicks;
          _isTicked = userTicks != null &&
              (userTicks.topRopeSend || userTicks.leadSend);
        });
      }
    } catch (e) {
      // Silently fail to avoid disrupting user experience
      print('Failed to refresh tick data: $e');
    }
  }

  Future<void> _toggleProject() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final routeProvider = context.read<RouteProvider>();

    bool success;
    if (_isProject) {
      success = await routeProvider.removeProjectOptimized(widget.route.id);
    } else {
      // Check if user has already lead sent this route
      if (_tickData != null && _tickData!.leadSend) {
        if (mounted) {
          showRouteInteractionSuccess(
            context,
            l10n.cannotMarkSentRoutesAsProjects,
            backgroundColor: context.semanticColors.warningContainer,
          );
        }
        return;
      }
      success = await routeProvider.addProjectOptimized(widget.route.id);
    }

    if (!mounted) return; // Check if widget is still mounted

    if (success) {
      _checkIfProject();
      showRouteInteractionSuccess(
        context,
        _isProject ? l10n.projectRemoved : l10n.routeAddedToProjects,
      );
    } else {
      showRouteInteractionError(
          context, '${l10n.error}: ${routeProvider.error}');
    }
  }

  Future<void> _showNotesDialog() async {
    final l10n = AppLocalizations.of(context);
    final notes = await showRouteNotesDialog(
      context,
      l10n: l10n,
      routeDisplayName: widget.route.displayName(unnamedFallback: l10n.unnamed),
      initialNotes: _tickData?.notes ?? '',
    );

    if (notes == null) {
      return;
    }

    await _updateNotes(notes);
  }

  Future<void> _updateNotes(String notes) async {
    final l10n = AppLocalizations.of(context);
    final routeProvider = Provider.of<RouteProvider>(context, listen: false);

    final success =
        await routeProvider.updateRouteNotes(widget.route.id, notes);

    if (!mounted) return;

    if (success) {
      await _refreshTickData();
      if (!mounted) return;
      showRouteInteractionSuccess(
        context,
        notes.isEmpty ? 'Note removed' : 'Note saved',
        backgroundColor: context.semanticColors.successContainer,
      );
    } else {
      showRouteInteractionError(
          context, '${l10n.error}: ${routeProvider.error}');
    }
  }

  Future<void> _showGradeProposalDialog() async {
    final l10n = AppLocalizations.of(context);
    try {
      final routeProvider = context.read<RouteProvider>();

      // Ensure grade definitions are loaded
      if (routeProvider.gradeDefinitions.isEmpty) {
        await routeProvider.loadGradeDefinitions();
      }

      // Check if user already has a proposal for this route
      final existingProposal = await routeProvider.getUserGradeProposal(
        widget.route.id,
      );

      // Debug logging
      print('Debug - Grade Proposal:');
      print('  existingProposal: $existingProposal');
      print('  existingProposal type: ${existingProposal.runtimeType}');
      if (existingProposal != null) {
        print('  proposedGrade: ${existingProposal.proposedGrade}');
        print('  reasoning: ${existingProposal.reasoning}');
      }

      // Get grades from route provider, sorted by difficulty order
      List<String> grades = [];

      if (routeProvider.gradeDefinitions.isNotEmpty) {
        grades = routeProvider.gradeDefinitions
            .where((gradeDefinition) => gradeDefinition['grade'] != null)
            .map((gradeDefinition) => gradeDefinition['grade'] as String)
            .toList()
          ..sort((a, b) {
            try {
              final aOrder = routeProvider.gradeDefinitions.firstWhere(
                    (g) => g['grade'] == a,
                  )['difficulty_order'] as int? ??
                  0;
              final bOrder = routeProvider.gradeDefinitions.firstWhere(
                    (g) => g['grade'] == b,
                  )['difficulty_order'] as int? ??
                  0;
              return aOrder.compareTo(bOrder);
            } catch (e) {
              // If there's any error in sorting, just compare strings
              return a.compareTo(b);
            }
          });
      }

      // If no grades from definitions, use the grades from route provider
      if (grades.isEmpty && routeProvider.grades.isNotEmpty) {
        grades = List.from(routeProvider.grades)..sort();
      }

      // Check if we have any valid grades
      if (grades.isEmpty) {
        if (mounted) {
          showRouteInteractionError(
            context,
            '${l10n.unableToLoadGrades} ${l10n.gradeDefinitions}: ${routeProvider.gradeDefinitions.length}, ${l10n.gradesList}: ${routeProvider.grades.length}',
          );
        }
        return;
      }

      // Set selected grade, ensuring it exists in the grades list
      String? selectedGrade = existingProposal?.proposedGrade;
      if (!grades.contains(selectedGrade)) {
        // If the existing grade is not in our list, don't pre-select it
        selectedGrade = null;
      }

      final reasoningController = TextEditingController(
        text: existingProposal?.reasoning ?? '',
      );

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setState) {
            final l10n = AppLocalizations.of(context);
            return AlertDialog(
              title: Text(
                existingProposal != null
                    ? l10n.updateGradeProposal
                    : l10n.proposeGrade,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (existingProposal != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info,
                            color: Colors.blue.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              selectedGrade != null
                                  ? '${l10n.youAlreadyProposed} "${existingProposal.proposedGrade}". ${l10n.changeYourGradeAndUpdateReasoningBelow}'
                                  : '${l10n.youHadAPreviousProposalThatIsNoLongerValid} ${l10n.pleaseSelectANewGrade}.',
                              style: TextStyle(
                                color: Colors.blue.shade700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: l10n.proposedGrade,
                      border: const OutlineInputBorder(),
                      helperText: existingProposal != null
                          ? l10n.changeProposedGrade
                          : l10n.selectGradeToPropose,
                    ),
                    initialValue: selectedGrade,
                    items: grades
                        .map(
                          (grade) => DropdownMenuItem(
                            value: grade,
                            child: Text(grade),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedGrade = value;
                      });
                    },
                    isExpanded: true,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: reasoningController,
                    decoration: InputDecoration(
                      labelText: l10n.reasoningOptional,
                      border: const OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: selectedGrade == null
                      ? null
                      : () {
                          Navigator.pop(context);
                          _proposeGrade(
                            selectedGrade!,
                            reasoningController.text.trim().isEmpty
                                ? null
                                : reasoningController.text.trim(),
                          );
                        },
                  child: Text(
                    existingProposal != null ? l10n.update : l10n.propose,
                  ),
                ),
              ],
            );
          },
        ),
      );
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        showRouteInteractionError(
          context,
          '${l10n.errorLoadingGradeProposalDialog}: $e',
        );
      }
    }
  }

  Future<void> _proposeGrade(String proposedGrade, String? reasoning) async {
    final l10n = AppLocalizations.of(context);
    final routeProvider = context.read<RouteProvider>();
    final success = await routeProvider.proposeGradeOptimized(
      widget.route.id,
      proposedGrade,
      reasoning,
    );

    if (!mounted) return; // Check if widget is still mounted

    if (success) {
      showRouteInteractionSuccess(context, l10n.gradeProposalUpdated);
    } else {
      showRouteInteractionError(
          context, '${l10n.error}: ${routeProvider.error}');
    }
  }

  Future<void> _showWarningDialog() async {
    final l10n = AppLocalizations.of(context);
    final warningInput = await showRouteWarningDialog(context, l10n);
    if (warningInput == null) {
      return;
    }

    await _addWarning(warningInput.warningType, warningInput.description);
  }

  Future<void> _addWarning(String warningType, String description) async {
    final l10n = AppLocalizations.of(context);
    final routeProvider = context.read<RouteProvider>();
    final success = await routeProvider.addWarningOptimized(
      widget.route.id,
      warningType,
      description,
    );

    if (!mounted) return; // Check if widget is still mounted

    if (success) {
      showRouteInteractionSuccess(context, l10n.issueReported);
    } else {
      showRouteInteractionError(
          context, '${l10n.error}: ${routeProvider.error}');
    }
  }
}

class _CompactActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback? onPressed;

  const _CompactActionButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurfaceVariant,
        backgroundColor:
            isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
    );
  }
}
