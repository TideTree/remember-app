import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remember/core/data/training_record.dart';
import 'package:remember/core/data/training_repository.dart';

enum MatchPhase { idle, playing, success }

class MatchCard {
  final int id;
  final int value; // pair id
  final bool revealed;
  final bool matched;
  const MatchCard({
    required this.id,
    required this.value,
    required this.revealed,
    required this.matched,
  });

  MatchCard copyWith({bool? revealed, bool? matched}) => MatchCard(
        id: id,
        value: value,
        revealed: revealed ?? this.revealed,
        matched: matched ?? this.matched,
      );
}

class MatchState {
  final List<MatchCard> deck;
  final MatchPhase phase;
  final int level; // number of pairs grows with level
  final int moves;
  final int matches;
  final int? firstRevealedIdx;
  final int score;

  const MatchState({
    required this.deck,
    required this.phase,
    required this.level,
    required this.moves,
    required this.matches,
    required this.firstRevealedIdx,
    required this.score,
  });

  factory MatchState.initial() => const MatchState(
        deck: [],
        phase: MatchPhase.idle,
        level: 1,
        moves: 0,
        matches: 0,
        firstRevealedIdx: null,
        score: 0,
      );

  MatchState copyWith({
    List<MatchCard>? deck,
    MatchPhase? phase,
    int? level,
    int? moves,
    int? matches,
    int? firstRevealedIdx,
    int? score,
  }) => MatchState(
        deck: deck ?? this.deck,
        phase: phase ?? this.phase,
        level: level ?? this.level,
        moves: moves ?? this.moves,
        matches: matches ?? this.matches,
        firstRevealedIdx: firstRevealedIdx,
        score: score ?? this.score,
      );
}

class MatchController extends StateNotifier<MatchState> {
  final Ref ref;
  MatchController(this.ref) : super(MatchState.initial());
  final _rng = Random();
  Timer? _hideTimer;
  DateTime? _startAt;

  void start() {
    _hideTimer?.cancel();
    _startAt = DateTime.now();
    final pairs = _pairsForLevel(state.level);
    final deck = _buildDeck(pairs);
    state = state.copyWith(
      deck: deck,
      phase: MatchPhase.playing,
      moves: 0,
      matches: 0,
      firstRevealedIdx: null,
    );
  }

  void retry() {
    state = MatchState.initial();
  }

  int _pairsForLevel(int level) {
    // 1 -> 4 pairs, then +2 each level (cap at 10)
    return ((4 + (level - 1) * 2).clamp(4, 10)).toInt();
  }

  List<MatchCard> _buildDeck(int pairs) {
    final list = <MatchCard>[];
    int id = 0;
    for (int p = 0; p < pairs; p++) {
      list.add(MatchCard(id: id++, value: p, revealed: false, matched: false));
      list.add(MatchCard(id: id++, value: p, revealed: false, matched: false));
    }
    list.shuffle(_rng);
    return list;
  }

  Future<void> flip(int idx) async {
    if (state.phase != MatchPhase.playing) return;
    if (idx < 0 || idx >= state.deck.length) return;
    final c = state.deck[idx];
    if (c.matched || c.revealed) return;

    // reveal
    final deck = List<MatchCard>.from(state.deck);
    deck[idx] = deck[idx].copyWith(revealed: true);

    if (state.firstRevealedIdx == null) {
      state = state.copyWith(deck: deck, firstRevealedIdx: idx);
      return;
    }

    final firstIdx = state.firstRevealedIdx!;
    final first = deck[firstIdx];
    final moves = state.moves + 1;

    if (first.value == c.value) {
      deck[firstIdx] = first.copyWith(matched: true);
      deck[idx] = deck[idx].copyWith(matched: true);
      final matches = state.matches + 1;
      final allMatched = deck.every((e) => e.matched);
      final bonus = max(0, 10 - (moves ~/ 2)).toInt();
      final newScore = state.score + 20 + bonus;
      state = state.copyWith(
        deck: deck,
        firstRevealedIdx: null,
        moves: moves,
        matches: matches,
        phase: allMatched ? MatchPhase.success : MatchPhase.playing,
        score: newScore,
      );
      if (allMatched) {
        // level up slightly for next start
        final completedLevel = state.level;
        state = state.copyWith(level: state.level + 1);
        final started = _startAt;
        final duration = started == null ? null : DateTime.now().difference(started).inMilliseconds;
        // fire-and-forget persist
        ref.read(trainingRepositoryProvider).add(
              TrainingRecord.now(
                game: TrainingGame.match,
                score: state.score,
                level: completedLevel,
                durationMs: duration,
                extra: {'pairs': _pairsForLevel(completedLevel)},
              ),
            );
      }
    } else {
      // wrong pair: hide both after short delay
      state = state.copyWith(deck: deck, firstRevealedIdx: null, moves: moves);
      _hideTimer?.cancel();
      _hideTimer = Timer(const Duration(milliseconds: 700), () {
        final d = List<MatchCard>.from(state.deck);
        if (!d[firstIdx].matched) d[firstIdx] = d[firstIdx].copyWith(revealed: false);
        if (!d[idx].matched) d[idx] = d[idx].copyWith(revealed: false);
        state = state.copyWith(deck: d);
      });
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }
}

final matchControllerProvider = StateNotifierProvider<MatchController, MatchState>((ref) {
  return MatchController(ref);
});
