part of 'timer_bloc.dart';

sealed class TimerState extends Equatable {
  const TimerState(this.duration, this.initialDuration, List<int> laps)
    : _laps = laps;

  final int duration;
  final int initialDuration;
  final List<int> _laps;

  /// Expose an unmodifiable view to prevent external mutation.
  List<int> get laps => List.unmodifiable(_laps);

  @override
  List<Object> get props => [duration, initialDuration, ...laps];
}

class TimerInitial extends TimerState {
  const TimerInitial(int duration, {int? initialDuration})
    : super(duration, initialDuration ?? duration, const []);

  @override
  String toString() =>
      'TimerInitial { duration: $duration, laps: ${laps.length} }';
}

class TimerTicking extends TimerState {
  const TimerTicking(super.duration, super.initialDuration, super._laps);

  TimerTicking copyWith({
    int? duration,
    int? initialDuration,
    List<int>? laps,
  }) {
    return TimerTicking(
      duration ?? this.duration,
      initialDuration ?? this.initialDuration,
      laps ?? this.laps,
    );
  }

  @override
  String toString() =>
      'TimerTicking { duration: $duration, laps: ${laps.length} }';
}

class TimerRunPause extends TimerState {
  const TimerRunPause(super.duration, super.initialDuration, super._laps);

  TimerRunPause copyWith({
    int? duration,
    int? initialDuration,
    List<int>? laps,
  }) {
    return TimerRunPause(
      duration ?? this.duration,
      initialDuration ?? this.initialDuration,
      laps ?? this.laps,
    );
  }

  @override
  String toString() =>
      'TimerRunPause { duration: $duration, laps: ${laps.length} }';
}

class TimerFinished extends TimerState {
  const TimerFinished({required List<int> laps}) : super(0, 0, laps);
}
