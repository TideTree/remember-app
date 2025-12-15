import 'package:flutter_test/flutter_test.dart';
import 'package:remember/core/analytics.dart';
import 'package:remember/core/data/training_record.dart';

void main() {
  group('analytics pure functions', () {
    test('buildDailyStatsFromRecords aggregates by day', () {
      final now = DateTime(2025, 12, 15, 10, 0);
      final items = <TrainingRecord>[
        TrainingRecord(
          game: TrainingGame.simon,
          score: 10,
          level: 1,
          durationMs: 1000,
          at: DateTime(2025, 12, 15, 9, 0),
          extra: const {},
        ),
        TrainingRecord(
          game: TrainingGame.match,
          score: 20,
          level: 2,
          durationMs: 2000,
          at: DateTime(2025, 12, 15, 9, 30),
          extra: const {},
        ),
        TrainingRecord(
          game: TrainingGame.nback,
          score: 5,
          level: 2,
          durationMs: null,
          at: DateTime(2025, 12, 14, 18, 0),
          extra: const {},
        ),
      ];

      final stats = buildDailyStatsFromRecords(items, 2, now: now);
      expect(stats.length, 2);

      final day0 = stats[0]; // 12/15
      expect(day0.day.year, 2025);
      expect(day0.day.month, 12);
      expect(day0.day.day, 15);
      expect(day0.score, 30);
      expect(day0.durationMs, 3000);
      expect(day0.simonDone, true);
      expect(day0.matchDone, true);
      expect(day0.nbackDone, false);

      final day1 = stats[1]; // 12/14
      expect(day1.day.day, 14);
      expect(day1.score, 5);
      expect(day1.durationMs, 0);
      expect(day1.nbackDone, true);
    });

    test('computeStreakFromStats counts current and best streak', () {
      final stats = <DailyStat>[
        DailyStat(
          day: DateTime(2025, 12, 15),
          score: 0,
          durationMs: 0,
          avgLevel: 0,
          simonDone: true,
          matchDone: true,
          nbackDone: true,
        ),
        DailyStat(
          day: DateTime(2025, 12, 14),
          score: 0,
          durationMs: 0,
          avgLevel: 0,
          simonDone: true,
          matchDone: true,
          nbackDone: true,
        ),
        DailyStat(
          day: DateTime(2025, 12, 13),
          score: 0,
          durationMs: 0,
          avgLevel: 0,
          simonDone: false,
          matchDone: true,
          nbackDone: true,
        ),
        DailyStat(
          day: DateTime(2025, 12, 12),
          score: 0,
          durationMs: 0,
          avgLevel: 0,
          simonDone: true,
          matchDone: true,
          nbackDone: true,
        ),
      ];

      final streak = computeStreakFromStats(stats);
      expect(streak.current, 2);
      expect(streak.best, 2);
    });

    test('computeBestScoresFromRecords picks per-game max', () {
      final items = <TrainingRecord>[
        TrainingRecord(
          game: TrainingGame.simon,
          score: 10,
          level: 1,
          durationMs: null,
          at: DateTime(2025, 12, 15, 9, 0),
          extra: const {},
        ),
        TrainingRecord(
          game: TrainingGame.simon,
          score: 25,
          level: 2,
          durationMs: null,
          at: DateTime(2025, 12, 15, 10, 0),
          extra: const {},
        ),
        TrainingRecord(
          game: TrainingGame.match,
          score: 7,
          level: 1,
          durationMs: null,
          at: DateTime(2025, 12, 15, 11, 0),
          extra: const {},
        ),
        TrainingRecord(
          game: TrainingGame.nback,
          score: 3,
          level: 2,
          durationMs: null,
          at: DateTime(2025, 12, 15, 12, 0),
          extra: const {},
        ),
      ];

      final best = computeBestScoresFromRecords(items);
      expect(best.simon, 25);
      expect(best.match, 7);
      expect(best.nback, 3);
    });
  });
}
