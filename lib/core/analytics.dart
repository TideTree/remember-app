import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:remember/core/storage.dart';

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
  final storage = ref.read(storageProvider);
  final items = storage.lastN(500);
  final now = DateTime.now();
  final map = <String, List<Map>>{};
  for (final m in items) {
    final at = DateTime.tryParse((m['at'] ?? '').toString());
    if (at == null) continue;
    final key = dayKey(at);
    map.putIfAbsent(key, () => []).add(m);
  }
  final out = <DailyStat>[];
  for (int i = 0; i < days; i++) {
    final d = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
    final key = dayKey(d);
    final list = map[key] ?? const [];
    int score = 0;
    int duration = 0;
    int levelSum = 0;
    int levelCnt = 0;
    bool simon = false, match = false, nback = false;
    for (final m in list) {
      score += (m['score'] as int? ?? 0);
      duration += (m['durationMs'] as int? ?? 0);
      final lv = (m['level'] as int?);
      if (lv != null) {
        levelSum += lv;
        levelCnt += 1;
      }
      final g = (m['game'] ?? '').toString();
      if (g == 'simon') simon = true;
      if (g == 'match') match = true;
      if (g == 'nback') nback = true;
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
  final items = ref.read(storageProvider).lastN(1000);
  int s = 0, m = 0, n = 0;
  for (final e in items) {
    final g = (e['game'] ?? '').toString();
    final sc = e['score'] as int? ?? 0;
    if (g == 'simon') s = sc > s ? sc : s;
    if (g == 'match') m = sc > m ? sc : m;
    if (g == 'nback') n = sc > n ? sc : n;
  }
  return BestScores(simon: s, match: m, nback: n);
}
