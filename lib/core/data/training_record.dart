enum TrainingGame {
  simon,
  match,
  nback,
}

extension TrainingGameX on TrainingGame {
  String get id {
    return switch (this) {
      TrainingGame.simon => 'simon',
      TrainingGame.match => 'match',
      TrainingGame.nback => 'nback',
    };
  }

  String get displayName {
    return switch (this) {
      TrainingGame.simon => '颜色序列',
      TrainingGame.match => '卡片配对',
      TrainingGame.nback => 'N-back',
    };
  }

  static TrainingGame? tryParse(String? raw) {
    return switch (raw) {
      'simon' => TrainingGame.simon,
      'match' => TrainingGame.match,
      'nback' => TrainingGame.nback,
      _ => null,
    };
  }
}

class TrainingRecord {
  final TrainingGame game;
  final int score;
  final int level;
  final int? durationMs;
  final DateTime at;
  final Map<String, dynamic> extra;

  const TrainingRecord({
    required this.game,
    required this.score,
    required this.level,
    required this.durationMs,
    required this.at,
    required this.extra,
  });

  factory TrainingRecord.now({
    required TrainingGame game,
    required int score,
    required int level,
    int? durationMs,
    Map<String, dynamic>? extra,
  }) {
    return TrainingRecord(
      game: game,
      score: score,
      level: level,
      durationMs: durationMs,
      at: DateTime.now(),
      extra: Map<String, dynamic>.from(extra ?? const {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'game': game.id,
      'score': score,
      'level': level,
      'durationMs': durationMs,
      'at': at.toIso8601String(),
      if (extra.isNotEmpty) 'extra': extra,
    };
  }

  static TrainingRecord? tryFromMap(Object? raw) {
    if (raw is! Map) return null;

    final game = TrainingGameX.tryParse(raw['game']?.toString());
    if (game == null) return null;

    final score = _tryParseInt(raw['score']);
    final level = _tryParseInt(raw['level']);
    if (score == null || level == null) return null;

    final durationMs = _tryParseInt(raw['durationMs']);

    final atRaw = raw['at'];
    final at = atRaw is DateTime
        ? atRaw
        : DateTime.tryParse(atRaw?.toString() ?? '');
    if (at == null) return null;

    final extraRaw = raw['extra'];
    final extra = extraRaw is Map
        ? extraRaw.cast<String, dynamic>()
        : <String, dynamic>{};

    return TrainingRecord(
      game: game,
      score: score,
      level: level,
      durationMs: durationMs,
      at: at,
      extra: extra,
    );
  }

  static int? _tryParseInt(Object? raw) {
    if (raw is int) return raw;
    return int.tryParse(raw?.toString() ?? '');
  }
}
