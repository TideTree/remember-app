import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remember/core/settings.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: const Text('音效'),
          value: s.sound,
          onChanged: ctrl.setSound,
        ),
        SwitchListTile(
          title: const Text('触觉反馈（iOS）'),
          value: s.haptics,
          onChanged: ctrl.setHaptics,
        ),
        SwitchListTile(
          title: const Text('色盲友好模式'),
          value: s.colorBlind,
          onChanged: ctrl.setColorBlind,
        ),
        const Divider(),
        ListTile(
          title: const Text('每日提醒时间'),
          subtitle: Text(s.reminder == null ? '未设置' : '${s.reminder!.hour.toString().padLeft(2,'0')}:${s.reminder!.minute.toString().padLeft(2,'0')}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () async {
                  final t = await showTimePicker(context: context, initialTime: s.reminder ?? const TimeOfDay(hour: 20, minute: 0));
                  if (t != null) ctrl.setReminder(t);
                },
                child: const Text('选择'),
              ),
              if (s.reminder != null)
                IconButton(
                  tooltip: '清除',
                  onPressed: () => ctrl.setReminder(null),
                  icon: const Icon(Icons.clear),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text('说明：音效与触觉将用于点击/成功/失败等场景；色盲友好模式将调整配色对比。'),
      ],
    );
  }
}
