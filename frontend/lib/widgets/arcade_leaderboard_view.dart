import 'package:flutter/material.dart';

import '../services/arcade_leaderboard_service.dart';

const _gold = Color(0xFFFFD166);
const _ice = Color(0xFF7DD3FC);
const _text = Color(0xFFF2FAFF);
const _muted = Color(0xFFC3DDF0);

String formatClimbTime(Duration time) =>
    '${time.inMinutes}:${(time.inSeconds % 60).toString().padLeft(2, '0')}';

/// One-paragraph answer to "how did I do compared to everybody else?".
class ArcadeRankSummary extends StatelessWidget {
  final ArcadeLeaderboard board;

  const ArcadeRankSummary({super.key, required this.board});

  @override
  Widget build(BuildContext context) {
    final me = board.me;
    if (me == null) {
      return const Text(
        'Reach the summit to get on the board!',
        textAlign: TextAlign.center,
        style: TextStyle(color: _muted),
      );
    }
    final beaten = board.percentBeaten;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '#${me.rank} of ${board.total}',
          style: const TextStyle(
            color: _gold,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          beaten == null
              ? 'First climber on the board!'
              : 'Ahead of $beaten% of the other climbers',
          textAlign: TextAlign.center,
          style: const TextStyle(color: _text, fontWeight: FontWeight.w600),
        ),
        Text(
          'Your best: ${me.gifts} gifts in ${formatClimbTime(me.time)}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: _muted, fontSize: 13),
        ),
      ],
    );
  }
}

Future<void> showArcadeLeaderboard(
  BuildContext context,
  ArcadeLeaderboardService service,
) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFF0F2A47),
      builder: (_) => SafeArea(child: _LeaderboardSheet(service: service)),
    );

class _LeaderboardSheet extends StatefulWidget {
  final ArcadeLeaderboardService service;

  const _LeaderboardSheet({required this.service});

  @override
  State<_LeaderboardSheet> createState() => _LeaderboardSheetState();
}

class _LeaderboardSheetState extends State<_LeaderboardSheet> {
  late Future<ArcadeLeaderboard> _board = widget.service.load();

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            const Text(
              'Gift leaderboard',
              style: TextStyle(
                color: _text,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: FutureBuilder(
                future: _board,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(
                        child: CircularProgressIndicator(color: _ice));
                  }
                  final board = snapshot.data;
                  if (board == null) return _buildError();
                  return _buildBoard(board);
                },
              ),
            ),
          ],
        ),
      );

  Widget _buildError() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Couldn't load the leaderboard.",
              style: TextStyle(color: _muted),
            ),
            TextButton(
              onPressed: () => setState(() => _board = widget.service.load()),
              child: const Text('Try again', style: TextStyle(color: _ice)),
            ),
          ],
        ),
      );

  Widget _buildBoard(ArcadeLeaderboard board) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          ArcadeRankSummary(board: board),
          const SizedBox(height: 14),
          for (final entry in board.entries) _buildRow(entry),
        ],
      );

  Widget _buildRow(ArcadeLeaderboardEntry entry) {
    final medal = switch (entry.rank) {
      1 => _gold,
      2 => const Color(0xFFD5DEE7),
      3 => const Color(0xFFE0A070),
      _ => _muted,
    };
    final weight = entry.isMe ? FontWeight.w900 : FontWeight.w600;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: entry.isMe ? 0.16 : 0.06),
        borderRadius: BorderRadius.circular(12),
        border: entry.isMe ? Border.all(color: _ice, width: 1.5) : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              '#${entry.rank}',
              style: TextStyle(color: medal, fontWeight: FontWeight.w900),
            ),
          ),
          Expanded(
            child: Text(
              entry.isMe ? '${entry.name} (you)' : entry.name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: _text, fontWeight: weight),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatClimbTime(entry.time),
            style: const TextStyle(color: _muted, fontSize: 13),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.card_giftcard_rounded, color: _gold, size: 18),
          const SizedBox(width: 4),
          Text(
            '${entry.gifts}',
            style: TextStyle(color: _gold, fontWeight: weight),
          ),
        ],
      ),
    );
  }
}
