import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remember/core/analytics.dart';

class RecommendedDifficulty {
  final int simonSpeedMs; // lower is harder
  final int matchLevel; // higher is harder
  final int nbackN; // higher is harder
  const RecommendedDifficulty({required this.simonSpeedMs, required this.matchLevel, required this.nbackN});
}

final difficultyProvider = Provider<RecommendedDifficulty>((ref) {
  final stats = buildDailyStats(ref, 14);
  // 基于最近两周的数据简单估算：
  // - Simon: 根据平均等级映射到速度（初始600ms，等级高 -> 更快，最小260ms）
  final avgSimonLevel = stats.isEmpty ? 0.0 : stats.map((e) => e.avgLevel).reduce((a,b)=>a+b)/stats.length;
  int simonMs = 600 - (avgSimonLevel * 10).toInt();
  if (simonMs < 260) simonMs = 260;
  if (simonMs > 700) simonMs = 700;

  // - Match: 使用最近完成局的平均等级（至少1）
  int matchLevel = (avgSimonLevel).round(); // 粗略用同一指标，避免缺数据
  if (matchLevel < 1) matchLevel = 1;
  if (matchLevel > 10) matchLevel = 10;

  // - N-back: 使用最近完成的最高N（若无则2）
  final recent = stats.take(7).toList();
  int n = 2;
  if (recent.isNotEmpty) {
    // 这里利用 avgLevel 粗略估计N
    n = (recent.map((e) => e.avgLevel).reduce((a,b)=>a>b?a:b)).round();
    if (n < 1) n = 2;
    if (n > 5) n = 5;
  }

  return RecommendedDifficulty(simonSpeedMs: simonMs, matchLevel: matchLevel, nbackN: n);
});
