import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remember/core/data/training_record.dart';
import 'package:remember/core/storage.dart';

abstract interface class TrainingRepository {
  Future<void> add(TrainingRecord record);
  List<TrainingRecord> lastN(int n);
}

class StorageTrainingRepository implements TrainingRepository {
  final Storage _storage;
  StorageTrainingRepository(this._storage);

  @override
  Future<void> add(TrainingRecord record) {
    return _storage.addRecord(record);
  }

  @override
  List<TrainingRecord> lastN(int n) {
    return _storage.lastN(n);
  }
}

final trainingRepositoryProvider = Provider<TrainingRepository>((ref) {
  final storage = ref.read(storageProvider);
  return StorageTrainingRepository(storage);
});
