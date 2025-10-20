import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:timer/features/timer/domain/repositories/timer_repository.dart';

part 'timer_event.dart';
part 'timer_state.dart';

class TimerBloc extends Bloc<TimerEvent, TimerState> {
  TimerBloc({required TimerRepository timerRepository})
    : _timerRepository = timerRepository,
      super(const TimerInitial(_duration, initialDuration: _duration)) {
    on<TimerStarted>(_onStarted);
    on<TimerTicked>(_onTicked);
    on<TimerPause>(_onPaused);
    on<TimerReset>(_onReset);
  }

  final TimerRepository _timerRepository;
  static const int _duration = 60;

  StreamSubscription<int>? _tickerSubscription;

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    return super.close();
  }

  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    emit(
      TimerTicking(event.duration, event.duration),
    ); // La duración inicial para esta ejecución es la duración del evento
    _tickerSubscription?.cancel(); // Cancel any existing subscription
    _tickerSubscription = _timerRepository
        .ticker(ticks: event.duration)
        .listen((duration) => add(TimerTicked(duration: duration)));
  }

  void _onTicked(TimerTicked event, Emitter<TimerState> emit) {
    emit(
      event.duration > 0
          ? TimerTicking(event.duration, state.initialDuration)
          : const TimerFinished(),
    );
  }

  void _onPaused(TimerPause event, Emitter<TimerState> emit) {
    if (state is TimerTicking) {
      _tickerSubscription?.pause();
      emit(TimerRunPause(state.duration, state.initialDuration));
    }
  }

  void _onReset(TimerReset event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    emit(const TimerInitial(_duration, initialDuration: _duration));
  }
}
