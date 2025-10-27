import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Storage {
  final Box history;
  final Box settings;
  Storage({required this.history, required this.settings});

  Future<void> addHistory({
    required String game,
    required int score,
    required int level,
    int? durationMs,
    DateTime? at,
    Map<String, dynamic>? extra,
  }) async {
    await history.add({
      'game': game,
      'score': score,
      'level': level,
      'durationMs': durationMs,
      'at': (at ?? DateTime.now()).toIso8601String(),
      if (extra != null) 'extra': extra,
    });
  }

  List<Map> lastN(int n) {
    final total = history.length;
    final start = (total - n).clamp(0, total);
    final res = <Map>[];
    for (int i = total - 1; i >= start; i--) {
      final v = history.getAt(i);
      if (v is Map) res.add(v.cast<String, dynamic>());
    }
    return res;
  }
}

final storageProvider = Provider<Storage>((ref) {
  throw UnimplementedError('Storage must be provided in main');
});
