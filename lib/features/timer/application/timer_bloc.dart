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
       super(TimerInitial(_duration, initialDuration: _duration)) {
    on<TimerStarted>(_onStarted);
    on<TimerTicked>(_onTicked);
    on<TimerPause>(_onPaused);
    on<TimerLapRecorded>(_onLapRecorded);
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
      emit(TimerTicking(state.duration, state.initialDuration, state.laps));
    } else {
      // Se inicia desde el estado inicial: usamos la duración provista en el evento.
      final duration = event.duration;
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

  void _onLapRecorded(TimerLapRecorded event, Emitter<TimerState> emit) {
    // Solo registramos laps si el timer está activo o en pausa.
    if (state is TimerTicking || state is TimerRunPause) {
      // Usamos la duración inicial menos la restante como tiempo transcurrido.
      final current = state;
      final elapsed = current.initialDuration - current.duration;

      // Si el evento lleva un lapTime, podríamos usarlo; tu evento actual no lo tiene,
      // así que usamos elapsed como lap absoluto desde el inicio.
      final lapTime = elapsed;

      // Construimos una nueva lista inmutable de laps que contiene los previos + el nuevo.
      final newLaps = List<int>.from(current.laps)..add(lapTime);

      // Emitimos el mismo subtipo de estado con la lista de laps actualizada.
      if (current is TimerTicking) {
        emit(TimerTicking(current.duration, current.initialDuration, newLaps));
      } else if (current is TimerRunPause) {
        emit(TimerRunPause(current.duration, current.initialDuration, newLaps));
      }
    }
  }
}
