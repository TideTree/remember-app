import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remember/core/daily.dart';
import 'package:remember/features/settings/settings_controller.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prog = ref.watch(todayProgressProvider);
    final settings = ref.watch(settingsControllerProvider);
    String nextPath;
    String cta;
    if (!prog.simon) {
      nextPath = '/train/simon';
      cta = '继续：颜色序列';
    } else if (!prog.match) {
      nextPath = '/train/match';
      cta = '继续：卡片配对';
    } else if (!prog.nback) {
      nextPath = '/train/nback';
      cta = '继续：2-back';
    } else {
      nextPath = '/train';
      cta = '今日已完成，可自由训练';
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (settings.reminderEnabled) ...[
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: const Text('每日提醒已开启'),
              subtitle: Text(
                settings.reminderTime == null
                    ? '为保持训练习惯，请在设置中选择提醒时间。'
                    : '今日 ${settings.reminderTime!.format(context)} 提醒您完成训练。',
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('每日训练', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _dot(done: prog.simon), const SizedBox(width: 6), const Text('Simon'),
                    const SizedBox(width: 12),
                    _dot(done: prog.match), const SizedBox(width: 6), const Text('配对'),
                    const SizedBox(width: 12),
                    _dot(done: prog.nback), const SizedBox(width: 6), const Text('2-back'),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.go(nextPath),
                  child: Text(cta),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('自由训练', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            OutlinedButton(onPressed: () => context.go('/train/simon'), child: const Text('颜色序列')),
            OutlinedButton(onPressed: () => context.go('/train/match'), child: const Text('卡片配对')),
            OutlinedButton(onPressed: () => context.go('/train/nback'), child: const Text('2-back')),
          ],
        ),
      ],
    );
  }

  Widget _dot({required bool done}) {
    return Icon(done ? Icons.check_circle : Icons.radio_button_unchecked,
        size: 18, color: done ? Colors.green : Colors.grey);
  }
}
