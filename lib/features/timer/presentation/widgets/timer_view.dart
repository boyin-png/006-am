import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timer/features/timer/application/timer_bloc.dart';
import 'package:timer/features/timer/presentation/widgets/actions_buttons.dart';
import 'package:timer/features/timer/application/timer_progress_indicator.dart';
import 'package:timer/features/timer/presentation/widgets/custom_waves.dart';
import 'package:timer/features/timer/presentation/widgets/timer_text.dart';
import 'package:timer/features/timer/presentation/widgets/laps_list.dart';

/// Clean, single implementation of the TimerView.
class TimerView extends StatelessWidget {
  const TimerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Timer'), centerTitle: true),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomWaves(),
          OrientationBuilder(
            builder: (context, orientation) {
              if (orientation == Orientation.portrait) {
                return _portrait(context);
              } else {
                return _landscape(context);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _portrait(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          children: [
            const Spacer(flex: 1),
            const SizedBox(
              height: 240,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [TimerProgressIndicator(), TimerText()],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const ActionsButtons(),
            const SizedBox(height: 18),
            Expanded(
              child: BlocSelector<TimerBloc, TimerState, bool>(
                selector: (state) =>
                    state is TimerTicking || state is TimerRunPause,
                builder: (context, show) {
                  if (!show) return const SizedBox.shrink();
                  return const ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: LapsList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _landscape(BuildContext context) {
    final mq = MediaQuery.of(context);
    final availableHeight =
        mq.size.height - mq.padding.top - mq.padding.bottom - kToolbarHeight;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: availableHeight),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      SizedBox(
                        height: 200,
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [TimerProgressIndicator(), TimerText()],
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      ActionsButtons(),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(width: 20),

            Expanded(
              flex: 4,
              child: BlocSelector<TimerBloc, TimerState, bool>(
                selector: (state) =>
                    state is TimerTicking || state is TimerRunPause,
                builder: (context, show) {
                  if (!show) return const SizedBox.shrink();
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: availableHeight,
                      child: const LapsList(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
