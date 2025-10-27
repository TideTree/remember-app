import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:remember/core/storage.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = ref.watch(storageProvider);
    final items = storage.lastN(30); // 最近30条
    final groups = <String, List<Map>>{};
    for (final m in items) {
      final at = DateTime.tryParse(m['at']?.toString() ?? '');
      final day = at == null ? '未知日期' : DateFormat('yyyy-MM-dd').format(at);
      groups.putIfAbsent(day, () => []).add(m);
    }

    final dayKeys = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: dayKeys.length,
      itemBuilder: (context, idx) {
        final day = dayKeys[idx];
        final list = groups[day]!..sort((a, b) => (b['at'] ?? '').compareTo(a['at'] ?? ''));
        final totalScore = list.fold<int>(0, (p, e) => p + (e['score'] as int? ?? 0));
        return Card(
          child: ExpansionTile(
            title: Text('$day  ·  总分 $totalScore'),
            children: [
              for (final m in list) _HistoryTile(m: m),
            ],
          ),
        );
      },
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final Map m;
  const _HistoryTile({required this.m});

  @override
  Widget build(BuildContext context) {
    final game = (m['game'] ?? '').toString();
    final score = m['score'] as int? ?? 0;
    final level = m['level'] as int? ?? 0;
    final dur = m['durationMs'] as int?;
    final at = DateTime.tryParse(m['at']?.toString() ?? '');
    final t = at == null ? '' : DateFormat('HH:mm').format(at);
    return ListTile(
      leading: _leadingForGame(game),
      title: Text('${_titleForGame(game)} · 分数 $score'),
      subtitle: Text('难度/等级 $level${dur == null ? '' : ' · 用时 ${(dur / 1000).toStringAsFixed(1)}s'}'),
      trailing: Text(t),
    );
  }

  Widget _leadingForGame(String game) {
    switch (game) {
      case 'simon':
        return const CircleAvatar(child: Icon(Icons.grid_4x4));
      case 'match':
        return const CircleAvatar(child: Icon(Icons.dashboard_customize));
      case 'nback':
        return const CircleAvatar(child: Icon(Icons.font_download));
      default:
        return const CircleAvatar(child: Icon(Icons.videogame_asset));
    }
  }

  String _titleForGame(String game) {
    switch (game) {
      case 'simon':
        return '颜色序列';
      case 'match':
        return '卡片配对';
      case 'nback':
        return 'N-back';
      default:
        return game;
    }
  }
}
