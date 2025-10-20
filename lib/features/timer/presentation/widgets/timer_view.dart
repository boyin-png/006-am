import 'package:flutter/material.dart';
import 'package:timer/features/timer/presentation/widgets/actions_buttons.dart';
import 'package:timer/features/timer/application/timer_progress_indicator.dart';
import 'package:timer/features/timer/presentation/widgets/custom_waves.dart';
import 'package:timer/features/timer/presentation/widgets/timer_text.dart';

/// The TimerView class in Dart defines a widget for displaying a timer with associated actions in a
/// responsive layout.
class TimerView extends StatelessWidget {
  const TimerView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Timer')),
      body: Stack(
        children: [
          const CustomWaves(),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const Expanded(
                flex: 2,
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [TimerProgressIndicator(), TimerText()],
                  ),
                ),
              ),
              const Expanded(flex: 1, child: ActionsButtons()),
            ],
          ),
        ],
      ),
    );
  }
}
