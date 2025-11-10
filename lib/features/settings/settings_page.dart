import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remember/features/settings/settings_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    final reminderTimeLabel = settings.reminderTime == null
        ? '未设置'
        : settings.reminderTime!.format(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: const Text('音效'),
          subtitle: const Text('控制游戏中的提示音效。'),
          value: settings.soundEnabled,
          onChanged: (value) => controller.setSoundEnabled(value),
        ),
        const Divider(height: 32),
        SwitchListTile(
          title: const Text('色盲友好模式'),
          subtitle: const Text('在颜色序列游戏中显示额外形状和字母提示。'),
          value: settings.colorBlindFriendly,
          onChanged: (value) => controller.setColorBlindFriendly(value),
        ),
        const Divider(height: 32),
        SwitchListTile(
          title: const Text('每日提醒'),
          subtitle: const Text('在应用内提示您保持训练节奏。'),
          value: settings.reminderEnabled,
          onChanged: (value) => controller.setReminderEnabled(value),
        ),
        ListTile(
          title: const Text('提醒时间'),
          subtitle: Text(reminderTimeLabel),
          leading: const Icon(Icons.schedule_outlined),
          trailing: const Icon(Icons.chevron_right),
          enabled: settings.reminderEnabled,
          onTap: !settings.reminderEnabled
              ? null
              : () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime:
                        settings.reminderTime ?? const TimeOfDay(hour: 20, minute: 0),
                  );
                  if (picked != null) {
                    controller.setReminderTime(picked);
                  }
                },
        ),
        if (settings.reminderEnabled)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '提醒功能目前仅在应用内展示，后续版本将接入系统通知。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
