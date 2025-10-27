import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remember/features/games/nback/nback_controller.dart';

class NBackPage extends ConsumerWidget {
  const NBackPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(nBackControllerProvider);
    final ctrl = ref.read(nBackControllerProvider.notifier);

    final progress = state.index < 0 ? 0.0 : (state.index + 1) / state.length;
    final letter = (state.index >= 0 && state.index < state.sequence.length)
        ? state.sequence[state.index]
        : '-';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('N: ${state.n}'),
              const SizedBox(width: 16),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: progress),
                ),
              ),
              const SizedBox(width: 12),
              Text('${(progress * 100).toStringAsFixed(0)}%'),
              const Spacer(),
              Text('得分: ${state.score}')
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Center(
              child: Text(
                letter,
                style: const TextStyle(fontSize: 96, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Row(
            children: [
              if (state.phase == NBackPhase.idle || state.phase == NBackPhase.finished) ...[
                FilledButton.icon(
                  onPressed: () => ctrl.start(n: state.n, length: state.length),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('开始'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => ctrl.start(n: 2, length: state.length),
                  child: const Text('重置为 2-back'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    context.go('/train');
                    if (state.phase == NBackPhase.finished) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('今日训练完成！')),
                      );
                    }
                  },
                  child: const Text('返回训练计划'),
                ),
              ] else ...[
                OutlinedButton.icon(
                  onPressed: state.phase == NBackPhase.running ? ctrl.pause : ctrl.resume,
                  icon: Icon(state.phase == NBackPhase.running ? Icons.pause : Icons.play_arrow),
                  label: Text(state.phase == NBackPhase.running ? '暂停' : '继续'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: state.awaitingResponse ? () => ctrl.respond(true) : null,
                  child: const Text('匹配'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: state.awaitingResponse ? () => ctrl.respond(false) : null,
                  child: const Text('不匹配'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('正确: ${state.correct}'),
              const SizedBox(width: 16),
              Text('错误: ${state.mistakes}'),
              const SizedBox(width: 16),
              Text('漏判: ${state.misses}'),
            ],
          ),
        ],
      ),
    );
  }
}
