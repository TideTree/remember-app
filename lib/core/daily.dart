import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remember/core/data/training_record.dart';
import 'package:remember/core/data/training_repository.dart';

class TodayProgress {
  final bool simon;
  final bool match;
  final bool nback;
  const TodayProgress({required this.simon, required this.match, required this.nback});
  bool get completed => simon && match && nback;
}

final todayProgressProvider = Provider<TodayProgress>((ref) {
  final repo = ref.watch(trainingRepositoryProvider);
  final now = DateTime.now();
  final todayKey = '${now.year}-${now.month}-${now.day}';
  final recent = repo.lastN(60);
  bool has(TrainingGame game) {
    for (final r in recent) {
      if (r.game != game) continue;
      final at = r.at;
      final key = '${at.year}-${at.month}-${at.day}';
      if (key == todayKey) return true;
    }
    return false;
  }

  return TodayProgress(
    simon: has(TrainingGame.simon),
    match: has(TrainingGame.match),
    nback: has(TrainingGame.nback),
  );
});
