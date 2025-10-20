import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:timer/features/timer/domain/repositories/timer_repository.dart';
import 'package:audioplayers/audioplayers.dart';

part 'timer_event.dart';
part 'timer_state.dart';

class TimerBloc extends Bloc<TimerEvent, TimerState> {
  TimerBloc({required TimerRepository timerRepository})
    : _timerRepository = timerRepository,
      super(const TimerInitial(_duration, initialDuration: _duration)) {
    on<TimerStarted>(_onStarted);
    on<TimerTicked>(_onTicked);
    on<TimerPause>(_onPaused);
    on<TimerLapRecorded>(_onLapRecorded);
    on<TimerReset>(_onReset);
  }

  final TimerRepository _timerRepository;
  static const int _duration = 60;
  final AudioPlayer _audioPlayer = AudioPlayer();

  StreamSubscription<int>? _tickerSubscription;

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    _audioPlayer.dispose();
    return super.close();
  }

  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    // Si estamos reanudando, mantenemos la duración inicial original.
    // Si es un nuevo inicio, la duración del evento es la nueva duración inicial.
    final initialDuration = state is TimerRunPause
        ? state.initialDuration
        : event.duration;
    // Al iniciar desde el estado inicial, las vueltas se reinician. Si se reanuda, se conservan.
    final laps = state is TimerInitial ? <int>[] : state.laps;
    emit(TimerTicking(event.duration, initialDuration, laps));
    _tickerSubscription?.cancel(); // Cancel any existing subscription
    _tickerSubscription = _timerRepository
        .ticker(ticks: event.duration)
        .listen((duration) => add(TimerTicked(duration: duration)));
  }

  void _onTicked(TimerTicked event, Emitter<TimerState> emit) {
    if (event.duration > 0) {
      emit(TimerTicking(event.duration, state.initialDuration, state.laps));
    } else {
      // Cuando el tiempo llega a 0, reproducimos el sonido y emitimos el estado final.
      _audioPlayer.play(AssetSource('sounds/alarm.mp3'));
      emit(TimerFinished(laps: state.laps));
    }
  }

  void _onPaused(TimerPause event, Emitter<TimerState> emit) {
    if (state is TimerTicking) {
      _tickerSubscription?.pause();
      emit(TimerRunPause(state.duration, state.initialDuration, state.laps));
    }
  }

  void _onLapRecorded(TimerLapRecorded event, Emitter<TimerState> emit) {
    if (state is TimerTicking) {
      final newLaps = List<int>.from(state.laps)..add(state.duration);
      emit(TimerTicking(state.duration, state.initialDuration, newLaps));
    }
  }

  void _onReset(TimerReset event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    // Al resetear, volvemos al estado inicial con la duración por defecto y la lista de vueltas vacía.
    emit(const TimerInitial(_duration, initialDuration: _duration));
  }
}
