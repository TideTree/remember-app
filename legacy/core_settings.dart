import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remember/core/storage.dart';

class AppSettings {
  final bool sound;
  final bool haptics;
  final bool colorBlind;
  final TimeOfDay? reminder;
  const AppSettings({
    required this.sound,
    required this.haptics,
    required this.colorBlind,
    required this.reminder,
  });

  AppSettings copyWith({bool? sound, bool? haptics, bool? colorBlind, TimeOfDay? reminder}) => AppSettings(
        sound: sound ?? this.sound,
        haptics: haptics ?? this.haptics,
        colorBlind: colorBlind ?? this.colorBlind,
        reminder: reminder ?? this.reminder,
      );

  static AppSettings fromBox(Storage s) {
    final r = s.settings.get('reminder') as String?;
    TimeOfDay? t;
    if (r != null && r.contains(':')) {
      final sp = r.split(':');
      final h = int.tryParse(sp[0]);
      final m = int.tryParse(sp[1]);
      if (h != null && m != null) t = TimeOfDay(hour: h, minute: m);
    }
    return AppSettings(
      sound: s.settings.get('sound', defaultValue: true) as bool? ?? true,
      haptics: s.settings.get('haptics', defaultValue: true) as bool? ?? true,
      colorBlind: s.settings.get('colorBlind', defaultValue: false) as bool? ?? false,
      reminder: t,
    );
  }
}

final settingsProvider = StateNotifierProvider<SettingsController, AppSettings>((ref) {
  final storage = ref.read(storageProvider);
  return SettingsController(storage);
});

class SettingsController extends StateNotifier<AppSettings> {
  final Storage storage;
  SettingsController(this.storage) : super(AppSettings.fromBox(storage));

  void setSound(bool v) {
    storage.settings.put('sound', v);
    state = state.copyWith(sound: v);
  }

  void setHaptics(bool v) {
    storage.settings.put('haptics', v);
    state = state.copyWith(haptics: v);
  }

  void setColorBlind(bool v) {
    storage.settings.put('colorBlind', v);
    state = state.copyWith(colorBlind: v);
  }

  void setReminder(TimeOfDay? t) {
    if (t == null) {
      storage.settings.delete('reminder');
      state = state.copyWith(reminder: null);
    } else {
      storage.settings.put('reminder', '${t.hour}:${t.minute}');
      state = state.copyWith(reminder: t);
    }
  }
}
