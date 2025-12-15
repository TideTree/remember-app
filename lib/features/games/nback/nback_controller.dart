import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remember/core/data/training_record.dart';
import 'package:remember/core/data/training_repository.dart';

enum NBackPhase { idle, running, paused, finished }

class NBackState {
  final int n; // N value
  final int index; // current index (0-based)
  final List<String> sequence; // full planned sequence
  final int length; // block length
  final NBackPhase phase;
  final int correct;
  final int mistakes;
  final int misses; // expected match but no response
  final int score;
  final bool awaitingResponse; // user can respond for current stimulus

  const NBackState({
    required this.n,
    required this.index,
    required this.sequence,
    required this.length,
    required this.phase,
    required this.correct,
    required this.mistakes,
    required this.misses,
    required this.score,
    required this.awaitingResponse,
  });

  factory NBackState.initial() => const NBackState(
        n: 2,
        index: -1,
        sequence: [],
        length: 20,
        phase: NBackPhase.idle,
        correct: 0,
        mistakes: 0,
        misses: 0,
        score: 0,
        awaitingResponse: false,
      );

  NBackState copyWith({
    int? n,
    int? index,
    List<String>? sequence,
    int? length,
    NBackPhase? phase,
    int? correct,
    int? mistakes,
    int? misses,
    int? score,
    bool? awaitingResponse,
  }) => NBackState(
        n: n ?? this.n,
        index: index ?? this.index,
        sequence: sequence ?? this.sequence,
        length: length ?? this.length,
        phase: phase ?? this.phase,
        correct: correct ?? this.correct,
        mistakes: mistakes ?? this.mistakes,
        misses: misses ?? this.misses,
        score: score ?? this.score,
        awaitingResponse: awaitingResponse ?? this.awaitingResponse,
      );
}

class NBackController extends StateNotifier<NBackState> {
  final Ref ref;
  NBackController(this.ref) : super(NBackState.initial());
  final _rng = Random();
  Timer? _timer;
  static const _letters = ['A','B','C','D','E','F','G','H'];
  static const _intervalMs = 1400; // stimulus duration
  DateTime? _startAt;

  void start({int? n, int? length}) {
    _timer?.cancel();
    final nn = (n ?? state.n).clamp(1, 5);
    final len = length ?? state.length;
    final seq = _buildSequence(nn, len);
    state = state.copyWith(
      n: nn,
      length: len,
      sequence: seq,
      index: -1,
      correct: 0,
      mistakes: 0,
      misses: 0,
      score: 0,
      phase: NBackPhase.running,
      awaitingResponse: false,
    );
    _startAt = DateTime.now();
    _timer = Timer.periodic(const Duration(milliseconds: _intervalMs), (_) => _next());
  }

  void pause() {
    if (state.phase != NBackPhase.running) return;
    _timer?.cancel();
    state = state.copyWith(phase: NBackPhase.paused, awaitingResponse: false);
  }

  void resume() {
    if (state.phase != NBackPhase.paused) return;
    state = state.copyWith(phase: NBackPhase.running);
    _timer = Timer.periodic(const Duration(milliseconds: _intervalMs), (_) => _next());
  }

  void stop() {
    _timer?.cancel();
    state = state.copyWith(phase: NBackPhase.finished, awaitingResponse: false);
  }

  void respond(bool claimMatch) {
    if (state.phase != NBackPhase.running || !state.awaitingResponse) return;
    final i = state.index;
    if (i < 0 || i >= state.sequence.length) return;
    final expected = _isMatchAt(i);
    if (claimMatch == expected) {
      state = state.copyWith(
        correct: state.correct + 1,
        score: state.score + 5,
        awaitingResponse: false,
      );
    } else {
      state = state.copyWith(
        mistakes: state.mistakes + 1,
        score: state.score - 2,
        awaitingResponse: false,
      );
    }
  }

  // Sequence generation with ~30% matches, no immediate repeats unless required by match
  List<String> _buildSequence(int n, int length) {
    final seq = <String>[];
    for (int i = 0; i < length; i++) {
      final wantMatch = i >= n && _rng.nextDouble() < 0.3;
      if (wantMatch) {
        seq.add(seq[i - n]);
      } else {
        String next;
        do {
          next = _letters[_rng.nextInt(_letters.length)];
        } while (i >= n && next == seq[i - n]);
        seq.add(next);
      }
    }
    return seq;
  }

  bool _isMatchAt(int i) {
    if (i < state.n) return false;
    return state.sequence[i] == state.sequence[i - state.n];
  }

  void _next() {
    if (state.phase != NBackPhase.running) return;
    final nextIndex = state.index + 1;
    if (nextIndex >= state.length) {
      // end
      _finishAndAdapt();
      return;
    }
    // end of previous stimulus: if no response for expected match -> miss
    if (state.index >= 0 && state.awaitingResponse && _isMatchAt(state.index)) {
      state = state.copyWith(misses: state.misses + 1);
    }
    state = state.copyWith(index: nextIndex, awaitingResponse: true);
  }

  void _finishAndAdapt() {
    _timer?.cancel();
    final totalTargets = List.generate(state.length, (i) => i).where(_isMatchAt).length;
    final denom = max(1, totalTargets + state.mistakes + state.correct + state.misses);
    final accuracy = (state.correct) / denom;
    final usedN = state.n;
    final started = _startAt;
    final duration = started == null ? null : DateTime.now().difference(started).inMilliseconds;
    // persist history (fire-and-forget)
    ref.read(trainingRepositoryProvider).add(
          TrainingRecord.now(
            game: TrainingGame.nback,
            score: state.score,
            level: usedN,
            durationMs: duration,
            extra: {
              'correct': state.correct,
              'mistakes': state.mistakes,
              'misses': state.misses,
              'accuracy': accuracy,
              'length': state.length,
            },
          ),
        );
    int newN = state.n;
    if (accuracy >= 0.8) newN = min(5, newN + 1);
    if (accuracy < 0.5) newN = max(1, newN - 1);
    state = state.copyWith(phase: NBackPhase.finished, awaitingResponse: false, n: newN);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final nBackControllerProvider = StateNotifierProvider<NBackController, NBackState>((ref) {
  return NBackController(ref);
});
