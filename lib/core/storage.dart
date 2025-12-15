import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:remember/core/data/training_record.dart';

/// 统一的存储接口：训练记录强类型化 + 设置键值对。
class Storage {
  final Box history;
  final Box settings;
  Storage({required this.history, required this.settings});

  Future<void> addRecord(TrainingRecord record) async {
    await history.add(record.toMap());
  }

  /// 返回最近 n 条训练记录（已按时间倒序读取）。
  List<TrainingRecord> lastN(int n) {
    final total = history.length;
    final start = (total - n).clamp(0, total);
    final res = <TrainingRecord>[];
    for (int i = total - 1; i >= start; i--) {
      final v = history.getAt(i);
      final r = TrainingRecord.tryFromMap(v);
      if (r != null) res.add(r);
    }
    return res;
  }

  T? getSetting<T>(String key) {
    final value = settings.get(key);
    if (value is T) return value;
    return null;
  }

  Future<void> setSetting<T>(String key, T value) async {
    await settings.put(key, value);
  }

  Future<void> deleteSetting(String key) async {
    await settings.delete(key);
  }
}

final storageProvider = Provider<Storage>((ref) {
  throw UnimplementedError('Storage must be provided in main');
});
