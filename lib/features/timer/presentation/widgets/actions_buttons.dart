import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:timer/features/timer/application/timer_bloc.dart';
import 'package:timer/features/timer/presentation/widgets/duration_picker_dialog.dart';

class ActionsButtons extends StatelessWidget {
  const ActionsButtons({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos context.select para reconstruir el widget solo cuando cambia el tipo de estado.
    final state = context.select((TimerBloc bloc) => bloc.state);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // El `switch` expression devuelve el botón de acción principal según el estado.
        switch (state) {
          TimerInitial() => FloatingActionButton(
            heroTag: 'primary',
            backgroundColor: const Color.fromRGBO(
              255,
              182,
              193,
              1,
            ), // Rosa pastel
            foregroundColor: Colors.white,
            child: const Icon(Icons.play_arrow),
            onPressed: () => _showDurationDialog(context),
          ),
          TimerRunPause() => FloatingActionButton(
            heroTag: 'primary',
            backgroundColor: const Color.fromRGBO(
              255,
              182,
              193,
              1,
            ), // Rosa pastel
            foregroundColor: Colors.white,
            child: const Icon(Icons.play_arrow),
            onPressed: () =>
                context.read<TimerBloc>().add(const TimerStarted(duration: 30)),
          ),
          TimerTicking() => FloatingActionButton(
            heroTag: 'primary',
            backgroundColor: const Color.fromRGBO(
              173,
              216,
              230,
              1,
            ), // Azul pastel
            foregroundColor: Colors.white,
            child: const Icon(Icons.pause),
            onPressed: () => context.read<TimerBloc>().add(const TimerPause()),
          ),
          // En el estado final, no hay un botón de acción principal, solo el de reinicio.
          TimerFinished() => const SizedBox.shrink(),
        },

        // Botón 'Lap' (aparece solo cuando el timer está activo o en pausa)
        if (state is TimerTicking || state is TimerRunPause)
          FloatingActionButton(
            heroTag: 'lap',
            backgroundColor: const Color.fromRGBO(
              176,
              224,
              230,
              1,
            ), // Celeste pastel
            foregroundColor: Colors.white,
            child: const Icon(Icons.flag),
            onPressed: () =>
                context.read<TimerBloc>().add(const TimerLapRecorded()),
          ),

        // El botón de reinicio se muestra de forma condicional en todos los estados excepto el inicial.
        if (state is! TimerInitial)
          FloatingActionButton(
            heroTag: 'reset',
            backgroundColor: const Color.fromARGB(
              255,
              209,
              209,
              255,
            ), // Lavanda pastel
            foregroundColor: Colors.white,
            child: const Icon(Icons.replay),
            onPressed: () => context.read<TimerBloc>().add(const TimerReset()),
          ),
      ],
    );
  }

  Future<void> _showDurationDialog(BuildContext context) async {
    final duration = await showDialog<int>(
      context: context,
      builder: (_) => const DurationPickerDialog(),
    );

    if (duration != null && context.mounted) {
      context.read<TimerBloc>().add(TimerStarted(duration: duration));
    }
  }
}
