import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:remember/core/storage.dart';
import 'package:remember/features/settings/settings_controller.dart';

class _FakeStorage implements Storage {
  _FakeStorage({Map<String, dynamic>? initialSettings})
      : _settings = Map<String, dynamic>.from(initialSettings ?? {});

  final Map<String, dynamic> _settings;
  final List<Map<String, dynamic>> _history = [];
  final List<String> deletedSettingKeys = [];

  @override
  Box get history => throw UnimplementedError();

  @override
  Box get settings => throw UnimplementedError();

  Map<String, dynamic> get settingsSnapshot => Map.unmodifiable(_settings);

  @override
  Future<void> addHistory({
    required String game,
    required int score,
    required int level,
    int? durationMs,
    DateTime? at,
    Map<String, dynamic>? extra,
  }) async {
    _history.add({
      'game': game,
      'score': score,
      'level': level,
      'durationMs': durationMs,
      'at': (at ?? DateTime.now()).toIso8601String(),
      if (extra != null) 'extra': extra,
    });
  }

  @override
  List<Map> lastN(int n) {
    final start = (_history.length - n).clamp(0, _history.length);
    return _history.sublist(start).reversed.map((e) => e).toList();
  }

  @override
  T? getSetting<T>(String key) {
    final value = _settings[key];
    if (value is T) return value;
    return null;
  }

  @override
  Future<void> setSetting<T>(String key, T value) async {
    _settings[key] = value;
  }

  @override
  Future<void> deleteSetting(String key) async {
    _settings.remove(key);
    deletedSettingKeys.add(key);
  }
}

void main() {
  ProviderContainer createContainer(_FakeStorage storage) {
    final container = ProviderContainer(
      overrides: [storageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('SettingsController', () {
    test('initial state falls back to defaults when storage is empty', () {
      final storage = _FakeStorage();
      final container = createContainer(storage);

      final state = container.read(settingsControllerProvider);

      expect(state.soundEnabled, isTrue);
      expect(state.colorBlindFriendly, isFalse);
      expect(state.reminderEnabled, isFalse);
      expect(state.reminderTime, isNull);
    });

    test('initial state parses persisted values and cleans invalid reminder', () {
      final storage = _FakeStorage(initialSettings: {
        'soundEnabled': false,
        'colorBlindFriendly': true,
        'reminderEnabled': false,
        'reminderTime': '08:30',
      });
      final container = createContainer(storage);

      final state = container.read(settingsControllerProvider);

      expect(state.soundEnabled, isFalse);
      expect(state.colorBlindFriendly, isTrue);
      expect(state.reminderEnabled, isFalse);
      expect(state.reminderTime, isNull,
          reason:
              'Reminder time should be cleared when reminder is disabled on launch');
    });

    test('setSoundEnabled persists to storage', () async {
      final storage = _FakeStorage();
      final container = createContainer(storage);
      final controller =
          container.read(settingsControllerProvider.notifier);

      await controller.setSoundEnabled(false);

      expect(container.read(settingsControllerProvider).soundEnabled, isFalse);
      expect(storage.settingsSnapshot['soundEnabled'], isFalse);
    });

    test('setColorBlindFriendly persists to storage', () async {
      final storage = _FakeStorage();
      final container = createContainer(storage);
      final controller =
          container.read(settingsControllerProvider.notifier);

      await controller.setColorBlindFriendly(true);

      expect(container.read(settingsControllerProvider).colorBlindFriendly,
          isTrue);
      expect(storage.settingsSnapshot['colorBlindFriendly'], isTrue);
    });

    test('enabling reminders assigns default time when absent', () async {
      final storage = _FakeStorage();
      final container = createContainer(storage);
      final controller =
          container.read(settingsControllerProvider.notifier);

      await controller.setReminderEnabled(true);

      final state = container.read(settingsControllerProvider);
      expect(state.reminderEnabled, isTrue);
      expect(state.reminderTime, const TimeOfDay(hour: 20, minute: 0));
      expect(storage.settingsSnapshot['reminderEnabled'], isTrue);
      expect(storage.settingsSnapshot['reminderTime'], '20:00');
    });

    test('setReminderTime enables reminders and persists time', () async {
      final storage = _FakeStorage();
      final container = createContainer(storage);
      final controller =
          container.read(settingsControllerProvider.notifier);

      const newTime = TimeOfDay(hour: 9, minute: 45);
      await controller.setReminderTime(newTime);

      final state = container.read(settingsControllerProvider);
      expect(state.reminderEnabled, isTrue);
      expect(state.reminderTime, newTime);
      expect(storage.settingsSnapshot['reminderEnabled'], isTrue);
      expect(storage.settingsSnapshot['reminderTime'], '09:45');
    });

    test('disabling reminders clears persisted time', () async {
      final storage = _FakeStorage();
      final container = createContainer(storage);
      final controller =
          container.read(settingsControllerProvider.notifier);

      await controller.setReminderEnabled(true);
      await controller.setReminderEnabled(false);

      final state = container.read(settingsControllerProvider);
      expect(state.reminderEnabled, isFalse);
      expect(state.reminderTime, isNull);
      expect(storage.settingsSnapshot.containsKey('reminderTime'), isFalse);
      expect(storage.deletedSettingKeys, contains('reminderTime'));
    });
  });
}
