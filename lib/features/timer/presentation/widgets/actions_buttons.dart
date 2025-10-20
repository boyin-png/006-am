import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:timer/features/timer/application/timer_bloc.dart';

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
            child: const Icon(Icons.play_arrow),
            onPressed: () => _showDurationDialog(context),
          ),
          TimerRunPause() => FloatingActionButton(
            child: const Icon(Icons.play_arrow),
            onPressed: () =>
                context.read<TimerBloc>().add(const TimerStarted()),
          ),
          TimerTicking() => FloatingActionButton(
            child: const Icon(Icons.pause),
            onPressed: () => context.read<TimerBloc>().add(const TimerPause()),
          ),
          // En el estado final, no hay un botón de acción principal, solo el de reinicio.
          TimerFinished() => const SizedBox.shrink(),
        },
        // El botón de reinicio se muestra de forma condicional en todos los estados excepto el inicial.
        if (state is! TimerInitial)
          FloatingActionButton(
            child: const Icon(Icons.replay),
            onPressed: () => context.read<TimerBloc>().add(const TimerReset()),
          ),
      ],
    );
  }

  Future<void> _showDurationDialog(BuildContext context) async {
    final textController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final duration = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Establecer Duración'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: textController,
            decoration: const InputDecoration(
              labelText: 'Segundos',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor, ingrese un número';
              }
              if (int.tryParse(value) == null || int.parse(value) <= 0) {
                return 'Ingrese un número válido mayor a 0';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(dialogContext).pop(int.parse(textController.text));
              }
            },
            child: const Text('INICIAR'),
          ),
        ],
      ),
    );

    if (duration != null && context.mounted) {
      context.read<TimerBloc>().add(TimerStarted(duration: duration));
    }
  }
}
