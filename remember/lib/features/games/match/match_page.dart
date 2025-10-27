import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remember/features/games/match/match_controller.dart';

class MatchPage extends ConsumerWidget {
  const MatchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(matchControllerProvider);
    final ctrl = ref.read(matchControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('关卡: ${state.level}'),
              const SizedBox(width: 16),
              Text('步数: ${state.moves}'),
              const SizedBox(width: 16),
              Text('已配对: ${state.matches}'),
              const Spacer(),
              Text('得分: ${state.score}')
            ],
          ),
          const SizedBox(height: 12),
          if (state.phase == MatchPhase.idle)
            FilledButton.icon(
              onPressed: ctrl.start,
              icon: const Icon(Icons.play_arrow),
              label: const Text('开始'),
            )
          else ...[
            Expanded(
              child: Center(
                child: _DeckGrid(
                  cards: state.deck,
                  onFlip: (i) => ctrl.flip(i),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (state.phase == MatchPhase.success)
              Row(
                children: [
                  const Icon(Icons.emoji_events_outlined, color: Colors.amber),
                  const SizedBox(width: 8),
                  const Text('胜利！难度已提升，继续挑战'),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () => context.go('/train/nback'),
                    icon: const Icon(Icons.navigate_next),
                    label: const Text('下一项：2-back'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: ctrl.start,
                    icon: const Icon(Icons.refresh),
                    label: const Text('再来一局'),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

class _DeckGrid extends StatelessWidget {
  final List<MatchCard> cards;
  final ValueChanged<int> onFlip;
  const _DeckGrid({required this.cards, required this.onFlip});

  @override
  Widget build(BuildContext context) {
    final n = cards.length;
    final cross = max(2, (sqrt(n)).ceil());
    return SizedBox(
      width: min(MediaQuery.of(context).size.width - 32, 500),
      child: GridView.builder(
        itemCount: n,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cross,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemBuilder: (context, i) => _CardTile(card: cards[i], onTap: () => onFlip(i)),
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  final MatchCard card;
  final VoidCallback onTap;
  const _CardTile({required this.card, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bg = card.matched
        ? Colors.green.withValues(alpha: 0.85)
        : card.revealed
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.surfaceContainerHighest;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: (card.matched || card.revealed) ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: card.revealed || card.matched
                ? Text(
                    '${card.value + 1}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  )
                : const Icon(Icons.help_outline),
          ),
        ),
      ),
    );
  }
}
