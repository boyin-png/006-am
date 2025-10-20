part of 'timer_bloc.dart';

sealed class TimerState extends Equatable {
  const TimerState(this.duration, this.initialDuration, this.laps);
  final int duration;
  final int initialDuration;
  final List<int> laps;

  @override
  List<Object> get props => [duration, initialDuration, laps];
}

/// The `TimerInitial` class represents the initial state of a timer with a specified duration in Dart.
class TimerInitial extends TimerState {
  const TimerInitial(
    super.duration, {
    int? initialDuration,
    super.laps = const [],
  }) : super(duration, initialDuration ?? duration);

  @override
  String toString() => 'TimerInitial { duration: $duration }';
}

/// The `TimerTicking` class represents the state of a timer that is currently ticking with a specific
/// duration.
class TimerTicking extends TimerState {
  const TimerTicking(super.duration, super.initialDuration, super.laps);

  @override
  String toString() =>
      'TimerTicking { duration: $duration, laps: ${laps.length} }';
}

/// The `TimerPaused` class represents the state of a timer that is currently paused with a specific
/// duration.
class TimerRunPause extends TimerState {
  const TimerRunPause(super.duration, super.initialDuration, super.laps);

  @override
  String toString() =>
      'TimerRunPause { duration: $duration, laps: ${laps.length} }';
}

/// The `TimerFinished` class represents a state where the timer has finished.
class TimerFinished extends TimerState {
  const TimerFinished({required super.laps}) : super(0, 0);
}
