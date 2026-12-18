import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../generated/l10n/app_localizations.dart';
import '../models/route_models.dart' as models;
import '../providers/route_provider.dart';
import 'route_interaction_dialogs.dart';
import 'route_interaction_feedback.dart';

class RouteSocialActions extends StatefulWidget {
  final models.Route route;

  const RouteSocialActions({super.key, required this.route});

  @override
  State<RouteSocialActions> createState() => _RouteSocialActionsState();
}

class _RouteSocialActionsState extends State<RouteSocialActions> {
  bool _isLiked = false;
  bool _likePending = false;
  late int _likesCount;
  int _likeRevision = 0;

  @override
  void initState() {
    super.initState();
    _likesCount = widget.route.likesCount;
    _loadLikeStatus();
  }

  Future<void> _loadLikeStatus() async {
    final revision = _likeRevision;
    final isLiked =
        await context.read<RouteProvider>().getUserLikeStatus(widget.route.id);
    if (mounted && revision == _likeRevision) {
      setState(() => _isLiked = isLiked);
    }
  }

  @override
  void didUpdateWidget(RouteSocialActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.route.id != widget.route.id) {
      _likeRevision++;
      _isLiked = false;
      _likePending = false;
      _loadLikeStatus();
    }
    if (oldWidget.route.id != widget.route.id ||
        oldWidget.route.likesCount != widget.route.likesCount) {
      _likesCount = widget.route.likesCount;
    }
  }

  Future<void> _toggleLike() async {
    if (_likePending) return;
    final l10n = AppLocalizations.of(context);
    final provider = context.read<RouteProvider>();
    final routeId = widget.route.id;
    final wasLiked = _isLiked;
    final previousLikesCount = _likesCount;
    _likeRevision++;
    setState(() => _likePending = true);
    final success = await provider.toggleLikeOptimized(routeId);
    if (!mounted || widget.route.id != routeId) return;
    setState(() {
      _likePending = false;
      if (success) {
        _isLiked = !wasLiked;
        _likesCount = wasLiked
            ? (previousLikesCount > 0 ? previousLikesCount - 1 : 0)
            : previousLikesCount + 1;
      }
    });
    if (success) {
      showRouteInteractionSuccess(
          context, _isLiked ? l10n.routeLiked : l10n.routeUnliked);
    } else {
      showRouteInteractionError(context, '${l10n.error}: ${provider.error}');
    }
  }

  Future<void> _comment() async {
    final l10n = AppLocalizations.of(context);
    final provider = context.read<RouteProvider>();
    final routeId = widget.route.id;
    final comment = await showRouteCommentDialog(context, l10n);
    if (!mounted ||
        widget.route.id != routeId ||
        comment == null ||
        comment.isEmpty) return;
    final success = await provider.addCommentOptimized(routeId, comment);
    if (!mounted || widget.route.id != routeId) return;
    if (success) {
      showRouteInteractionSuccess(context, l10n.commentAdded);
    } else {
      showRouteInteractionError(context, '${l10n.error}: ${provider.error}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Tooltip(
          message: _isLiked ? l10n.liked : l10n.like,
          child: Semantics(
            toggled: _isLiked,
            child: OutlinedButton.icon(
              onPressed: _likePending ? null : _toggleLike,
              icon: Icon(_isLiked ? Icons.favorite : Icons.favorite_border),
              label: Text('$_likesCount'),
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    _isLiked ? scheme.error : scheme.onSurfaceVariant,
                backgroundColor: _isLiked
                    ? scheme.errorContainer
                    : scheme.surfaceContainerLow,
                side: BorderSide(
                  color: _isLiked ? scheme.error : scheme.outline,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                minimumSize: const Size(48, 48),
              ),
            ),
          ),
        ),
        Tooltip(
          message: l10n.comment,
          child: OutlinedButton.icon(
            onPressed: _comment,
            icon: const Icon(Icons.comment_outlined),
            label: Text('${widget.route.commentsCount}'),
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.onSurfaceVariant,
              backgroundColor: scheme.surfaceContainerLow,
              side: BorderSide(color: scheme.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              minimumSize: const Size(48, 48),
            ),
          ),
        ),
      ],
    );
  }
}
