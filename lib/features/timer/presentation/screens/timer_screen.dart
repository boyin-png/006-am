import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timer/features/timer/application/timer_bloc.dart';
import 'package:timer/features/timer/domain/repositories/timer_repository.dart';
import 'package:timer/features/timer/presentation/widgets/timer_view.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TimerBloc(
        timerRepository: context.read<TimerRepository>(),
      ),
      child: const TimerView(),
    );
  }
}
