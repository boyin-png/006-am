import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:timer/features/timer/domain/repositories/timer_repository.dart';

part 'timer_event.dart';
part 'timer_state.dart';

class TimerBloc extends Bloc<TimerEvent, TimerState> {
  TimerBloc({
    required TimerRepository timerRepository,
    required AudioPlayer audioPlayer,
  }) : _timerRepository = timerRepository,
       _audioPlayer = audioPlayer,
       super(const TimerInitial(_duration, initialDuration: _duration)) {
    on<TimerStarted>(_onStarted);
    on<TimerTicked>(_onTicked);
    on<TimerPause>(_onPaused);
    on<TimerReset>(_onReset);
  }

  final TimerRepository _timerRepository;
  static const int _duration = 60;
  final AudioPlayer _audioPlayer;

  StreamSubscription<int>? _tickerSubscription;

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    _audioPlayer.dispose();
    return super.close();
  }

  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    if (state is TimerRunPause) {
      // Al reanudar, simplemente continuamos la suscripción. El estado ya está en pausa.
      _tickerSubscription?.resume();
    } else {
      // Si se inicia desde el estado inicial, usamos la duración del evento.
      // Si no, usamos la duración por defecto.
      final duration = event.duration ?? _duration;
      emit(TimerTicking(duration, duration, const []));
      _tickerSubscription?.cancel();
      _tickerSubscription = _timerRepository
          .ticker(ticks: duration)
          .listen((duration) => add(TimerTicked(duration: duration)));
    }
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

  void _onReset(TimerReset event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    // Al resetear, volvemos al estado inicial con la duración por defecto y la lista de vueltas vacía.
    emit(const TimerInitial(_duration, initialDuration: _duration));
  }
}
