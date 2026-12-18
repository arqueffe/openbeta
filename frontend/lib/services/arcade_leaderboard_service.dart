class ArcadeLeaderboardEntry {
  final int rank;
  final String name;
  final int gifts;
  final Duration time;
  final bool isMe;

  const ArcadeLeaderboardEntry({
    required this.rank,
    required this.name,
    required this.gifts,
    required this.time,
    this.isMe = false,
  });

  factory ArcadeLeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      ArcadeLeaderboardEntry(
        rank: json['rank'] as int,
        name: json['name'] as String,
        gifts: json['gifts'] as int,
        time: Duration(milliseconds: json['time_ms'] as int),
        isMe: json['is_me'] as bool? ?? false,
      );
}

class ArcadeLeaderboard {
  final List<ArcadeLeaderboardEntry> entries;

  /// The signed-in climber's best run, or null before their first summit.
  final ArcadeLeaderboardEntry? me;

  /// Number of climbers on the whole board, not just in [entries].
  final int total;

  const ArcadeLeaderboard({
    required this.entries,
    required this.me,
    required this.total,
  });

  factory ArcadeLeaderboard.fromJson(Map<String, dynamic> json) {
    final me = json['me'] as Map<String, dynamic>?;
    return ArcadeLeaderboard(
      entries: [
        for (final entry in json['entries'] as List)
          ArcadeLeaderboardEntry.fromJson(entry as Map<String, dynamic>),
      ],
      me: me == null
          ? null
          : ArcadeLeaderboardEntry.fromJson({...me, 'name': '', 'is_me': true}),
      total: json['total'] as int,
    );
  }

  /// Share of the other climbers ranked below the current one, 0 to 100.
  int? get percentBeaten {
    final mine = me;
    if (mine == null || total < 2) return null;
    return ((total - mine.rank) * 100 / (total - 1)).round();
  }
}

/// Kept free of web-only dependencies so the game runs in plain widget tests.
abstract interface class ArcadeLeaderboardService {
  bool get isSignedIn;

  Future<ArcadeLeaderboard> load();

  /// Reports a finished climb. The server only keeps each climber's best run.
  Future<ArcadeLeaderboard> submit({
    required int gifts,
    required Duration time,
  });
}
