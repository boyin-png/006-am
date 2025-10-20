part of 'timer_bloc.dart';

sealed class TimerState extends Equatable {
  const TimerState(this.duration, this.initialDuration);
  final int duration;
  final int initialDuration;

  @override
  List<Object> get props => [duration, initialDuration];
}

/// The `TimerInitial` class represents the initial state of a timer with a specified duration in Dart.
class TimerInitial extends TimerState {
  const TimerInitial(super.duration, {int? initialDuration})
    : super(duration, initialDuration ?? duration);

  @override
  String toString() => 'TimerInitial { duration: $duration }';
}

/// The `TimerTicking` class represents the state of a timer that is currently ticking with a specific
/// duration.
class TimerTicking extends TimerState {
  const TimerTicking(super.duration, super.initialDuration);

  @override
  String toString() => 'TimerTicking { duration: $duration }';
}

/// The `TimerPaused` class represents the state of a timer that is currently paused with a specific
/// duration.
class TimerRunPause extends TimerState {
  const TimerRunPause(super.duration, super.initialDuration);

  @override
  String toString() => 'TimerRunPause { duration: $duration }';
}

/// The `TimerFinished` class represents a state where the timer has finished.
class TimerFinished extends TimerState {
  const TimerFinished() : super(0, 0);
}
