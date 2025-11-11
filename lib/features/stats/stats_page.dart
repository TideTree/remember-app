import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:remember/core/storage.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:remember/core/analytics.dart';

class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final storage = ref.watch(storageProvider);
    final items = storage.lastN(300); // 拉取更多供聚合
    final groups = <String, List<Map>>{};
    for (final m in items) {
      final at = DateTime.tryParse(m['at']?.toString() ?? '');
      if (at == null) continue;
      final day = DateFormat('yyyy-MM-dd').format(at);
      groups.putIfAbsent(day, () => []).add(m);
    }

    final stats = buildDailyStats(ref, _days);
    final best = computeBestScores(ref);
    final streak = computeStreak(ref, 60);
    final avgLevel = stats.isEmpty ? 0.0 : stats.map((e) => e.avgLevel).reduce((a,b)=>a+b) / stats.length;
    final totalDuration = stats.fold<int>(0, (p, e) => p + e.durationMs);

    final dayKeys = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Text('统计区间：'),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 7, label: Text('7天')),
                ButtonSegment(value: 30, label: Text('30天')),
              ],
              selected: {_days},
              onSelectionChanged: (s) => setState(() => _days = s.first),
            ),
            const Spacer(),
            Text('平均难度: ${avgLevel.toStringAsFixed(2)}  ·  总时长: ${(totalDuration/60000).toStringAsFixed(1)} 分钟'),
          ],
        ),
        const SizedBox(height: 12),
        _SummaryRow(best: best, streak: streak),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('每日总分（折线图）'),
                const SizedBox(height: 8),
                SizedBox(height: 180, child: _ScoreLineChart(stats: stats)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('每日训练时长（柱状图）'),
                const SizedBox(height: 8),
                SizedBox(height: 180, child: _DurationBarChart(stats: stats)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('最近训练记录'),
        const SizedBox(height: 8),
        ...dayKeys.map((day) {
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
        }),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final BestScores best;
  final StreakInfo streak;
  const _SummaryRow({required this.best, required this.streak});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Chip(text: '最佳 Simon: ${best.simon}'),
        const SizedBox(width: 8),
        _Chip(text: '最佳 配对: ${best.match}'),
        const SizedBox(width: 8),
        _Chip(text: '最佳 N-back: ${best.nback}'),
        const Spacer(),
        _Chip(text: '连续: ${streak.current} 天'),
        const SizedBox(width: 8),
        _Chip(text: '最长: ${streak.best} 天'),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  const _Chip({required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text),
    );
  }
}

class _ScoreLineChart extends StatelessWidget {
  final List<DailyStat> stats;
  const _ScoreLineChart({required this.stats});

  @override
  Widget build(BuildContext context) {
    final points = <FlSpot>[];
    final labels = <int, String>{};
    for (int i = stats.length - 1, x = 0; i >= 0; i--, x++) {
      final s = stats[i];
      points.add(FlSpot(x.toDouble(), s.score.toDouble()));
      labels[x] = DateFormat('MM/dd').format(s.day);
    }
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, meta) => Text(labels[v.toInt()] ?? ''),
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            color: Theme.of(context).colorScheme.primary,
            barWidth: 3,
            spots: points,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}

class _DurationBarChart extends StatelessWidget {
  final List<DailyStat> stats;
  const _DurationBarChart({required this.stats});
  @override
  Widget build(BuildContext context) {
    final groups = <BarChartGroupData>[];
    final labels = <int, String>{};
    for (int i = stats.length - 1, x = 0; i >= 0; i--, x++) {
      final s = stats[i];
      final minutes = s.durationMs / 60000.0;
      groups.add(BarChartGroupData(x: x, barRods: [
        BarChartRodData(toY: minutes, color: Theme.of(context).colorScheme.secondary, width: 10),
      ]));
      labels[x] = DateFormat('MM/dd').format(s.day);
    }
    return BarChart(
      BarChartData(
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, meta) => Text(labels[v.toInt()] ?? ''),
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        barGroups: groups,
      ),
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
