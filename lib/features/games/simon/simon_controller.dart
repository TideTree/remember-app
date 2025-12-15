import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remember/core/data/training_record.dart';
import 'package:remember/core/data/training_repository.dart';

enum SimonPhase { idle, showing, input, success, fail }

class SimonState {
  final List<int> sequence;
  final int level;
  final SimonPhase phase;
  final int userIndex;
  final int? highlightIndex;
  final int score;
  final int speedMs;

  const SimonState({
    required this.sequence,
    required this.level,
    required this.phase,
    required this.userIndex,
    required this.highlightIndex,
    required this.score,
    required this.speedMs,
  });

  SimonState copyWith({
    List<int>? sequence,
    int? level,
    SimonPhase? phase,
    int? userIndex,
    int? highlightIndex,
    int? score,
    int? speedMs,
  }) {
    return SimonState(
      sequence: sequence ?? this.sequence,
      level: level ?? this.level,
      phase: phase ?? this.phase,
      userIndex: userIndex ?? this.userIndex,
      highlightIndex: highlightIndex,
      score: score ?? this.score,
      speedMs: speedMs ?? this.speedMs,
    );
  }

  factory SimonState.initial() {
    return const SimonState(
      sequence: [],
      level: 0,
      phase: SimonPhase.idle,
      userIndex: 0,
      highlightIndex: null,
      score: 0,
      speedMs: 600,
    );
  }
}

class SimonController extends StateNotifier<SimonState> {
  final Ref ref;
  SimonController(this.ref) : super(SimonState.initial());

  final _rng = Random();
  Timer? _playing;
  DateTime? _startAt;

  void start() {
    state = SimonState.initial();
    _startAt = DateTime.now();
    _appendRandom();
    _playSequence();
  }

  void retry() {
    state = SimonState.initial();
  }

  void _appendRandom() {
    final next = _rng.nextInt(4);
    final seq = List<int>.from(state.sequence)..add(next);
    state = state.copyWith(sequence: seq, level: seq.length);
  }

  Future<void> _playSequence() async {
    _playing?.cancel();
    state = state.copyWith(phase: SimonPhase.showing, userIndex: 0, highlightIndex: null);
    for (final v in state.sequence) {
      state = state.copyWith(highlightIndex: v);
      await Future.delayed(Duration(milliseconds: state.speedMs));
      state = state.copyWith(highlightIndex: null);
      await Future.delayed(const Duration(milliseconds: 200));
    }
    state = state.copyWith(phase: SimonPhase.input, userIndex: 0);
  }

  Future<void> replay() async {
    if (state.sequence.isEmpty) return;
    if (state.phase == SimonPhase.showing) return;
    await _playSequence();
  }

  void press(int index) {
    if (state.phase != SimonPhase.input) return;
    final expected = state.sequence[state.userIndex];
    if (index != expected) {
      state = state.copyWith(phase: SimonPhase.fail);
      return;
    }
    final nextUserIndex = state.userIndex + 1;
    if (nextUserIndex >= state.sequence.length) {
      final newScore = state.score + 10 * state.level;
      state = state.copyWith(phase: SimonPhase.success, score: newScore);
      final started = _startAt;
      final duration = started == null ? null : DateTime.now().difference(started).inMilliseconds;
      // fire-and-forget
      ref.read(trainingRepositoryProvider).add(
            TrainingRecord.now(
              game: TrainingGame.simon,
              score: newScore,
              level: state.level,
              durationMs: duration,
              extra: {'sequence': state.sequence.join(',')},
            ),
          );
    } else {
      state = state.copyWith(userIndex: nextUserIndex);
    }
  }

  Future<void> nextRound() async {
    if (state.phase != SimonPhase.success) return;
    final newSpeed = (state.speedMs > 260) ? state.speedMs - 20 : state.speedMs;
    state = state.copyWith(speedMs: newSpeed);
    _appendRandom();
    await _playSequence();
  }
}

final simonControllerProvider = StateNotifierProvider<SimonController, SimonState>((ref) {
  return SimonController(ref);
});
