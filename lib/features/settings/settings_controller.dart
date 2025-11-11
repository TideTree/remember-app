import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remember/core/storage.dart';

const Object _noValue = Object();

class SettingsState {
  final bool soundEnabled;
  final bool colorBlindFriendly;
  final bool reminderEnabled;
  final TimeOfDay? reminderTime;

  const SettingsState({
    required this.soundEnabled,
    required this.colorBlindFriendly,
    required this.reminderEnabled,
    required this.reminderTime,
  });

  SettingsState copyWith({
    bool? soundEnabled,
    bool? colorBlindFriendly,
    bool? reminderEnabled,
    Object? reminderTime = _noValue,
  }) {
    return SettingsState(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      colorBlindFriendly: colorBlindFriendly ?? this.colorBlindFriendly,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: identical(reminderTime, _noValue)
          ? this.reminderTime
          : reminderTime as TimeOfDay?,
    );
  }

  factory SettingsState.initial(Storage storage) {
    final sound = storage.getSetting<bool>('soundEnabled');
    final colorBlind = storage.getSetting<bool>('colorBlindFriendly');
    final reminderEnabled = storage.getSetting<bool>('reminderEnabled');
    final reminderTimeRaw = storage.getSetting<String>('reminderTime');
    return SettingsState(
      soundEnabled: sound ?? true,
      colorBlindFriendly: colorBlind ?? false,
      reminderEnabled: reminderEnabled ?? false,
      reminderTime: _parseTime(reminderTimeRaw),
    );
  }

  static TimeOfDay? _parseTime(dynamic raw) {
    if (raw is! String) return null;
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }
}

class SettingsController extends StateNotifier<SettingsState> {
  final Ref ref;
  SettingsController(this.ref)
      : super(SettingsState.initial(ref.read(storageProvider))) {
    // Ensure reminder flag aligns with time presence on start.
    final reminderEnabled = state.reminderEnabled;
    final reminderTime = state.reminderTime;
    if (!reminderEnabled && reminderTime != null) {
      state = state.copyWith(reminderTime: null);
    }
  }

  Storage get _storage => ref.read(storageProvider);

  Future<void> setSoundEnabled(bool value) async {
    state = state.copyWith(soundEnabled: value);
    await _storage.setSetting('soundEnabled', value);
  }

  Future<void> setColorBlindFriendly(bool value) async {
    state = state.copyWith(colorBlindFriendly: value);
    await _storage.setSetting('colorBlindFriendly', value);
  }

  Future<void> setReminderEnabled(bool value) async {
    if (!value) {
      state = state.copyWith(reminderEnabled: false, reminderTime: null);
      await _storage.setSetting('reminderEnabled', false);
      await _storage.deleteSetting('reminderTime');
      return;
    }

    final time = state.reminderTime ?? const TimeOfDay(hour: 20, minute: 0);
    state = state.copyWith(reminderEnabled: true, reminderTime: time);
    await _storage.setSetting('reminderEnabled', true);
    await _storage.setSetting('reminderTime', _formatTime(time));
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    state = state.copyWith(reminderEnabled: true, reminderTime: time);
    await _storage.setSetting('reminderEnabled', true);
    await _storage.setSetting('reminderTime', _formatTime(time));
  }

  static String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, SettingsState>((ref) {
  return SettingsController(ref);
});
