import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remember/core/storage.dart';

class TodayProgress {
  final bool simon;
  final bool match;
  final bool nback;
  const TodayProgress({required this.simon, required this.match, required this.nback});
  bool get completed => simon && match && nback;
}

final todayProgressProvider = Provider<TodayProgress>((ref) {
  final storage = ref.watch(storageProvider);
  final now = DateTime.now();
  final todayKey = '${now.year}-${now.month}-${now.day}';
  final recent = storage.lastN(60);
  bool has(String game) {
    for (final m in recent) {
      if ((m['game'] ?? '') == game) {
        final atStr = m['at']?.toString();
        if (atStr == null) continue;
        final at = DateTime.tryParse(atStr);
        if (at == null) continue;
        final key = '${at.year}-${at.month}-${at.day}';
        if (key == todayKey) return true;
      }
    }
    return false;
  }

  return TodayProgress(
    simon: has('simon'),
    match: has('match'),
    nback: has('nback'),
  );
});
