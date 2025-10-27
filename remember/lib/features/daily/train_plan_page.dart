import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remember/core/daily.dart';

class TrainPlanPage extends ConsumerWidget {
  const TrainPlanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prog = ref.watch(todayProgressProvider);
    String nextPath;
    String cta;
    if (!prog.simon) {
      nextPath = '/train/simon';
      cta = '开始：颜色序列';
    } else if (!prog.match) {
      nextPath = '/train/match';
      cta = '继续：卡片配对';
    } else if (!prog.nback) {
      nextPath = '/train/nback';
      cta = '继续：2-back';
    } else {
      nextPath = '/home';
      cta = '今日已完成，返回首页';
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('今日训练计划', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ListTile(
            leading: Icon(prog.simon ? Icons.check_circle : Icons.circle_outlined,
                color: prog.simon ? Colors.green : null),
            title: const Text('颜色序列（Simon）'),
          ),
          ListTile(
            leading: Icon(prog.match ? Icons.check_circle : Icons.circle_outlined,
                color: prog.match ? Colors.green : null),
            title: const Text('卡片配对'),
          ),
          ListTile(
            leading: Icon(prog.nback ? Icons.check_circle : Icons.circle_outlined,
                color: prog.nback ? Colors.green : null),
            title: const Text('2-back'),
          ),
          const Spacer(),
          FilledButton.icon(
            onPressed: () => context.go(nextPath),
            icon: const Icon(Icons.play_arrow),
            label: Text(cta),
          ),
        ],
      ),
    );
  }
}
