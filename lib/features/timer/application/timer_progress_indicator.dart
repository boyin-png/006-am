import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timer/features/timer/application/timer_bloc.dart';

class TimerProgressIndicator extends StatelessWidget {
  const TimerProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerBloc, TimerState>(
      builder: (context, state) {
        final double progressValue;
        // Calculamos el valor del progreso.
        // Si initialDuration es 0 (por ejemplo, en TimerFinished o un estado inicial mal configurado),
        // el progreso es 0 para evitar división por cero.
        if (state.initialDuration > 0) {
          progressValue = state.duration / state.initialDuration;
        } else {
          progressValue = 0.0;
        }

        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 200, // Ajusta el tamaño del indicador
              height: 200, // Ajusta el tamaño del indicador
              child: CircularProgressIndicator(
                value: progressValue, // Aquí se usa el valor calculado
                strokeWidth: 10, // Grosor de la línea del indicador
                backgroundColor:
                    Colors.grey.shade300, // Color de fondo del círculo
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Colors.blue,
                ), // Color del progreso
              ),
            ),
            // Aquí podrías colocar otros widgets, como el TimerText, para que aparezcan encima del indicador.
            // Por ejemplo: const TimerText(),
          ],
        );
      },
    );
  }
}
