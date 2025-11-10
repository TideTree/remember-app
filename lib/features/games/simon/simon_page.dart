import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remember/features/games/simon/simon_controller.dart';
import 'package:remember/features/settings/settings_controller.dart';

class SimonPage extends ConsumerWidget {
  const SimonPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(simonControllerProvider);
    final ctrl = ref.read(simonControllerProvider.notifier);
    final settings = ref.watch(settingsControllerProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('关卡: ${state.level}'),
              Text('得分: ${state.score}')
            ],
          ),
          const SizedBox(height: 12),
          Text(_labelForPhase(state.phase)),
          const SizedBox(height: 16),
          _Board(
            highlightIndex: state.highlightIndex,
            enableTap: state.phase == SimonPhase.input,
            showLabels: settings.colorBlindFriendly,
            onTap: (i) => ctrl.press(i),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            children: [
              if (state.phase == SimonPhase.idle)
                FilledButton.icon(
                  onPressed: ctrl.start,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('开始'),
                ),
              if (state.phase == SimonPhase.input)
                OutlinedButton.icon(
                  onPressed: ctrl.replay,
                  icon: const Icon(Icons.replay),
                  label: const Text('重播'),
                ),
              if (state.phase == SimonPhase.success) ...[
                FilledButton.icon(
                  onPressed: () => context.go('/train/match'),
                  icon: const Icon(Icons.navigate_next),
                  label: const Text('下一项：卡片配对'),
                ),
                OutlinedButton.icon(
                  onPressed: ctrl.nextRound,
                  icon: const Icon(Icons.skip_next),
                  label: const Text('继续加长序列'),
                ),
              ],
              if (state.phase == SimonPhase.fail)
                FilledButton.icon(
                  onPressed: ctrl.start,
                  icon: const Icon(Icons.refresh),
                  label: const Text('重试开始'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _labelForPhase(SimonPhase p) {
    switch (p) {
      case SimonPhase.idle:
        return '点击开始播放第一条序列';
      case SimonPhase.showing:
        return '观察并记住颜色顺序…';
      case SimonPhase.input:
        return '请按刚才的顺序点击颜色';
      case SimonPhase.success:
        return '正确！准备下一关';
      case SimonPhase.fail:
        return '出错了，再试一次！';
    }
  }
}

class _Board extends StatelessWidget {
  final int? highlightIndex;
  final bool enableTap;
  final bool showLabels;
  final ValueChanged<int> onTap;

  const _Board({
    required this.highlightIndex,
    required this.enableTap,
    required this.showLabels,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = <Color>[Colors.red, Colors.green, Colors.blue, Colors.yellow];
    final labels = ['A', 'B', 'C', 'D'];

    return Center(
      child: SizedBox(
        width: 300,
        height: 300,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemCount: 4,
          itemBuilder: (context, i) {
            final c = colors[i];
            final isOn = highlightIndex == i;
            return _Pad(
              color: c,
              on: isOn,
              enabled: enableTap,
              showLabel: showLabels,
              label: labels[i],
              onTap: () => onTap(i),
            );
          },
        ),
      ),
    );
  }
}

class _Pad extends StatelessWidget {
  final Color color;
  final bool on;
  final bool enabled;
  final bool showLabel;
  final String label;
  final VoidCallback onTap;
  const _Pad({
    required this.color,
    required this.on,
    required this.enabled,
    required this.showLabel,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final base = on ? color : color.withValues(alpha: 0.6);
    final brightness = ThemeData.estimateBrightnessForColor(base);
    final textColor = brightness == Brightness.dark ? Colors.white : Colors.black;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(12),
        boxShadow: on
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.6),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: showLabel
              ? Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
