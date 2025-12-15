import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:remember/core/data/training_record.dart';
import 'package:remember/core/data/training_repository.dart';

class DailyStat {
  final DateTime day;
  final int score;
  final int durationMs;
  final double avgLevel;
  final bool simonDone;
  final bool matchDone;
  final bool nbackDone;
  const DailyStat({
    required this.day,
    required this.score,
    required this.durationMs,
    required this.avgLevel,
    required this.simonDone,
    required this.matchDone,
    required this.nbackDone,
  });
}

String dayKey(DateTime d) => DateFormat('yyyy-MM-dd').format(DateTime(d.year, d.month, d.day));

List<DailyStat> buildDailyStats(WidgetRef ref, int days) {
  final repo = ref.read(trainingRepositoryProvider);
  final items = repo.lastN(500);
  return buildDailyStatsFromRecords(items, days, now: DateTime.now());
}

List<DailyStat> buildDailyStatsFromRecords(
  List<TrainingRecord> items,
  int days, {
  required DateTime now,
}) {
  final out = <DailyStat>[];
  for (int i = 0; i < days; i++) {
    final d = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
    final records = items.where((r) => dayKey(r.at) == dayKey(d)).toList();
    int score = 0;
    int duration = 0;
    int levelSum = 0;
    int levelCnt = 0;
    bool simon = false, match = false, nback = false;
    for (final r in records) {
      score += r.score;
      duration += r.durationMs ?? 0;
      levelSum += r.level;
      levelCnt += 1;
      if (r.game == TrainingGame.simon) simon = true;
      if (r.game == TrainingGame.match) match = true;
      if (r.game == TrainingGame.nback) nback = true;
    }
    final avgLevel = levelCnt == 0 ? 0.0 : levelSum / levelCnt;
    out.add(DailyStat(
      day: d,
      score: score,
      durationMs: duration,
      avgLevel: avgLevel,
      simonDone: simon,
      matchDone: match,
      nbackDone: nback,
    ));
  }
  return out;
}

class StreakInfo {
  final int current;
  final int best;
  const StreakInfo({required this.current, required this.best});
}

StreakInfo computeStreak(WidgetRef ref, int lookbackDays) {
  final stats = buildDailyStats(ref, lookbackDays);
  return computeStreakFromStats(stats);
}

StreakInfo computeStreakFromStats(List<DailyStat> stats) {
  int current = 0;
  for (final s in stats) {
    if (s.simonDone && s.matchDone && s.nbackDone) {
      current += 1;
    } else {
      break;
    }
  }
  int best = 0, run = 0;
  for (final s in stats.reversed) {
    if (s.simonDone && s.matchDone && s.nbackDone) {
      run += 1;
      if (run > best) best = run;
    } else {
      run = 0;
    }
  }
  return StreakInfo(current: current, best: best);
}

class BestScores {
  final int simon;
  final int match;
  final int nback;
  const BestScores({required this.simon, required this.match, required this.nback});
}

BestScores computeBestScores(WidgetRef ref) {
  final items = ref.read(trainingRepositoryProvider).lastN(1000);
  return computeBestScoresFromRecords(items);
}

BestScores computeBestScoresFromRecords(List<TrainingRecord> items) {
  int s = 0, m = 0, n = 0;
  for (final e in items) {
    final g = e.game;
    final sc = e.score;
    if (g == TrainingGame.simon) s = sc > s ? sc : s;
    if (g == TrainingGame.match) m = sc > m ? sc : m;
    if (g == TrainingGame.nback) n = sc > n ? sc : n;
  }
  return BestScores(simon: s, match: m, nback: n);
}
